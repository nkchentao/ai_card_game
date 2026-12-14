# 02 - 千卡数据驱动与 ECA 规则引擎实现设计

- **文档状态**：`Phase 18.0 已定稿（插件式卡牌包架构 + ECA 四层隔离 + 标准模式一 12 职业 826+ 张全量卡包体系）`
- **对应产品文档**：[02_mechanics_and_cards.md](../design/02_mechanics_and_cards.md)

---

## 1. 最高架构铁律：卡牌纯配置与机制实现彻底隔离（ECA 模式）
1. **卡牌 = 触发条件（Trigger）× 前提条件（Condition）× 原子动作（Action）× 动态数值（Value）的纯 JSON 组合**：
   - **严禁在引擎代码中硬编码任何具体卡牌 ID 或卡牌专属逻辑**（例如禁止 `if card.id == "rupture"` 或 `if has_status("vicious"): draw(1)`）。
   - 任何持续能力（Power）、单回合效果或被动触发，本质上都是在 JSON 中配置一条通用规则（`register_rule`），由 `RuleEngine` 按事件自动匹配并执行动作列表。
   - 修改任意触发的收益（例如把“怪物获得易伤 -> 抽 1 张牌”改成“怪物获得易伤 -> 英雄加 1 点力量”），**仅需改一行 JSON 配置，引擎代码一行无需改动**。
2. **禁止按职业硬编码数据结构**：卡牌通过 `mechanic_tags`、稀有度、费用、关键字与纯数据动作表达，天然兼容未来跨体系混搭与千张卡牌规模。

---

## 2. 子模块划分（Phase 2.0 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| 机制标签配置表 | `game/data/mechanic_tags.json` | 机制标签中文名、配色、兼容关系表 |
| 全量铁甲战士卡表 | `game/data/cards_ironclad.json` | 全部 86 张单人《杀戮尖塔 2》铁甲战士纯 JSON 配置（支持 `effects`、`passive_rules`、`cost_modifiers`、`upgrade` 精确升级覆写、`art_path`、`vfx_preset`） |
| 衍生/状态牌配置表 | `game/data/cards_tokens.json` | 战斗内动态生成的衍生牌（如 `giant_rock` 巨石及 `upgrade` 巨石+） |
| 策划总表镜像 | `docs/data_tables/cards_master.csv` | 供 Google Sheets 导入维护的全量卡牌总表（默认冻结，仅按用户指令同步） |
| `CardDefinition` | `game/core/cards/card_definition.gd` | 卡牌只读静态定义与 JSON 解析（含稀有度、`is_x_cost`、`cost_modifiers`、`effects`、`passive_rules`、`upgrade` 覆写字典与激活态查询方法） |
| `CardInstance` | `game/core/cards/card_instance.gd` | 战斗内运行实例（含 `uid`、升级态 `upgraded`、按升级态自动路由费用/效果/被动/关键字/文案、本场动态成长伤害 `bonus_damage`、本回合临时免费 `free_this_turn`） |
| 插件卡包清单 | `game/data/packs/packs_registry.json` | 声明式卡牌包注册表：定义内置与扩展卡包（支持单文件卡包与「一卡一独立 JSON 文件」目录），支持按包独立启用/禁用/热插拔 |
| `CardPack` | `game/core/cards/card_pack.gd` | 可独立插拔的卡牌包插件数据载体（封装 `pack_id`/版本/来源/自带标签/自带 VFX 预设/包内独立卡牌列表，支持 JSON 字符串与文件解析，面向云端下发与 AI 自动生成） |
| `CardPackLoader` | `game/core/cards/card_pack_loader.gd` | 声明式卡包加载器（解析 `packs_registry.json` 与逐卡独立目录 `cards_dir`） |
| `CardDatabase` | `game/core/cards/card_database.gd` | 插件式卡牌包注册中心：提供 `mount_pack` / `mount_pack_from_json_string` / `register_card_plugin` / `unload_pack` / `set_pack_enabled` 与单卡沙盒校验 `validate_card_definition()`，非法 AI 数据安全拦截不污染主卡池 |
| `ValueResolver` | `game/core/rules/value_resolver.gd` | **数值层**：求值常量及动态数值表达式（`self_block`、`x_cost`、`exhaust_pile_count`、`target_status`、`self_status`、`deck_name_contains`、`hp_loss_count_combat`、`card_bonus_damage`、`last_exhausted_count` 等） |
| `ConditionEvaluator` | `game/core/rules/condition_evaluator.gd` | **条件层**：求值事件字段匹配、目标状态、本回合失血/消耗、消耗堆下限、本回合打出某类牌次数等通用条件 |
| `RuleInstance` & `RuleEngine` | `game/core/rules/rule_engine.gd` | **触发层**：维护整场(`combat`)/单回合(`turn`)/跨敌方回合(`until_next_turn`)/单次(`next_play`)通用触发规则，响应 10+ 类标准事件并带防无限递归保护（`MAX_DEPTH = 12`） |
| `ActionExecutor` | `game/core/rules/action_executor.gd` | **动作层**：执行全部通用原子动作（伤害/多段/群攻/随机、护甲、状态增减/翻倍、自残/回血/上限、抽牌/条件抽牌、手牌选择/随机/全消耗、顶牌打出、洗入复制、衍生生成、手牌变形、弃牌回收、手牌升级、条件分支与动态注册规则） |

