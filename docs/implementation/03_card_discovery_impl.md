# 03 - 卡牌探索与牌池收敛引擎实现设计

- **文档状态**：`Phase 6.3.7 已定稿（160,000 场纯升级版去伪协同聚类 + 升/未升级合为一卡 + 1中1大聚类发牌 + 商店与奖励升级版低概率稀缺化）`
- **对应产品文档**：[03_card_discovery.md](../design/03_card_discovery.md)

---

## 1. 职责边界
负责评估玩家当前卡组的机制标签分布、计算正在成型的角色倾向称号（Build Archetype Identity），并为 Phase 1 战前选牌界面提供标准候选牌池、推荐预设构筑与最小牌数合法性校验。

---

## 2. 子模块划分（Phase 1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `BuildProfile` | `game/core/discovery/build_profile.gd` | 统计任意卡组 ID 列表的机制标签权重分布，输出主导机制列表与当前演化称号（如“未定型旅者” -> “血怒觉醒者” / “灰烬契约师” / “铁血破阵者”） |
| `DeckDraftService` | `game/core/discovery/deck_draft_service.gd` | 管理选牌草稿状态（添加/移除卡牌、一键升级切换 `toggle_upgrade_card`、套用推荐卡组、清空、校验最小牌数 5 张） |
| `CardRewardService` | `game/core/discovery/card_reward_service.gd` | 战后 5 选 1 奖励卡牌随机采样服务：按关卡与难度动态计算白/蓝/金稀有度高爽感权重（蓝/金高频可见，保底至少 1 张蓝/金卡）及随机升级版（`+`）概率，排除初始基础卡与不可打出状态牌 |

---

## 3. 交互机制
- 战前选牌 UI（`DeckDraftView`）通过 `DeckDraftService` 增减选牌，每次变动重新调用 `BuildProfile.analyze(deck_ids, card_db)` 刷新机制进度条与当前角色倾向称号。
- 点击“开始战斗”时，`DeckDraftService` 输出最终 `deck_ids: Array[String]` 交由主流程启动 `CombatController`。

---

