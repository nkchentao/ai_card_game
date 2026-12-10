# 项目设计文档总索引（双轨体系）

本项目采用 **“产品设计文档（What & Why）+ 实现设计文档（How）”双轨一一对应** 的管理模式，并严格执行 [AGENTS.md](../AGENTS.md) 中规定的 **文档与代码实时双向对齐铁律**。

---

## 模块状态看板

| 编号 | 模块名称 | 产品设计文档 (`docs/design/`) | 产品状态 | 实现设计文档 (`docs/implementation/`) | 实现设计状态 | 代码同步状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 00 | 总纲与全局架构 | [00_overview.md](./design/00_overview.md) | Phase 1 定稿 | [00_architecture_principles.md](./implementation/00_architecture_principles.md) | Phase 1 定稿 | Phase 1 已同步 |
| 01 | 核心战斗系统 | [01_combat_core.md](./design/01_combat_core.md) | Phase 1 定稿 | [01_combat_engine_impl.md](./implementation/01_combat_engine_impl.md) | Phase 15.3 定稿 | Phase 15.3 已同步（ECA规则引擎+地狱狂徒FIFO批次抽牌队列+储君汇流全链路保留+玩家金属化/仪式/混乱/宝物衍生牌全钩子闭环+无UI状态克隆 `clone_for_search()`） |
| 02 | 机制体系与千卡标签 | [02_mechanics_and_cards.md](./design/02_mechanics_and_cards.md) | Phase 2.0 定稿 | [02_card_and_mechanic_impl.md](./implementation/02_card_and_mechanic_impl.md) | Phase 15.2 定稿 | Phase 15.2 已同步（模式一零污染 + 四维因果爽感评估器 v3.3 + 模式二首位独立角色「烬影猎手·溟烟」55 张卡牌逐张 1:1 严格对标 STS2 同稀有度同费用标尺校准） |
| 03 | 卡牌探索与牌池收敛 | [03_card_discovery.md](./design/03_card_discovery.md) | Phase 1 定稿（远期待深化） | [03_card_discovery_impl.md](./implementation/03_card_discovery_impl.md) | Phase 15.0 定稿 | Phase 15.0 已同步（模式一 12 英雄反固化轻开局 + 模式二首位聚焦角色 K=1「烬影猎手·溟烟」55×55 19.2 万场真战矩阵与轻宝物「烬影轻戒」） |
| 04 | 关卡与地图节点 | [04_level_and_map.md](./design/04_level_and_map.md) | Phase 1 定稿（远期待深化） | [04_level_and_map_impl.md](./implementation/04_level_and_map_impl.md) | Phase 5.6 定稿 | Phase 5.6 已同步（STS1:1纵向15层+Boss×7轨无交叉广域纯图标地图） |
| 05 | 难度曲线与敌人 AI | [05_difficulty_scaling.md](./design/05_difficulty_scaling.md) | Phase 1 定稿（远期待深化） | [05_difficulty_scaling_impl.md](./implementation/05_difficulty_scaling_impl.md) | Phase 5.4 定稿 | Phase 5.4 已同步（三幕四版81场遭遇+全精英/Boss官方特性1:1精准对齐） |
| 06 | 遗物、成长与存档 | [06_relics_and_progression.md](./design/06_relics_and_progression.md) | Phase 10.0 定稿 | [06_progression_and_save_impl.md](./implementation/06_progression_and_save_impl.md) | Phase 15.3 定稿 | Phase 15.3 已同步（全库 311 件宝物 100% 生效审计修复 + 营火壶铃/杠铃举重交互 + 商店实时打折升级 + 召唤铃铛递归拾起 + 第 44 项全量自动化测试） |
| 07 | 美术规范与三端 UI | [07_art_and_ui.md](./design/07_art_and_ui.md) | Phase 1.5 定稿 | [07_ui_and_assets_impl.md](./implementation/07_ui_and_assets_impl.md) | Phase 15.3 定稿 | Phase 15.3 已同步（营火举重UI+休息处/商店顶栏宝物栏+混乱状态图标+6~9张战利品选牌自适应+跨回合飞牌+放弃二次确认与全程重开上房） |
| 08 | 局域网联机合作模式 | [08_lan_coop_multiplayer.md](./design/08_lan_coop_multiplayer.md) | Phase 8.0 定稿 | [08_lan_coop_multiplayer_impl.md](./implementation/08_lan_coop_multiplayer_impl.md) | Phase 8.1 定稿 | Phase 8.1 已同步（首页三模式+IP:Port局域网直连+2~4人STS2全规则+20联机专属卡+36项全绿验收） |

---

## 协作推进节奏
1. **先产品后实现**：逐模块把 `docs/design/` 中的玩法规则讨论定稿；
2. **再对齐实现设计**：依据定稿的产品文档细化对应 `docs/implementation/` 的子模块划分、交互机制与实现原则；
3. **对齐后按阶段编码**：进入开发阶段后，严格按实现文档编写代码与云端测试，每次阶段完成后自动推送验证并部署 HTML5 供手机试玩；
4. **变更必双同步**：后续若修改任何实现原则或子模块划分，必须立即同步重构受影响代码；若编码调整模块设计，必须同步更新对应实现文档与本看板。
