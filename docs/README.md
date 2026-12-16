# 项目设计文档总索引（双轨体系）

本项目采用 **“产品设计文档（What & Why）+ 实现设计文档（How）”双轨一一对应** 的管理模式，并严格执行 [AGENTS.md](../AGENTS.md) 中规定的 **文档与代码实时双向对齐铁律**。

> **最新会话上下文与用户要求交接存档**：清理对话上下文（`/clear`）后请优先阅读 [2026-12-16_full_context_and_solutions.md](./handoff/2026-12-16_full_context_and_solutions.md)，内含全部用户要求台账、工程红线、最终解决方案及当前五角色全融合 A10 胜率冲刺（`AI-v23` / Run `49803023831`）的无缝接续指令。

---

## 模块状态看板

| 编号 | 模块名称 | 产品设计文档 (`docs/design/`) | 产品状态 | 实现设计文档 (`docs/implementation/`) | 实现设计状态 | 代码同步状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 00 | 总纲与全局架构 | [00_overview.md](./design/00_overview.md) | Phase 1 定稿 | [00_architecture_principles.md](./implementation/00_architecture_principles.md) | Phase 1 定稿 | Phase 1 已同步 |
| 01 | 核心战斗系统 | [01_combat_core.md](./design/01_combat_core.md) | Phase 20.2 定稿 | [01_combat_engine_impl.md](./implementation/01_combat_engine_impl.md) | Phase 20.2 定稿 | Phase 20.2 已同步（新增对标 STS2 A10 No SL 级束搜索自动战斗求解器 `CombatAISolver` 与战斗顶栏右上角【AI托管】开关） |
| 02 | 机制体系与千卡标签 | [02_mechanics_and_cards.md](./design/02_mechanics_and_cards.md) | Phase 19.0 定稿 | [02_card_and_mechanic_impl.md](./implementation/02_card_and_mechanic_impl.md) | Phase 19.0 定稿 | Phase 19.0 已同步（模式一12职业 + 模式二全新单角色【藏锋】62张专属四机制混搭牌与《断剑残片》） |
| 03 | 卡牌探索与牌池收敛 | [03_card_discovery.md](./design/03_card_discovery.md) | Phase 21.0 定稿 | [03_card_discovery_impl.md](./implementation/03_card_discovery_impl.md) | Phase 21.0 定稿 | Phase 21.0 已同步（完整补齐 STS2 34瓶药水动态掉落/商店/战斗UI + 全3幕先古之民8大实体赐福 + Lv.5对齐A10 + AI药水/跨回合前瞻/先古三选一推荐） |
| 04 | 关卡与地图节点 | [04_level_and_map.md](./design/04_level_and_map.md) | Phase 18.1 定稿 | [04_level_and_map_impl.md](./implementation/04_level_and_map_impl.md) | Phase 18.1 定稿 | Phase 18.1 已同步（STS1:1纵向15层+Boss地图 + 营火休息处邪教徒【献祭】删牌获永久开局仪式与金色羽毛+） |
| 05 | 难度曲线与敌人 AI | [05_difficulty_scaling.md](./design/05_difficulty_scaling.md) | Phase 1 定稿（远期待深化） | [05_difficulty_scaling_impl.md](./implementation/05_difficulty_scaling_impl.md) | Phase 5.4 定稿 | Phase 5.4 已同步（三幕四版81场遭遇+全精英/Boss官方特性1:1精准对齐） |
| 06 | 遗物、成长与存档 | [06_relics_and_progression.md](./design/06_relics_and_progression.md) | Phase 19.0 定稿 | [06_progression_and_save_impl.md](./implementation/06_progression_and_save_impl.md) | Phase 19.0 定稿 | Phase 19.0 已同步（全库 STS2 宝物 + 模式一聚类/原有各12宝物 + 模式二藏锋专属【青铜剑穗】） |
| 07 | 美术规范与三端 UI | [07_art_and_ui.md](./design/07_art_and_ui.md) | Phase 20.1 定稿 | [07_ui_and_assets_impl.md](./implementation/07_ui_and_assets_impl.md) | Phase 20.1 定稿 | Phase 20.1 已同步（Steam商业级鲜亮手绘战斗UI、六大标准资产自动绑定、全角色通用打击感与VFXPlayer、全量卡牌关键字自动飘黄与独立堆叠解释小卡片） |
| 08 | 局域网联机合作模式 | [08_lan_coop_multiplayer.md](./design/08_lan_coop_multiplayer.md) | Phase 8.0 定稿 | [08_lan_coop_multiplayer_impl.md](./implementation/08_lan_coop_multiplayer_impl.md) | Phase 16.1 定稿 | Phase 16.1 已同步（高对比双栏联机大厅 + 内置全触屏大按钮 IP:端口数字小键盘 + 剪贴板智能粘贴 + 局域网 UDP 房间自动发现一键直连 + 2~4人STS2全规则） |

---

## 协作推进节奏
1. **先产品后实现**：逐模块把 `docs/design/` 中的玩法规则讨论定稿；
2. **再对齐实现设计**：依据定稿的产品文档细化对应 `docs/implementation/` 的子模块划分、交互机制与实现原则；
3. **对齐后按阶段编码**：进入开发阶段后，严格按实现文档编写代码与云端测试，每次阶段完成后自动推送验证并部署 HTML5 供手机试玩；
4. **变更必双同步**：后续若修改任何实现原则或子模块划分，必须立即同步重构受影响代码；若编码调整模块设计，必须同步更新对应实现文档与本看板。
