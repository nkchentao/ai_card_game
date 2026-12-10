# 01 - 战斗引擎实现设计

- **文档状态**：`Phase 5.4 已定稿（ECA 规则引擎 + 《杀戮尖塔 2》全精英/Boss 官方通用被动与负面状态机制 1:1 完备）`
- **对应产品文档**：[01_combat_core.md](../design/01_combat_core.md)

---

## 1. 职责边界
负责单场战斗的权威状态维护、回合状态机流转、牌堆操作、伤害/护甲计算与事件广播，并将所有卡牌效果与持续被动触发全部委托给 `core/rules/`（`ActionExecutor` + `RuleEngine`），**严禁在战斗引擎中硬编码任何具体卡牌的专属逻辑**。

---

## 2. 子模块划分（Phase 2.0）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `SeededRNG` | `game/core/shared/seeded_rng.gd` | 确定性伪随机数封装 |
| `UnitState` | `game/core/combat/unit_state.gd` | 玩家/敌人基础状态（HP、护甲、通用状态表含力量/易伤/虚弱/脆弱/人工制品/镀层/壁垒/腐化/鸣响/懒惰/猛冲护势/滑溜/沉睡/蒸汽喷发/枯萎光环/流沙等、意图） |
| `CombatState` | `game/core/combat/combat_state.gd` | 战斗权威状态（回合数、能量、抽/手/弃/消耗堆、本回合/本场统计计数器：失血次数、消耗次数、总出牌次数与各类型出牌次数、挂起手牌选择上下文） |
| `DamageCalculator` | `game/core/combat/damage_calculator.gd` | 统一攻击伤害与格挡计算（力量、敏捷、脆弱 ×0.75、虚弱 ×0.75、易伤 ×1.5 + 残酷追加增伤、巨像易伤敌减伤 50%、肉盾承伤修正）与动态预览 |
| `CombatController` | `game/core/combat/combat_controller.gd` | 战斗主控协调器：持有 `CombatState`、`RuleEngine`、`ActionExecutor`，驱动回合生命周期、全量通用敌方被动/负面状态机制（人工制品拦截、破防眩晕转阶段、滑溜、沉睡/镀层、蒸汽亡语、枯萎光环、流沙与知识诅咒等）并在关键节点向 `RuleEngine` 派发标准触发事件 |

---

## 3. 交互机制
1. **出牌主链**：`CombatController.play_card()` -> 计算动态费用（含 X 费、降费修饰器、腐化 0 费、下一张攻击 0 费） -> 扣费离手 -> 委托 `ActionExecutor.execute_actions()` 执行卡表配置的原子动作 -> 派发 `on_card_played` 给 `RuleEngine`（处理狂怒、杂耍、连环拳重复打出等） -> 结算牌去向（能力牌 / 消耗 / 腐化消耗 / 弃牌堆）。
2. **被动触发链与 FIFO 批次抽牌队列**：所有状态变化、扣血、叠甲、抽牌、消耗、被攻击、击杀均通过 `CombatController.dispatch_trigger(trigger_name, payload, events)` 交由 `RuleEngine` 统一匹配已注册规则（支持 `"unique": true` 唯一二元开关能力）并调用 `ActionExecutor`，内置最大嵌套深度 `12` 防死循环。对于批次抽牌（`begin_draw_batch` / `end_draw_batch` 包裹的回合初抽牌、`draw_cards`、`draw_until_non_attack`、`draw_and_retain`、`scrape_draw` 等），所有触发 `play_triggered_card`（如【地狱狂徒】抽到含「打击」卡牌自动免费打出）的卡牌均先完整抽入 `state.hand` 并推入 `_queued_auto_plays` FIFO 队列，待当批抽牌全部落手后再按抽牌先后顺序依次自动免费打出（单批上限 `MAX_AUTO_PLAYS_PER_BATCH = 35` 防闭环死锁），彻底杜绝回牌顶卡牌（如明耀打击）、抽牌堆见底洗牌或不休陀螺在批次中途抢占吞没其余抽牌名额。
3. **卡牌自身被动规则**：若某张牌配置了 `passive_rules`（如战鼓被消耗回费、彼岸咆哮在消耗堆回合末自动打出），在对应触发点由引擎自动求值执行，依然 100% 配置驱动。