---

## 3. 通用 ECA 协议清单

### 3.1 通用触发点（Triggers）
- `on_turn_start` / `on_turn_end` —— 回合开始 / 结束
- `on_hp_lost` —— 玩家失去生命（负载：`amount`, `from_card`, `is_player_turn`）
- `on_status_applied` —— 任意单位被施加状态（负载：`target_side`, `status`, `amount`）
- `on_card_exhausted` —— 任意卡牌被消耗（负载：`card_id`, `card_uid`, `card_type`, `reason`）
- `on_block_gained` —— 玩家获得护甲（负载：`amount`, `from_card`）
- `on_card_played` —— 打出卡牌（负载：`card_id`, `card_uid`, `card_type`, `card_name`, `turn_type_count`）
- `on_card_drawn` —— 抽到卡牌（负载：`card_id`, `card_uid`, `card_type`, `card_name`）
- `on_attacked` —— 玩家受到敌人攻击（负载：`attacker_id`, `raw_amount`, `hp_damage`）
- `on_enemy_killed` —— 击杀敌人（负载：`enemy_id`, `card_uid`）

### 3.2 通用原子动作（Actions）
`damage`, `block`, `apply_status`, `multiply_status`, `lose_hp`, `heal_hp`, `gain_max_hp`, `gain_energy`, `draw`, `draw_until_non_attack`, `exhaust_hand`, `play_top_draw`, `add_copy_to_pile`, `generate_random_card`, `transform_hand_cards`, `move_discard_to_top_draw`, `move_discard_random_to_hand`, `upgrade_hand`, `modify_self_bonus_damage`, `register_rule`, `conditional`

---

## 4. 可测试性与验收标准
- `CardDatabase.validate_all()` 必须对全部 90+ 张卡牌的 JSON 结构、标签、条件类型、动作类型、数值表达式做全量静态校验（0 报错）。
- 云端 `game/tests/run_tests.gd` 必须包含：
  1. **全卡逐张遍历冒烟测试**：对 JSON 中每一张卡牌都在真实 Godot 4.3 战斗引擎中实例化并模拟打出（含处理挂起选牌），断言零脚本异常；
  2. **ECA 解耦灵活性专项测试**：动态注入自定义纯配置规则（例如“每当怪物获得易伤 -> 英雄加 1 点力量”与“怪物获得易伤 -> 抽 1 张牌”），无需任何代码改动验证均可 100% 生效；
  3. **核心代表机制精确数值测试**：虚弱 ×0.75、易伤+残酷增伤、壁垒护甲不消失、覆甲回合末加甲回合初减层、全身撞击、完美打击、灰烬打击、凶恶、恶魔之焰、燃烧契约、旋风斩 X 费、火焰屏障反伤、狂宴斩杀加最大生命、踩踏/午夜动态降费、腐化技能 0 费消耗等。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | Phase 1 初始化千卡数据驱动骨架与首批 8 卡 |
