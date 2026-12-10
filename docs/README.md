# 项目设计文档总索引（双轨体系）

本项目采用 **“产品设计文档（What & Why）+ 实现设计文档（How）”双轨一一对应** 的管理模式，并严格执行 [AGENTS.md](../AGENTS.md) 中规定的 **文档与代码实时双向对齐铁律**。

---

## 模块状态看板

| 编号 | 模块名称 | 产品设计文档 (`docs/design/`) | 产品状态 | 实现设计文档 (`docs/implementation/`) | 实现设计状态 | 代码同步状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 00 | 总纲与全局架构 | [00_overview.md](./design/00_overview.md) | Phase 1 定稿 | [00_architecture_principles.md](./implementation/00_architecture_principles.md) | Phase 1 定稿 | Phase 1 已同步 |
| 01 | 核心战斗系统 | [01_combat_core.md](./design/01_combat_core.md) | Phase 1 定稿 | [01_combat_engine_impl.md](./implementation/01_combat_engine_impl.md) | Phase 5.4 定稿 | Phase 5.4 已同步（ECA规则引擎+STS2全精英/Boss官方机制1:1实装） |
| 02 | 机制体系与千卡标签 | [02_mechanics_and_cards.md](./design/02_mechanics_and_cards.md) | Phase 2.0 定稿 | [02_card_and_mechanic_impl.md](./implementation/02_card_and_mechanic_impl.md) | Phase 14.0 定稿 | Phase 14.0 已同步（模式一 467 卡零污染 + Neural Fun Critic v1 模拟人脑神经爽感模型 AUC=0.9745 闭环驱动重造模式二 v6「三总线超高密度互咬 100 牌」，整局神经分 75.1→86.8~87.8，P25~P75=90~99.3 对齐 STS2 单职业，关联割裂 0.3%、0 坏死卡） |
| 03 | 卡牌探索与牌池收敛 | [03_card_discovery.md](./design/03_card_discovery.md) | Phase 1 定稿（远期待深化） | [03_card_discovery_impl.md](./implementation/03_card_discovery_impl.md) | Phase 14.0 定稿 | Phase 14.0 已同步（模式一 12 英雄反固化轻开局 + 模式二 v6 100 牌 25.6 万场真战矩阵与新 K=3 聚焦涌现英雄：焚毒炉师·雷骁 / 诡影赌徒·溟烟 / 裂甲战灵·枯骸） |
| 04 | 关卡与地图节点 | [04_level_and_map.md](./design/04_level_and_map.md) | Phase 1 定稿（远期待深化） | [04_level_and_map_impl.md](./implementation/04_level_and_map_impl.md) | Phase 5.6 定稿 | Phase 5.6 已同步（STS1:1纵向15层+Boss×7轨无交叉广域纯图标地图） |
| 05 | 难度曲线与敌人 AI | [05_difficulty_scaling.md](./design/05_difficulty_scaling.md) | Phase 1 定稿（远期待深化） | [05_difficulty_scaling_impl.md](./implementation/05_difficulty_scaling_impl.md) | Phase 5.4 定稿 | Phase 5.4 已同步（三幕四版81场遭遇+全精英/Boss官方特性1:1精准对齐） |
| 06 | 遗物、成长与存档 | [06_relics_and_progression.md](./design/06_relics_and_progression.md) | Phase 10.0 定稿 | [06_progression_and_save_impl.md](./implementation/06_progression_and_save_impl.md) | Phase 11.1 定稿 | Phase 11.1 已同步（STS2 298件官方宝物全渠道掉落 + 模式一 12 英雄轻量微调初始宝物反固化升级） |
| 07 | 美术规范与三端 UI | [07_art_and_ui.md](./design/07_art_and_ui.md) | Phase 1.5 定稿 | [07_ui_and_assets_impl.md](./implementation/07_ui_and_assets_impl.md) | Phase 13.1 定稿 | Phase 13.1 已同步（首页四入口+1×3模式二立绘+杀戮尖塔3首BGM与25种音效+防误点放弃二次确认与全程全界面重开回上一房间） |
| 08 | 局域网联机合作模式 | [08_lan_coop_multiplayer.md](./design/08_lan_coop_multiplayer.md) | Phase 8.0 定稿 | [08_lan_coop_multiplayer_impl.md](./implementation/08_lan_coop_multiplayer_impl.md) | Phase 8.1 定稿 | Phase 8.1 已同步（首页三模式+IP:Port局域网直连+2~4人STS2全规则+20联机专属卡+36项全绿验收） |

---

## 协作推进节奏
1. **先产品后实现**：逐模块把 `docs/design/` 中的玩法规则讨论定稿；
2. **再对齐实现设计**：依据定稿的产品文档细化对应 `docs/implementation/` 的子模块划分、交互机制与实现原则；
3. **对齐后按阶段编码**：进入开发阶段后，严格按实现文档编写代码与云端测试，每次阶段完成后自动推送验证并部署 HTML5 供手机试玩；
4. **变更必双同步**：后续若修改任何实现原则或子模块划分，必须立即同步重构受影响代码；若编码调整模块设计，必须同步更新对应实现文档与本看板。