---

## 4. 实现原则
1. **零卡牌硬编码**：`CombatController` 中不得出现任何具体卡牌 ID 判断，原有硬编码的 `rupture` 逻辑已彻底迁移为通用 `on_hp_lost` 规则。
2. **纯逻辑零等待**：所有指令同步确定性执行，100% 无头可测。
3. **预览与结算同源**：卡面动态数值与伤害预览均调用 `ValueResolver` + `DamageCalculator`。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | Phase 1 初始化战斗引擎实现设计 |
| 2026-12-02 | Phase 2.0 全面接入 `core/rules/` ECA 规则引擎，移除硬编码 `rupture`，新增虚弱/覆甲/壁垒/腐化/X费/动态降费/连环触发支持 |
| 2026-12-04 | Phase 5.4 按《杀戮尖塔 2》原版规则全量补齐 11 项数据驱动通用机制（零怪物 ID 硬编码）：`artifact` 负面状态拦截与浮字反馈、`frail` 脆弱降甲 25%、`plow` 阈值破防眩晕转阶段 + `ringing` 限打 1 牌、`sloth` 限打 3 牌、`mind_rot` 减抽牌、`disintegration` 回合末流血、`sandpit` 流沙倒计时吞噬、`slippery` 攻击压制为 1 伤、`asleep` 沉睡惊醒与敌方 `plating` 镀层、`steam_eruption` 阵亡蒸汽自爆、`withering_presence` 每 4 牌塞灼伤，以及敌方动作 `target: "all_enemies"` 全体增益支持 |
| 2026-12-05 | Phase 6.2.1 彻底根治“怪物全灭仍不结束战斗”多路径死锁：① `CombatController._begin_player_turn` 在 `on_turn_start`（如狱火等回合开始被动伤害）后与 `end_player_turn` 末尾立即执行 `check_combat_end`，避免回合开始烧死最后一只怪却仍停留在 `PLAYER_TURN` 并继续抽牌；② `ActionExecutor.execute_actions` 每步原子动作（且 `on_kill` 回调完成后）立即校验 `check_combat_end`，杜绝投掷匕首等带选牌后置动作的攻击牌击杀最后一只怪后卡入 `PENDING_HAND_CHOICE`；③ `_handle_enemy_zero_hp` 补齐全局休眠清理校验；④ `CombatView._process` 与 `_refresh_all` 新增帧级安全兜底计时器与状态强制同步，并封顶结算延迟（`0.95~2.2s`），确保无论何种链路/切页都 100% 必定弹出结算与战利品面板 |
| 2026-12-06 | Phase 6.3.3 精准不可打出原因诊断：`CombatController` 新增 `get_unplayable_reason(card_uid)`（与 `can_play_card` 100% 同源），彻底消灭将仪式兽【鸣响】(限打1牌)、知识恶魔【懒惰】(限打3牌)、华丽收场(需抽牌堆为空)、不可打出状态牌(伤口/灼伤)全部一刀切误报为“能量不足”的 Bug；`HandArcLayout` 与 `CombatView` 同步展示精确原因并在点选受限牌时弹出战场机制说明提示 |
| 2026-12-06 | Phase 6.4.3 修复能力规则被动格挡误吃敏捷/脆弱 Bug：`ActionExecutor` 的 `"block"` 动作严格区分卡牌直接格挡（`from_card == true`，受敏捷/脆弱/双倍格挡与坚定不移加成）与能力/被动规则触发格挡（`from_card == false`，如余像、无惧疼痛、狂怒、绯红披风等，不受敏捷/脆弱影响，精确获得原始基础格挡值），彻底解决持有 +3 敏捷时余像每打一牌错误加 4 点格挡的问题 |
| 2026-12-06 | Phase 7.0 战斗引擎全面扩展支持《杀戮尖塔 2》故障机器人（Defect）/ 储君（Regent）/ 亡灵契约师（Necrobinder）全套底层机制：① 充能球系统（`CombatState.orbs`/`orb_slots`，完整实现闪电/冰霜/黑暗/等离子/玻璃五种充能球被动与激发、集中 `focus` / 临时集中 `temp_focus` 及球槽增减）；② 储君星能与铸造系统（`CardDefinition.star_cost`/`is_x_star_cost`、`CombatState.stars`/`sovereign_blade_bonus`，支持星费校验、铸造自动生成并永久强化「君王之剑」及重放/招架/追踪之刃联动）；③ 亡灵契约师奥斯提骷髅手与灾厄系统（`CombatState.osty_summoned`/`osty_hp`/`osty_max_hp`，严格在首次打出召唤牌后显现，存活时优先替玩家承受未格挡攻击伤害；敌人回合末及末日降临判定 `doom >= hp` 即时斩杀）；④ `ActionExecutor`/`ValueResolver`/`ConditionEvaluator` 补齐全部声明式通用原子原语（零单卡硬编码） |
| 2026-12-06 | 修复储君【黑洞（`black_hole`）】多星触发规则：在 `CombatController.gain_stars()` 与 `spend_stars()` 中改为按每获得/花费 `1` 颗星星独立循环触发 1 次（`aoe_wave = star_wave`）全体 3（升级 4）点伤害，确保单张消耗/获得多颗星星的卡牌精确打出多次独立全体伤害（正确联动缓冲/滑溜/波次特效），并补充回归断言 |
| 2026-12-06 | 修复亡灵契约师【奥斯提（Osty）】每回合自动召唤 1 与 1 血复活规则：一旦本场战斗召唤出现奥斯提（`osty_summoned = true`），此后每个玩家回合开始（单人与联机均同步）自动执行 `summon_osty(1)`——若奥斯提已阵亡（`osty_hp <= 0`）则自动以 `1/1` 复活并重置血量基数；若仍存活则 `+1/+1` 持续成长，并补充跨回合阵亡复活/成长回归测试 |
| 2026-12-06 | 全量补齐手牌、弃牌堆与抽牌堆玩家交互选牌机制（彻底告别偷懒自动/随机选牌）：① `CombatState` 新增 `find_discard_card()`、`find_draw_card()`、`find_card_in_source()`；② `ActionExecutor` 与 `CombatController` 统一扩展 `PENDING_HAND_CHOICE` 支持 `choice_source`（`"hand"` / `"discard"` / `"draw"`），全量覆盖储君「下去！」(`transform_hand_one`)、「传承之锤」(`copy_hand_card`)、「抉择，抉择」(`play_hand_skill_times`)、「冲锋！！」(`transform_draw_cards`)、「既定事项」(`next_turn_choose_draw`)、亡灵契约师「坟冢爆射」/「清淤」与故障机器人「全息影像」(`move_discard_cards_to_hand`)、亡灵契约师「洁净」(`exhaust_random_draw`)、铁甲战士「头槌」(`move_discard_to_top_draw`) 及手牌放回牌顶(`put_hand_to_top_draw`)；③ `CombatView` 新增全屏通透大卡选牌网格 `_pile_choice_overlay` 承接弃牌堆/抽牌堆选牌（抽牌堆排序展示不剧透抽序、点击高亮+翡翠勾选徽标、右下绿底确认），手牌变形/复制/连打复用原位底部手牌抬升选择；④ 同步升级 `sim_real_combat_synergy.gd` AI 决策并补充 `begone`/`graveblast`/`cleanse` 全链路自动化测试 |
| 2026-12-06 | 统一「变化卡牌 = 生成新牌」权威联动回调：`CombatController` 抽取 `on_card_generated_in_combat(def, events)` 作为唯一真源，接入全部 7 处卡牌变形路径（储君「下去！」「冲锋！！」「全员献祭」、铁甲「原始力量」、状态转燃料等）及联机赠牌路径，确保每次变形均计入 `cards_generated_combat`（精准加成「超质量体」伤害）并同步触发「武器库」「创世之柱」「烟囱」「化废为宝」「火箭飞拳」联动，并补充精准数值自动化测试 |
| 2026-12-07 | 根治战斗内随机生牌（光谱偏移等）高度规律/重复出同一张牌的 3 重缺陷：① `SeededRNG._init()` 接入确定性双路 MurmurHash3 64 位雪崩种子混洗 + 6 轮 PCG 预热，彻底消除相邻整数种子（`s, s+1, s+2`）前几步输出高度相关的问题，同时 100% 保留同种子确定性复现；② `Main._ready()` 改为系统时间戳+微秒真随机初始化 `_battle_seed_counter`（告别硬编码 `20261203` 死剧本），每次进新幕/新战采用大质数步长推进（房间重玩仍锁 `room_seed`）；③ `CombatController.pick_random_card_def()` 严格净化随机衍生池，过滤基础打击防御、不可打出状态/诅咒、先古牌与联机专属卡，并在 `run_tests.gd` 第 07 项新增相邻 20 种子光谱偏移离散度硬校验 |
| 2026-12-07 | 还原多形态 Boss「实验体 #C14（三头蜥蜴）」三阶段完全独立机制：`CombatController` 在 `adaptable` 进入休眠与 `boss_respawn` 进化变身时彻底清空上一形态所有状态、被动能力与计数器（包括激怒 `enrage`、累积力量 `strength`、中毒/易伤/虚弱/灾厄、疼痛戳刺 `painful_stabs`、`multi_claw_uses` 等），仅保留递减后的剩余重生次数 `adaptable` 并全新挂载新形态专属能力，等同重新迎战一只独立怪物；同步在 `run_tests.gd` 第 18 项补全三形态零继承硬断言 |
| 2026-12-07 | 全库 99 只 STS2 怪物深度 Review 与机制补齐：① `CombatController.start_player_turn` 补齐玩家自身中毒（如活雾先进毒气）回合初扣血与衰减结算；② 怪物 `block` 动作统一走 `DamageCalculator.calculate_block_gain()`，使遗忘之物等带敏捷/脆弱的怪物格挡数值与意图 100% 同源；③ `CombatController._run_enemy_turn` 发出 `enemy_turn_started` 与逐怪 `unit_block_cleared` 事件，并为荆棘反伤与瀑布巨兽亡语自爆补齐 `indirect_kind` 元数据以支持精准时间轴联动；④ 修正 `enemies_sts2_full.json` 全部史莱姆（黏液 `slimed`）、致晕/呼唤/鸣叫（晕眩 `dazed`）、偷窃草蜢振翅（滑溜 `slippery: 5` 替换 5 回合无敌）及遗忘之物瘴气意图类型；⑤ `DamageCalculator.format_enemy_intent` 与 `_status_cn_name` 修复多张状态牌 `amount`/`count` 读取误差、补全 `heal_self` / `stun` / 全体友方增益与全量 20+ 种怪物状态中文名（零英文残留） |
| 2026-12-07 | 新增纯数据驱动 12 英雄专属初始宝物体系：① 新建 `game/data/starter_relics.json` 与 `RelicDatabase`（`game/core/discovery/relic_database.gd`），为全部 12 位涌现英雄声明专属初始宝物；② `CombatState` 新增 `active_relics`、`zero_cost_played_this_turn`、`post_combat_relics_applied` 与 `get_relic_effect_int()`；③ `CombatController` 实现通用宝物执行原语（`orb_slots_min`、`start_orb`、`start_stars`、`start_all_enemies_status`、`first_turn_extra_draw`、`start_forge`、`start_hand_cards`、`start_hand_random_free`、`first_zero_cost_draw_per_turn`、`start_turn_summon_osty`、`post_combat_heal`），并将「奥斯提每回合自动召唤 1」规则完整收归为维克托初始宝物「缚魂匣」专属效果（无宝物不再白嫖自动复活），战后回血带幂等锁且与 `hp_healed` 同源联动 |
| 2026-12-07 | 修复亡灵契约师「血肉戏法（Sleight of Flesh）」负面状态全量联动：① 修复 `CombatController.apply_status_to_unit` 中 `temp_strength_down`（弱化之触/凌虐/尖啸/下砸/星灭）提前 return 跳过血肉戏法与 `on_status_applied` 的 Bug；② `_is_negative_status` 补全 `sic_em`、`oblivion`、`focus < 0`；③ 血肉戏法改为非攻击护甲可挡直接伤害（`indirect_kind: "sleight_of_flesh"`），避免错误吃力量/易伤/荆棘并彻底杜绝与涂毒（Envenom）递归死循环；④ 死亡使者（灾厄+虚弱双负面）稳定触发 2 次血肉戏法并在 `CombatView` 同怪错峰 0.22s 独立弹出死灵紫伤 |
| 2026-12-07 | 严格对标《杀戮尖塔 2》全 4 幕多怪遭遇数量、同种相位交错与寄生分裂机制：① `enemies_sts2_full.json` 补全全部 17 处缩水群怪遭遇至原版数量（一群史莱姆 2→4、一大群史莱姆 3→5、墨宝 2→3、真菌与史莱姆 2→3、红宝石劫掠者重装队 2→3、蟾蜍蝌蚪 1→2、双尾鼠 2→3、暗港野生动物 2→3、邪恶气体 2→3、外骨骼虫 2→3、许多外骨骼虫 3→4、盛碗虫群 3→4、一群异螨 3→4、直飞产卵虫 2→3、咬人卷轴 2→3、许多咬人卷轴 3→4、一些构装体 2→3）；② `EnemyDefinition` 新增 `split_on_death`、`CombatController._handle_enemy_zero_hp` 实现异蛙寄生虫击杀后当场分裂出 4 只首回合眩晕扭动虫（`enemies_spawned` 事件）；③ `CombatController.start_combat` 为同种多怪开局自动错开招式相位，杜绝齐步走 |
| 2026-12-10 | Phase 15.0 战斗核心引擎无副作用确定性快照克隆（`clone()` / `clone_for_search()`）：在 `SeededRNG`、`CardInstance`、`UnitState`、`RuleEngine`、`CombatState` 与 `CombatController` 完整实现纯内存深拷贝克隆接口，支持无剧本盲标签 Turn Beam Search 在真实战斗状态分支上预演 `play_card()` 与 `end_player_turn()` 而不产生任何 UI 信号或原状态副作用 |
| 2026-12-10 | Phase 15.1 修复【地狱狂徒（`hellraiser`）】批次抽牌吞牌与联动 Bug：① `CombatController` 实装《杀戮尖塔 2》标准 FIFO 批次抽牌与自动出牌队列（`begin_draw_batch` / `end_draw_batch` / `queue_or_play_triggered_card` / `_drain_auto_play_queue`，单批安全上限 `35`），确保整批 `Draw(N)` 先 100% 抽入 `state.hand` 再按 FIFO 顺序自动免费打出，根治【明耀打击】回牌顶吞光整批抽牌、见底洗牌自我连打以及【不休陀螺】在批次中途误判空手抢跑的问题；② `RuleEngine.register_rule` 新增 `"unique": true` 唯一二元能力支持并为 `hellraiser` 启用；③ `card_played` 事件补充 `auto_played` / `target_enemy_id` / `will_exhaust` 元数据并在 `run_tests.gd` 新增第 42 项 6 场景专项回归测试 |
| 2026-12-10 | Phase 15.2 修复储君【汇流（`convergence`）】全链路手牌保留机制：① `CardInstance.is_retain(state)` 统一纳管 `state.retain_hand_this_turn`、`well_laid_plans` 与 `retain_hand_turn` 单回合状态，单人与联机（`CoopCombatController`）100% 同源；② `ActionExecutor` 的 `retain_hand_turn` 同步为玩家挂载单回合状态 `retain_hand_turn = 1`（回合末自动衰减归零，血条下方实时亮起「保留手牌」矢量图标）；③ `RelicEffectEngine` 修复保留牌减费宝物（书签等）引用不存在字段 `cost_delta_combat` 的脚本错误（修正为 `combat_cost_modifier`） |
| 2026-12-10 | Phase 15.3 全量 311 件宝物逐件审计与战斗内状态钩子补齐：① `CombatController` 补齐玩家侧 `metallicize`（金属化回合末叠甲且跨回合不衰减）、`ritual`（仪式每回合初加力量）以及 `confused`（混乱抽牌时将可打出非 X 费卡牌耗能随机重设为 `0~3`，写入 `CardInstance.confused_cost_override`）；② `cards_tokens.json` 补齐 5 件 STS2 宝物引用的专属衍生牌 `miracle`（神迹）、`insight`（洞见）、`safety`（安全）与独立 SVG 卡画；③ `ActionExecutor` 的 `reboot_deck`（重启）同步计入 `shuffles_this_combat` 并派发 `RelicEffectEngine.on_deck_shuffled`（算盘生效）；④ `RelicEffectEngine` 修复节拍器 `every_n_orbs_aoe_damage` 为每满 N 个充能球均触发、统一补齐 `hp_lost.unit_hp` 与 `block_gained.total_block` 事件字段、兼容 `plated_armor -> plating` |
| 2026-12-10 | Phase 16.0 标准模式二 4 位原创角色 × 16 套非寄生核心机制底层战斗引擎扩展（零单卡硬编码、100% 物理隔离标准模式一）：① **时砂裁决者·溯光**时间轴原语：`CombatState.delayed_effects` 延时法阵队列与 `queue_delayed_effect` / `advance_delayed_effects` 快进引爆（支持 `time_compound` 时间复利与 `delayed_echo` 余波回响）、`stagger_shield` 缓释护盾拦截未格挡伤转入 `deferred_dmg` 时滞账本（下回合末结算，支持 `clear_deferred_dmg` 销账与反弹）、`rewind_last_played` 时间倒带与 `time_loop` 每回合首牌回牌顶减费、`stasis` 凝滞（与 `DamageCalculator` 意图预览同源每层降攻 3 点）；② **共振铁卫·裂音**声波与空间原语：`resonance` 共振叠满 10 层当场清敌全甲 + 20 点音爆伤（支持 `aftershock` 余震与 `resonance_amp` 增幅）、`buff_adjacent_hand` / `play_both_edges` / 侧翼 `is_flank` 手牌空间阵型、`unbroken_block_last_turn` 余甲记忆与 `kinetic_recycle` 动能回收、`magnetized` 磁极力场（命中吸 2 甲 + 50% 群体溅射传导）；③ **诡契千面·幻戏**意图与博弈原语：`enemy_attack_intent_total` 意图劫掠、同费对子 `on_poker_pair` 与连续三费顺子 `on_poker_straight` + `adjust_hand_cost` 改点、`trick_bomb` 嫁祸诡牌（敌出手前自爆 + `detonate_trick_bomb` 主动引爆）与 `swap_junk_to_trick` 废牌魔术掉包；④ **禁忌炼金师·墨枢**元素与炼金原语：`burn_mark` 火印 + `frost_mark` 霜印 1:1 碰撞穿甲融毁爆炸并回甲、`purge_self_debuffs`（含转移敌方）与 `plunder_enemy_strength` 双刃夺力、`spend_block` 拆甲投炉、`CardInstance` 战中涂油永久词条附魔（`coat_hand_oil`）；全部新增字段完整接入 `clone()` 无副作用束搜索快照 |