| 2026-12-02 | Phase 2.0 确立 ECA 四层隔离架构（Trigger × Condition × Action × ValueResolver），移除所有卡牌硬编码，支撑《杀戮尖塔 2》全量 90+ 张铁甲战士纯 JSON 配置 |
| 2026-12-03 | Phase 3.0 升级为面向云端下发与 AI 自动生成的插件式卡牌包架构：新增 `CardPack`、`CardPackLoader`、`packs_registry.json` 及 `CardDatabase` 热挂载/热卸载/单卡沙盒校验体系，卡牌之间 100% 独立、卡包可自带标签与 VFX 预设 |
| 2026-12-03 | Phase 3.0.2 `RuleEngine` 支持同 `rule_id` 不同数值精确叠加共存（如凶恶 1 + 凶恶+ 2 = 3、两张凶恶+ = 4），新增 `get_status_icon_summary()` 与 `CombatController.sync_rule_status_icons()`，所有能力牌（含未来 AI 插件能力）打出后自动同步图标与叠加核心数值至血条下状态栏，到期/耗尽自动移除 |
| 2026-12-03 | Phase 3.1 完整接入《杀戮尖塔 2》静默猎手独立插件卡包 `core_silent`（`game/data/cards_silent.json`：86 张单人卡 + 全部 86 张升级版 + `poison`/`shiv`/`discard` 自带标签 + `venom_nova`/`dagger_storm`/`phantom_shroud` 自带 VFX 预设 + 88 张独立 SVG 卡图，并在 `cards_tokens.json` 补充 `shiv`/`ink_shiv`）。ECA 引擎新增 13 项通用原语、中毒/敏捷/荆棘/残影/保留/奇巧(Sly)/刀扇群攻/幻影之刃/触媒/紧勒/涂毒/夜魇等全部通用规则支持，以及 `CardDatabase.sync_pack_vfx_to()` 插件 VFX 同步接口 |
| 2026-12-09 | Phase 11.0 标准模式二 v3 500 张全新原创卡推倒重构与 10 维科学好玩度模拟评估（Fun-O-Meter）认证：① 彻底重构 `game/data/cards_mode2.json` 为精确 **500 正式牌（225 白 / 175 蓝 / 100 金，白卡 0 能力牌）+ 3 张可交互衍生牌（火种/矿渣/厄兆）**，围绕 10 大“罗马大道”跨轴联动机制（透支借贷、边位操控、交替连段、碾磨洗牌、护甲引爆、矿渣消耗、费用炼金、剧毒燃爆、局内进化、赌约换血）打造；② 引擎增量新增 5 个跨轴一等公民事件（`on_status_drawn`、`on_edge_card_played`、`on_alt_chain`、`on_debt_gained`、`on_block_detonated`），并将 `m2_tok_slag`/`m2_tok_omen` 统一纳入 `ActionExecutor` 与 `DamageCalculator` 状态牌识别（零影响标准模式一）；③ 新建云端 16 核 10 维科学好玩度评估流水线（`game/tools/eval_fun_metrics.gd` + `tools/merge_fun_report.py` + `.github/workflows/eval_fun_metrics.yml`），经 R1→R4 四轮数据驱动外科手术实测迭代（[fun_eval_mode2_v3_r4.md](../data_tables/fun_eval_mode2_v3_r4.md)）：总分 `63.3/100` 大幅跑赢 STS2 标杆 `54.7`，坏死卡 0 张、跨轴桥接率 `94.0`（零共享标签 46.2%）、罗马大道 `N_eff=9.59`、考题正交度 `ρ=0.248`、刀尖险胜战 `66.0%`、冻结 Act1 通关仅 `1.2%` |
| 2026-12-09 | Phase 12.0 标准模式二 v4「100 张对标 STS2 手雕精品版」与真人体感 Fun-O-Meter v2 升级：① 响应实机试玩反馈，先收敛打磨 **100 张手雕精品原创卡（45 白 + 35 蓝 + 20 金，0 蓝能力白卡）+ 2 张流畅衍生牌（火种 0费打5 / 灰烬 1费4甲抽1）**，88% 纯正面利落好牌、零繁琐站位/交替心算、100% 严守 STS2 性价比底线；② `CombatController` `on_card_played` 补齐 `"cost": cost` 字段支持 0 费事件触发；③ 升级真人体感 Fun-O-Meter v2（新增普通/精英/Boss 回合节奏、卡手率 Clunk、自伤占比、Act1→3 高光爆发成长曲线与 5 局 AI 完整三幕试玩日记），经 R1→R2 同标尺对照（[mode2_v4_100_r2.md](../data_tables/fun_eval_mode2_v4_100_r2.md) vs [sts2_feel_v2.md](../data_tables/fun_eval_sts2_feel_v2.md)）：总分 `76.8` vs `56.3`，节奏 `4.1/5.0/7.3` 回合（STS2 `4.7/6.0/9.3`），卡手率 `2.2%`（STS2 `2.0%`），高光爆发 `50.8→114.3→152.3`，0 万金油、100% 生态覆盖 |
| 2026-12-10 | Phase 12.2 标准模式二 v4.1「严格 STS2 同稀有度平衡校准」：响应用户试玩反馈（如重盾猛撞无端比全身撞击多 +4、断筋毒刃超模等），对 `game/data/cards_mode2.json` 中 62 张卡牌（2 衍生 + 36 白 + 19 蓝 + 5 金）逐张对标 STS2 同费同稀有度原版卡牌回调数值与费用（重盾猛撞严格对齐全身撞击、断筋毒刃 1费5伤1弱2毒、残影固守移除白卡残影、铁壁震荡 2费3伤不踩势不可当、零域电机 2费2甲2伤等），杜绝白/蓝卡无条件全面上位替代，强牌归位稀缺金卡；同步更新 `run_tests.gd` 第 38 项零域电机断言 |
| 2026-12-10 | Phase 13.0 标准模式二 v5「规则改写型 100 牌」与真爽感量化引擎 Fun-O-Meter v3 升级：① 在 `eval_fun_metrics.gd` 与 `merge_fun_report.py` 实装 6 大真爽感硬指标（乱序出牌敏感度与思考溢价、成对 1+1>3 超线性化学反应探针、反超模裸抓与稀有度阶梯纪律、高光引擎多样性与 Top-1 垄断审计、构筑变阵拐点、生死临界逆转率）+ 静态卡池 DNA 结构解剖，并跑通 STS2 官方标杆 `fun_eval_sts2_v3.md`；② 基于 STS2 基因发现将模式二 100 卡（45 白 + 35 蓝 + 20 金，0 白能力）重构为 **6 大规则改写与顺序博弈引擎**（奇巧弃牌洗牌永动、费用炼金与重放回响、多色负面共振与偷意图扩散、边位免费发射与交替连段、护盾阈值与破盾反制、赤字透支与血契杠杆），0 费卡提至 16% 对齐 STS2、火种产出压至 3 张、消灭全部 5 张万金油超模金卡；③ 经云端 16 核 R1→R2 两轮打磨（[fun_eval_mode2_v5_r2.md](../data_tables/fun_eval_mode2_v5_r2.md)）：真爽感总分 **`70.9 / 100`**，随机瞎抓胜率 **`24.5%`** 精准对标 STS2（`25.1%`），超线性化学反应 **`89.1%`**（满分 100），高光 Top-1 垄断压至 **`10.0%`**（`N_eff=59.1`），生死临界逆转存活 **`46.5%`**，0 坏死卡 |
| 2026-12-10 | Phase 14.0 模拟人脑「战斗过程与结果」神经爽感评估模型（`Neural Fun Critic v1`）与标准模式二 v6「三总线超高密度互咬 100 牌」定稿：① 结合神经科学 RPE 顿悟/主动大脑关联密度/偏好奖励模型理论，新增 `game/tools/collect_combat_trajectories.gd`（16 核采集 22 维逐回合过程 + 10 维结果轨迹）、`tools/train_neural_fun_critic.py`（`BrainExpectationNet` + 2 层 BiGRU + 多巴胺注意力池化 + Bradley-Terry 偏好排序 + 5 类故障诊断头）与 `.github/workflows/neural_fun_critic.yml`，在云端训练固化权重 `models/neural_fun_critic.pt`（验证集 **AUC = `0.9745`**，5 类体验故障诊断准确率 **`80.0%`**）；② 首轮盲测精准揪出模式二 v5（神经分 `75.1`）两大病因——卡组总线集中度过低（`31.2%`）与 0 费平推率偏高（`17.3%`）；③ 据此将模式二 100 张牌（45 白 + 35 蓝 + 20 金，0 白能力）彻底重造为 **3 条超高密度共享总线**（弃牌×奇巧、消耗×余烬铁壁、剧毒破防×多段连击）+ **24 张双总线焊桥** + `灰烬` 奇巧消耗三线焊点，经同一固化模型 3 轮客观盲测迭代（`v5 75.1 → R1 86.3 → R2 87.8 → R3 86.8`，P25~P75 = `90.0~99.3` 对齐 STS2 单职业；关联割裂 `6.3% → 0.3%` 全场最低；卡组总线集中度 `31.2% → 58.2%`；手牌可见关联密度 `34.2% → 59.1%`；均回合因果连锁 `3.49 次`；Fun-O-Meter `S2=100.0 / S4=100.0`、随机瞎抓 `24.6%`、0 坏死卡、仅 1 张万金油嫌疑） |
| 2026-12-10 | Phase 15.0 分角色四维因果爽感评估器（`Causal Fun Evaluator v3.3`）、10 大跨作品角色横评与标准模式二首位独立角色「烬影猎手·溟烟（55 牌）」定稿：① 彻底停用易受伪标签与词条膨胀外推欺骗的黑箱神经打分，基于 Sweller 认知负荷理论、Mark Rosewater NWO 白卡低复杂度原则、Costikyan/Browne 优雅度（`Depth/Complexity`）、Koster 图式学习与 Csikszentmihalyi 心流理论，构建 100% 零 `mechanic_tags` 依赖的四维因果评估器（`game/tools/eval_fun_v3.gd`、`tools/merge_fun_v3_report.py`、`.github/workflows/eval_fun_v3.yml`）：支柱 1 纯结构认知与弹窗摩擦硬门控 `G_cog` × 支柱 2 三幕 Novice 直觉与 Expert 无剧本状态快照束搜索双代理对撞 `SkillGap` × 支柱 3 整套全白板影子反事实消融 `Δ` + Shapley 双卡组合交互 `I(A,B)` + Jaccard 构筑分化度 × 支柱 4 有界倒 U 心流平推门控 `G_flow`；② 标尺在云端通过全部 **5/5 道防作弊验真题**（[fun_v3_v3_3_final_locked_ruler.md](../data_tables/fun_v3_v3_3_final_locked_ruler.md)：刷标签 `Δ=0.00`、缝合膨胀暴跌 `49.0` 分、白板退化严格单调递减 `93.4→91.5→85.6→35.2`、×1.6 平推暴跌 `67.4` 分、旧版模式二 v6 `47.3` 分低于 STS2 五角色均分 `86.5` 达 `39.2` 分），并在 `game/tools/external_mod_benchmarks.gd` 纳入《杀戮尖塔 1》观者与知名 Mod（Downfall 隐士、东方魔理沙、Downfall 史莱姆复杂流）实现 10 角色同台横评（[fun_v3_cross_universe_10_roles_final.md](../data_tables/fun_v3_cross_universe_10_roles_final.md)）；③ 聚焦打造标准模式二首位独立原创角色「烬影猎手·溟烟」共 **55 张正式牌（18 白 + 22 蓝 + 15 金，白卡 0 能力）+ 2 张衍生牌（火种/奇巧灰烬）**：18 张白卡 **100% NWO 达标**、`3+` 缝合率从 `41.0%` 压至 `7.3%`、实战斗弹窗仅 `0.06 次/回`、均字数 `15.8 字`，经锁定标尺 R1(`81.5`)→R2(**`93.3` 分**，`G=1.00`，老手三幕通关 `19.8%`、新手 `0.0%`、思维差 `+18.9%`、反事实 `Δ=+5.62`、双卡 `I=+1.55`、卡组分化 `72%`) 跻身 STS1/STS2 官方殿堂梯队 |
| 2026-12-10 | Phase 15.2 标准模式二 55 张卡牌逐张 1:1 对标《杀戮尖塔 2》同稀有度同费用标尺平衡性校准：彻底杜绝弱于 STS2 白卡（或随机丢牌劣化操控）与低费越级碾压 STS2 金卡的失衡设计——白卡【快手筛牌】对标【早有准备】改为 `0 费 抽 1(2) 选择丢弃 1(2)`、【虚晃弃斩】对标【投掷匕首】改为 `1 费 9(12)伤 抽 1 选择丢弃 1`、【巧影披风】校准为 `1 费 5(8)甲 奇巧`、【疾影刺/迅刃掠影/扫膛烈焰/双星火刃/蝮蛇毒刺】对齐【切割/快斩/顺势斩/双重打击/带毒刺击】；蓝卡【踏影闪身】强化为 `1 费 9(12)甲 抽 1 选弃 1`（高于基础生存者）、【火种袋】强化为 `3(4) 张火种`、【熔盾猛击】强化为 `1 费格挡伤 + 抽 1(2)`，同时将越级超模的【暗流摸索】(`2 费` 对标本能反应)、【零式回收】(`2 费` 对标万物一心)、【灰烬熔炉】(`3/4 甲` 对标无惧疼痛)、【流影护身】(`3/4 甲`)、【鼓风暗炉】(`2/1 费` 对标黑暗之拥)、【焚铁锻打】(补 `消耗` 对标燃烧)、【衰弱毒障】(`4/7 毒` 对标致残毒云)、【乘虚追击】(`5/8 伤` 对标飞膝) 校准到位；金卡【命运轮盘】强化为 `0 费 保留 弃全手抽等量+1(+2) 消耗`（高于蓝卡计算下注），【诡影宗师】(`2/1 费`) 与【玄铁壁垒】(`3/2 费` 对标壁垒) 严格对齐金卡曲线 |
| 2026-12-10 | Phase 16.0 彻底清空旧版模式二全部卡牌并重构为 **4 位原创角色 × 每角色 4 套混搭机制 = 精确 200 张原创卡牌**（`game/data/cards_mode2.json`）：① 100% 清空旧版 55 张正式牌与 2 张旧衍生牌，按角色专属子池划分精确 **200 张正式牌（`72 白 + 80 蓝 + 48 金`，每位角色精确 `50 张 = 18 白(0 能力) + 20 蓝 + 12 金`，零衍生废牌）**；② 四大角色与 16 套子机制：**时砂裁决者·溯光**（`mode2_chrono`：延时法阵&快进 / 缓释赊伤&销账反弹 / 时间倒带牌顶操控 / 跨回合预支&凝滞减速）、**共振铁卫·裂音**（`mode2_resonance`：共振满10层碎甲音爆 / 手牌侧翼&邻牌传导 / 余甲动能回收 / 磁极50%溅射&命中吸甲）、**诡契千面·幻戏**（`mode2_trickster`：劫掠篡改意图 / 扑克改点对子&顺子 / 嫁祸诡牌自爆 / 状态废牌魔术掉包）、**禁忌炼金师·墨枢**（`mode2_alchemy`：火印+霜印1:1穿甲融毁 / 双刃结界&剥离夺力 / 拆甲投炉 / 战中涂油永久改造）；③ `CardDatabase`、`ActionExecutor`、`ValueResolver`、`ConditionEvaluator` 与 `mechanic_tags.json` 增量注册 14 项新原子动作、6 项动态数值源、5 项条件与 8 项新机制标签，严格遵循 NWO 白卡极简可读性与 STS2 同稀有度同费平衡标尺 |
| 2026-12-11 | Phase 16.2 基于四维因果爽感评估器（`Causal Fun Evaluator v3.3`）R1 诊断对标准模式二 200 张卡牌执行 R2 外科手术精雕：① 在严格锁定 `tools/merge_fun_v3_report.py` 评分公式与门控阈值一行不改的前提下，于 `game/tools/eval_fun_v3.gd` 补齐老手束搜索对新战场物理状态（`delayed_effects` 队列、`stagger_shield`/`deferred_dmg`、`resonance`、`trick_bomb`、`burn_mark`/`frost_mark`、`magnetized`、`stasis` 及涂油永久加成）的客观感知，与 STS2 原生充能球/毒/灾厄/星星平权；② 针对 R1 暴露的幻戏/裂音词条缝合率偏高与墨枢/裂音裸打平推问题，对 86 张卡牌执行 NWO 极简积木化瘦身与反平推数值回调（四角色白卡 NWO 达标率提升至 `88.9%~100.0%`、极简 1 动占比收敛至 `42.0%~48.0%` 黄金带、`3+` 缝合率压低至 `0.0%~4.0%`，削减单卡白板直伤/直甲并将强度转移至共振音爆、冰火融毁、延时快进与诡牌对顺配合乘区） |
| 2026-12-11 | Phase 17.1 在 7/7 验真锁定的五维真人体感标尺 `Human-Feel Playability Evaluator v4.0`（零评估器改动）下完成标准模式二 4 位原创角色共 200 张卡牌的终版精雕与同场验证（[fun_v3_v4_mode2_4heroes_final.md](../data_tables/fun_v3_v4_mode2_4heroes_final.md)）：① 修复 `cards_mode2.json` 中邻牌增益键名（`bonus_damage`/`bonus_block`）与跨回合借能键名（`amount`），将 4 角色单卡白板数值严格压低至新手直觉乱打通关率 `0.0%~2.1%`（全部 `<=2.5%` STS2 红线），同时消除反应攻击牌自毁印记与双刃卡给首领加力量等负协同陷阱，把上限集中在延时快进、共振音爆、扑克诡牌与冰火融毁的跨轴化学反应上；② 同场 9 角色盲测：**模式二 4 原创角色均分 `91.6` 全面超越《杀戮尖塔 2》官方五角色均分 `87.5`（净胜 `+4.1` 分）**，且 **4/4 单角色得分全部高于 `87.5`**（**幻戏 `92.6`**、**裂音 `92.3`**、**墨枢 `92.0`**、**溯光 `89.4`** vs 铁甲 `91.4` / 故障 `90.8` / 储君 `86.7` / 亡灵 `86.4` / 静默 `82.3`，全员 `G=1.00×1.00` 获评 `真人体感黄金心流`） |
| 2026-12-13 | Phase 18.0 忠实复刻《愚者》与 6 大经典角色 Mod 共 7 套独立插件卡包并全面挂载至标准模式一（同时在 `packs_registry.json` 默认下线 `core_mode2`）：① 新增 7 套独立角色卡包 `game/data/cards_fool.json`（`core_fool`，愚者 57 张）、`game/data/cards_cultist.json`（`core_cultist`，邪教徒 57 张）、`game/data/cards_engineer.json`（`core_engineer`，工程师 57 张）、`game/data/cards_runesmith.json`（`core_runesmith`，符文铁匠 57 张）、`game/data/cards_gambler.json`（`core_gambler`，蛇教赌徒 57 张）、`game/data/cards_prophet.json`（`core_prophet`，先知 57 张）、`game/data/cards_geowalker.json`（`core_geowalker`，地壳行者 57 张），每包均含 2 张职业基础打击/防御 + 55 张非基础构筑牌（全卡 100% 含 `upgrade` 覆写、白卡 0 能力牌、严格对齐原版机制与 STS2 稀有度曲线）；② 在 `game/data/cards_tokens.json` 注册全部专属衍生/状态牌（`fool_sadness`/`fool_joy`/4 张塔罗牌、`feather_black`/`feather_blue`/`feather_gold`、`eng_material`、`gambler_tool`、`prophet_revelation`），并在 `CardDatabase`、`ActionExecutor`、`ValueResolver`、`ConditionEvaluator` 注册全部配套 ECA 原语 |
| 2026-12-13 | Phase 18.1 补齐复刻角色专属数据属性与四花色体系：① 在 `CardDefinition` 中新增 `suit`（`spade` / `heart` / `club` / `diamond`）花色字段及 `is_arrow_shot_card()`、`uses_melody()`、`uses_runes()` 静态检测接口；② 为 `game/data/cards_gambler.json` 全套 57 张蛇教赌徒卡牌及 `cards_tokens.json` 中的《诡巧工具 `gambler_tool`》按牌义完整配置四花色属性 |
| 2026-12-14 | Phase 19.0 彻底重写 `game/data/cards_mode2.json` 为标准模式二单精品新角色【剑匣剑尊 · 藏锋】（`card_pool: "mode2_swordbox"`，62 张正式牌 = 4 基础 + 20 白(0 能力) + 24 蓝 + 14 金，并在 `cards_tokens.json` 注册 0 费衍生牌《断剑残片 `m2_broken_blade`》，在 `packs_registry.json` 重新启用 `core_mode2`）：① `ActionExecutor` / `CardDatabase` 新增 `unsheathe_sword`、`sheathe_sword`、`shatter_sword`、`forge_sword`、`damage_with_vigor_mult`、`sheathe_all_for_reward` 6 项剑匣原子动作；② `ValueResolver` 与 `ConditionEvaluator` 新增 `sheathed_swords`、`unsheathed_swords`、`total_swords`、`swords_shattered_combat`、`target_sword_mark` 等动态数值与条件；③ 全套 63 张新卡均配备专属矢量 SVG 卡画（`res://assets/cards/card_m2_sb_*.svg`），单卡数值逐张对标 STS2 同费同稀有度标尺 |