## 4. 实现原则
1. **不硬编码职业切换**：英雄称号与倾向完全由 `BuildProfile` 动态统计卡牌 `mechanic_tags` 计算得出。
2. **面向未来千卡平滑演进**：`BuildProfile` 输出的标准标签权重字典将在 Phase 2 直接作为 `CandidateFilter & WeightCalculator` 的核心输入，无需推倒重来。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化卡牌探索与牌池收敛引擎实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 `BuildProfile` 动态构筑画像与 `DeckDraftService` 选牌服务路径与接口 |
| 2026-12-02 | Phase 2.6.1 新增 `CardRewardService` 战后 5 张奖励卡牌采样服务（普通关白35%/蓝42%/金23%、精英关白22%/蓝43%/金35%，保底蓝金，随关/难度动态升级率）与 `DeckDraftService.toggle_upgrade_card()` |
| 2026-12-03 | Phase 5.0 离线牌对胜率协同聚类与三层投票发牌：1) 新增离线蒙特卡洛仿真生成器 `tools/compute_card_synergy_clusters.awk`，对铁甲战士 86 张 + 静默猎手 86 张全牌池跑 25,000 局对局仿真输出 `game/data/card_synergy_clusters.json`（每张非基础牌 Top-5 胜率聚类 + 6 大宏观聚类涌现角色，严格校验 2 张专属初始牌 100% 为 `common` 白卡）；2) 新增纯逻辑服务 `CardSynergyService`（`game/core/discovery/card_synergy_service.gd`），排除 4 张基础打击/防御后对玩家当前牌组投票计算小聚类（硬约束 ≥10 张，默认 12 张）/ 中聚类（28 张）/ 大聚类（56 张）/ 全局四层；3) 升级 `CardRewardService.roll_reward_cards`（战后 5 张 = 1 小 + 1 中 + 1 大 + 2 全局）与 `RunMapService.roll_shop_cards`（商店 6 张 = 1 小 + 1 中 + 1 大 + 3 全局），全部结合白/蓝/金稀有度出现频率权重与去重；4) `DeckDraftService` 新增 `set_deck_ids()` 支持套牌模式一键载入各角色初始牌 |
| 2026-12-03 | Phase 5.1 升级为 Godot 4.3 真战斗引擎离线实战仿真流水线：1) `CombatController.start_combat()` 新增可选 `run_bonuses["base_turn_draw_override"]` 供仿真精确锁定每回合基础抽 4 张（不影响正常游戏 5 抽）；2) 新增无头实战仿真器 `game/tools/sim_real_combat_synergy.gd`（内置四层懂全流派战术出牌 AI：牌序控制、精确斩杀/按需叠甲、消耗/弃牌智能选牌、多目标转火），采用 **3打击 + 3防御 + 10构筑牌 = 16张** 且 **基础抽 4 张** 实打三大经典标杆战（第三幕三骑士 + 第三幕永世沙漏 + 第一幕仪式兽）；3) 新增 4 核并发聚合器 `tools/merge_real_sim_results.py` 与云端工作流 `.github/workflows/sim_real_combat.yml`，跑完 18,000 场真战后自动更新 `game/data/card_synergy_clusters.json` 及三战分项 MD/CSV/交互网页报告 |
| 2026-12-04 | Phase 5.2 基于 18,000 场真战协同图执行纯无监督 Newman-Girvan 模块度聚类（$Q=0.3975$，`tools/apply_emergent_role_clusters.awk`）重新涌现并定义 6 大跨职业原创角色（裂穹碎星·雷恩 / 幽冥毒主·墨菲斯 / 苍蛇影皇·凛夜 / 玄甲幻影·苍穹 / 狱焰血壁·阿修罗 / 魔影剑尊·刹那），严格从各自真实社区内选取 2 张代表性 `common` 白卡配 4 打击 + 4 防御构成初始 10 牌，并同步更新 6 张全新立绘与 `game/data/card_synergy_clusters.json`（Schema v5.2） |
| 2026-12-04 | Phase 5.6 升级真战仿真与相关性聚合规则（Schema v5.6）：1) `sim_real_combat_synergy.gd` 将全部 168 张非基础牌的未升级版与升级版（`+`）共 **336 个独立卡牌变体**全部投入 Godot 4.3 真战引擎（含 Phase 5.4 完整 STS2 精英/Boss 机制）实打 **12,000 套卡组 = 36,000 场真战**；2) `merge_real_sim_results.py` 对任意两张基础牌 $A, B$ 严格按 `max(S(A,B), S(A+,B), S(A,B+), S(A+,B+))` 取 4 形态组合最高相关性并记录最佳升级形态，同步升级 `tools/synergy_report.html` 展示白板胜率与升级+胜率对比 |
| 2026-12-05 | Phase 6.0 全面升级为【整体卡组胜率相关性聚类引擎】（Schema v6.0）：1) 仿真器 `sim_real_combat_synergy.gd` 恢复标准每回合抽 5 张并重构 4 场黄金梯度标杆战（异蛙寄生虫状态战 / 红宝石劫掠者三人组群怪战 / 旧日雕像蓄力重斩战 / 仪式兽 Boss 战，目标胜率 25%~65% 消除地板效应），100% 跨职业自由开放抽样并同步采集「高胜率胜利卡组」共现结构，云端 4 核实打 20,000 套跨职业卡组 = 80,000 场真战；2) 聚合器 `merge_real_sim_results.py` 彻底剥离单卡主效应，采用超加性经验贝叶斯净交互提升（`Expected = Sc(A)+Sc(B)-μ_global`，`K=18` 置信收缩消除小样本胜者诅咒后取 4 形态最高值）融合高胜率胜利卡组 PPMI 生成完整对称 `N×N` 稠密净协同矩阵（零手工 tag 硬凑、零职业偏见），并经对称归一化谱分解提取每张牌的 12 维胜利构筑潜空间向量；3) 运行时 `CardSynergyService.compute_tiered_clusters()` 将玩家当前整套卡组作为整体（保留已升级牌 `×1.35` 与能力/金卡 `×1.18` 核心意图权重、抑制多拷贝垄断），综合「全卡组稠密净协同均值(52%) + 核心引擎 Top-2 共鸣(20%) + 整体卡组胜利质心余弦相似度(22%) + 单卡实战胜率增益(6%) - 过量重复惩罚」实时降序，严格按**逐层嵌套包含**划分 **小聚类(前 10 张) / 中聚类(前 20 张) / 大聚类(前 50 张)**，完全跨职业开放 |
| 2026-12-05 | Phase 6.1 深化提纯（Schema v6.1）：1) 修复「预判(anticipate/+)」「预备打击(setup_strike+)」「尖啸(piercing_wail/+)」「凌虐(mangle+)」临时状态双写导致回合末未清零或人工制品反加力量 Bug；2) 相关性仿真全部统一使用 **165 张已升级版本（`id+`）** 在难度 4 精英标杆下实打 80,000 场真战（采样密度 ×4，胜率精准命中 ~50% 信息熵峰值；实际发牌仍按常规概率给出未升级版）；3) 以高胜率获胜卡组为单位执行球面 K-Means（k=6）重新聚类划分 6 大角色，从每个获胜卡组簇中甄选 2 张代表性初始牌（允许 `common` 白卡或 `uncommon` 蓝卡，严禁金卡） |
| 2026-12-05 | Phase 6.3 纯净去伪协同与去强牌霸榜（Schema v6.3，旧版线性基准数据已完整归档至 `docs/data_tables/archive/card_synergy_clusters_v6.1_raw_linear.json`）：1) 修复仿真 AI 解析 `{"source":"x_cost"}` 导致旋风斩/串刺/萎靡估值偏低的根因，并将云端 4 核并行真战翻倍至 **40,000 套卡组 = 160,000 场纯升级版真战**；2) 聚合引擎升级为 **Log-Odds（对数几率）超加性交互 + 贝叶斯收缩（`K=45`）+ Wald 统计显著性门控（`z0=1.5`）+ 双向去 Hub 化（Mutual Z-Score Doubly-Centering）**，彻底消除低基数烂牌线性伪协同与万能强牌枢纽霸榜；3) `CardSynergyService` 局内推荐公式剥离单卡基准胜率项（`wr_delta` 归零），纯由 `0.45×去Hub全卡组净协同 + 0.30×核心2张引擎共鸣 + 0.25×12维纯净套路空间` 驱动奖励与商店发牌 |
| 2026-12-05 | Phase 6.3.2 奖励与商店发牌槽位拓宽与本局已见衰减：① `CardRewardService` 聚类槽位由 `1小+1中+1大` 调整为 **中聚类(20)随机 1 张 + 大聚类(50)随机 2 张**（战后 5 张 = `1中+2大+2全局`，商店 6 张 = `1中+2大+3全局`），池内按稀有度权重公平随机抽取，增强肉鸽变化感；② `CardSynergyService` 新增整局已出现卡牌频次账本（`_run_seen_card_counts`，新局 `_begin_new_run` 自动清零），奖励与商店每次发牌后自动记账并对已出现 $k$ 次的卡牌施加 `1 / (1 + 2.2k)` 频率衰减（1次降为 31%，2次降为 18.5%），显著降低老面孔反复刷屏 |
| 2026-12-06 | Phase 6.3.7 聚类收敛精简与升级版低概率稀缺化：① **大幅降低升级版（`+`）出现率**：`CardRewardService.calc_upgrade_probability()` 将战后卡片奖励升级率由旧版 25%~72% 压低至 **3%~12%**（首关 3% 起步、高关封顶 12%），商店升级率由旧版 45% 压低至 **4%~6%**；② **升级与未升级版 100% 当作同一张牌来看**：`CardSynergyService.compute_tiered_clusters()` 移除升级牌 `×1.35` 权重偏置，升/未升级卡组输出完全一致的聚类排名；抽牌去重与本局已见频次账本统一按基础 ID 合并计数与互斥；③ **获胜相关性聚类严格只看升级版**：新增 `CardSynergyService.is_upgraded_only_model()` 校验 160,000 场纯升级版真战聚类模型；④ **聚类发牌槽位精简为各 1 张**：战后 5 选 1 改为 **`1 中聚类 + 1 大聚类 + 3 全局随机`**，商店 6 张改为 **`1 中聚类 + 1 大聚类 + 4 全局随机`** |
| 2026-12-06 | Phase 6.3.9 已出现卡牌频率大幅压低 + 聚类高频重复自动取消熔断：① `CardSynergyService.calc_seen_frequency_multiplier()` 升级为强指数级陡降（未见 `1.0` → 出现 1 次 `0.08` 降 12.5 倍 → 2 次 `0.015` 降 66 倍 → ≥3 次 `0.003` 降 330 倍，权重下限同步下调至 `0.0005`）；② `CardRewardService._roll_tiered_synergy_cards()` 新增中/大聚类高频熔断机制（`_should_cancel_cluster_pool()` + 单卡高频拦截）：当中/大聚类池内高频老面孔过多（无全新牌且存在高频牌，或高频占比 ≥50% 且全新牌 <3 张）或本次抽到已出现 ≥2 次（及 70% 概率抽到已出现 1 次）的重复牌时，自动**取消本次聚类槽位**并直接回退至全局池抽取低频全新卡牌，`source_tier` 诚实标记为 `global` |
| 2026-12-06 | Phase 7.0 全范围五职业胜率相关性计算 + 标准模式隔离 + 先古之民发牌禁止：① 新增 `core_defect`（故障机器人 86 张）、`core_regent`（储君 86 张）、`core_necrobinder`（亡灵契约师 86 张）独立卡包，并将静默猎手 `suppress`/`wraith_form` 稀有度修正为官方 `"ancient"`（全库共 10 张职业先古牌）；② `CardSynergyService` 拆分 `is_eligible_synergy_card()`（允许全 5 职业与先古之民卡牌全部参与胜率相关性计算与云端真战仿真）与 `is_eligible_offer_card(def, allowed_pools)`（严禁先古之民牌出现在奖励与商店页面，且按模式隔离职业池：标准模式仅开放 `["ironclad", "silent"]`，套牌模式开放全 5 职业）；③ `sim_real_combat_synergy.gd` 与 `merge_real_sim_results.py` 升级为全范围 5 职业 + 先古之民真战仿真（保持标准模式 6 角色初始代表牌为铁甲/静默白蓝卡） |
| 2026-12-06 | Phase 7.1 全范围 12 角色重聚类 + 标准模式全面融合 5 职业：① 基于 160,000 场五职业真战生成的 411 卡最新 12 维谱嵌入与净协同矩阵执行 K=12 球面谱聚类（`tools/apply_12_emergent_roles.awk`），涌现 12 位均衡角色（26~43 张/簇，含 6 老 + 6 新原创角色：`sovereign_smith`/`frost_automaton`/`doom_harbinger`/`astral_conjurer`/`star_nomad`/`ashen_lich`），每角色严格携带 `4 打击 + 4 防御 + 2 张高协同白/蓝代表牌`（24 张互不重复，严禁金卡与先古牌）；② `CardSynergyService.STANDARD_ALLOWED_POOLS` 正式升级为全 5 职业 `["ironclad", "silent", "defect", "regent", "necrobinder"]`，标准模式全面融入全部 12 角色与 5 职业全部可发放卡牌，同时继续通过 `is_eligible_offer_card` 100% 严禁 10 张先古之民（`ancient`）牌出现在奖励与商店页面；③ 同步升级 `tools/merge_real_sim_results.py` 支持 K=12 全 5 职业角色聚类 |
| 2026-12-06 | 升级整套卡组五档渐进推荐体系 + 数字档位角标 + 稀缺度权重精调：① `CardSynergyService` 严格按整套牌组实时推荐最值得拿的卡牌划分 5 档逐层嵌套：`第1档(Top 10) ⊂ 第2档(Top 20) ⊂ 第3档(Top 50) ⊂ 第4档(Top 80) ⊂ 第5档(Top 120) ⊂ 全局(401)`；② `CardRewardService` 槽位升级：卡牌奖励（5 张）= `第2/3/4/5档各1张 + 全局随机1张`；商店页面（6 张）= `第2/3/4/5档各1张 + 全局随机1张 + 剩余第6张从第5档(Top 120)随机出`，均支持高频防刷屏熔断；③ 档内随机严格遵循稀缺度阶梯：`普通白卡(1.35/1.15) > 罕见蓝卡(0.52/0.62) > 稀有金卡(0.16/0.26)`，且已升级卡牌(+)作为独立高稀缺度修饰（商店 4%~6%、战后 3.5%~10%，叠加白 1.0x / 蓝 0.85x / 金 0.65x 稀缺系数），显著比罕见蓝卡更稀缺；④ `CardView` 右上角角标改为纯数字 `1 / 2 / 3 / 4 / 5`（取消大中小文字，全局随机隐藏） |
| 2026-12-06 | 纯化整套卡组协同排序（严格遵循公平选择即因果、零强牌偏置）：① 彻底移除卡组内对金卡/能力牌的 `×1.18` 权重倾斜，玩家主动选入的每一张非基础牌 100% 平等发声；② 新增 `_extract_deck_prototypes()` 确定性双核子原型提取（满足 ≥4 卡、每簇 ≥2 卡且两簇质心余弦 < 0.55 时启用双核 `0.80*max + 0.20*min`），并将局部核心共鸣升级为 Top-3 协同（`0.50/0.30/0.20`），公式为 `0.40*全卡组均值 + 0.35*Top3局部共鸣 + 0.25*原型余弦`，确保认真搭单核/双核精准回报、杂乱摆烂绝不兜底喂强牌 |
| 2026-12-06 | 12 角色开局初始牌组全量闭环自洽审计与零废牌门禁：① 逐一审计全部 12 位涌现角色的 24 张初始白/蓝代表牌，将 4 组存在开局废牌或机制冲突的组合替换为 100% 开局自洽的高协同白/蓝代表牌对（`cinder_breaker`：`rattle+radiate` → `burning_pact+feel_no_pain`；`inferno_warden`：`capture_spirit+rupture` → `bloodletting+rupture`；`demon_blademaster`：`glasswork+bulk_up` → `darkness+loop`；`ashen_lich`：`spur+calcify` → `spur+bone_shards`），重跑 `tools/apply_12_emergent_roles.awk` 更新 `game/data/card_synergy_clusters.json`；② 在 `game/tests/run_tests.gd` 第 31 项固化 `_assert_starter_pair_self_consistent()` 10 条通用开局闭环防废牌硬校验规则（覆盖奥斯提召唤/攻击、自伤、消耗、耗星、充能球与球槽冲突、铸剑、小刀、弃牌、中毒、灾厄），永久防止出现无法触发的废牌初始卡组 |
| 2026-12-07 | 推荐排序「前置机制因果门控 + 单点抽样毛刺防尖刺抑制」（标本兼治第一步，彻底消除零前置废牌混入高协同推荐档）：① `CardSynergyService` 新增纯数据驱动的 `_extract_card_mechanic_roles()`（动态扫描 11 类机制产出 `provides` 与纯消费/纯放大依赖 `requires_only`：充能球、冰球、奥斯提、星星、铸剑、中毒、小刀、自伤、消耗、灾厄、纯弃牌）；当候选牌是离开前置机制即 0 收益的纯消费/放大端（如无球时的 `loop`/`hailstorm`、无奥斯提时的 `calcify`、无铸剑时的 `parry` 等）且当前卡组 0 产出源时，施加 `-3.5` 因果隔离将其移出第 1~5 档；所有机制产出开启牌完全放行，拿到产出牌后消费端立即自然解锁；② 当卡组 ≥3 张构筑牌且某候选牌仅靠 1 张牌冒出孤立高正分、其余所有牌均 `<= 0.02` 时，对单点尖刺 `core_pair_syn` 乘以 `0.30` 阻尼；③ 在 `run_tests.gd` 补充纯造牌流卡组（光谱偏移+超质量体+下去！）零废牌门禁与补入冰球牌立刻解锁回归测试 |
| 2026-12-07 | 升级云端 16 核并发 640,000 场五职业真战重算流水线（标本兼治第二步）：① `.github/workflows/sim_real_combat.yml` 升级为 4 Runner × 4 核 = 16 核矩阵并发（160,000 套卡组 = 640,000 场真战，较旧版 16 万场样本量 ×4，每对牌平均共现 ~85 次），合并后自动执行 `apply_12_emergent_roles.awk` 锁定 12 位开局闭环自洽角色并通过全量 36 项自动化测试后回写 `main`；② `tools/merge_real_sim_results.py` 针对 411 卡（84,255 对）高维多重检验将收缩阈值与显著性门控调强至 `PRIOR_K=65.0`、`Z_GATE=1.85`、PPMI 置信 `36.0`，彻底清洗抽样假阳性毛刺 |
| 2026-12-07 | 卡牌奖励、商店与宝箱页右上角角标升级为【对当前卡组的实际推荐排名】：① `CardSynergyService.compute_tiered_clusters()` 同步输出 `ranks: Dictionary`（`card_id -> 1-based 精确排名`），`CardRewardService` 与 `RunMapService` 透传 `synergy_rank`；② `CardView` 新增 `set_synergy_rank_badge(rank)`，右上角胶囊直接展示该卡牌在当前卡组推荐排序中的实际名次（如 `1`、`14`、`63`、`218`，含全局随机牌在内的所有候选牌全部诚实展示实际排名，自适应 1~3 位数宽度并按区间平滑区分色阶：Top 10 金 / Top 20 蓝 / Top 50 绿 / Top 80 紫 / Top 120 玫 / >120 银灰）；③ `CombatView`、`ShopView`、`RunMapView` 全部接入 `set_synergy_rank_badge()` 并补齐自动化测试校验 |
| 2026-12-07 | 相关性纳入「自身这张牌」+ 6 大反直觉根因全量根治：① **含自身自协同闭环**：`sim_real_combat_synergy.gd` 改为 60% 卡组含 1 组随机同名 2 拷贝并严格分离 `single_*`（1-copy 无偏基线）与 `pair[u:u]`（2-copy 观测），`merge_real_sim_results.py` 采用防低胜率饱和基准 `max(logit(A1), 2*logit(A1)-logit(mu))` 计算 411 卡完整对角线自协同 `syn_matrix[i][i]`（根除弱牌/开关牌 2-copy Floor Saturation 伪正自协同）并映射到与异卡协同统一的无偏量纲，`CardSynergyService` 取消 `if did == cid: continue` 与 `get_pair_synergy(a,a)=0`，使卡组中已有的同名牌直接参与加权、核心共鸣与排名；② **唯一二元开关能力牌隔离**：识别 10 张引擎布尔开关能力牌（`barricade`/`corruption`/`well_laid_plans`/`unmovable`/`reaper_form`/`feral`/`tracking`/`hellraiser`/`master_planner`/`forbidden_grimoire`），在 AI、矩阵后验与线上推荐中第 2 张彻底隔离出高协同档；③ **根治 3 大仿真 AI 核弹 Bug**：修复第 444 行 `int(Dictionary)` 导致 15 张动态段数牌（根除/恶魔之焰/旋风斩/串刺/弹幕齐射等）抽到即崩溃空过、且连累 `well_laid_plans` 与 `offering+whirlwind` 变 `-1.200` 的严重缺陷；补齐 `add_named_card_to_hand`/`fill_hand_with_card` 小刀/灵魂估值及 `conditional.then_actions` 实时求值（修复刀刃之舞、碎骨、牺牲等）；④ **剔除 20 张联机专属卡**：`_init_pool()` 严格过滤 `multiplayer_only/coop`，矩阵恢复 411×411 纯净单人池；⑤ **全量修正 `_extract_card_mechanic_roles`**：修复 `bulk_up` 负球槽误杀、`then_actions` 漏扫，补齐充能球/闪电球/小刀/灵魂/虚无/灾厄/中毒/奥斯提动态源纯 0 收益前置门控并补全 `run_tests.gd` 回归断言 |
