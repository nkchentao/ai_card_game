# 项目设计文档总索引（双轨体系）

本项目采用 **“产品设计文档（What & Why）+ 实现设计文档（How）”双轨一一对应** 的管理模式，并严格执行 [AGENTS.md](../AGENTS.md) 中规定的 **文档与代码实时双向对齐铁律**。

---

## 模块状态看板

| 编号 | 模块名称 | 产品设计文档 (`docs/design/`) | 产品状态 | 实现设计文档 (`docs/implementation/`) | 实现设计状态 | 代码同步状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 00 | 总纲与全局架构 | [00_overview.md](./design/00_overview.md) | Phase 1 定稿 | [00_architecture_principles.md](./implementation/00_architecture_principles.md) | Phase 1 定稿 | Phase 1 已同步 |
| 01 | 核心战斗系统 | [01_combat_core.md](./design/01_combat_core.md) | Phase 1 定稿 | [01_combat_engine_impl.md](./implementation/01_combat_engine_impl.md) | Phase 16.0 定稿 | Phase 16.0 已同步（ECA规则引擎+标准模式二4角色16套新机制原语：延时快进/缓释时滞/时间倒带/共振10层音爆/侧翼邻牌/磁极溅射/扑克对顺/嫁祸诡牌/冰火融毁/拆甲涂油+快照 `clone()`） |
| 02 | 机制体系与千卡标签 | [02_mechanics_and_cards.md](./design/02_mechanics_and_cards.md) | Phase 2.0 定稿 | [02_card_and_mechanic_impl.md](./implementation/02_card_and_mechanic_impl.md) | Phase 17.1 定稿 | Phase 17.1 已同步（模式二 4 原创角色 × 50 张 = 200 张原创套牌 `72白/80蓝/48金` 在锁定标尺 v4.0 上全员超越 STS2：幻戏 `92.6` / 裂音 `92.3` / 墨枢 `92.0` / 溯光 `89.4`，均分 `91.6 > 87.5`，模式一 100% 零污染） |
| 03 | 卡牌探索与牌池收敛 | [03_card_discovery.md](./design/03_card_discovery.md) | Phase 1 定稿（远期待深化） | [03_card_discovery_impl.md](./implementation/03_card_discovery_impl.md) | Phase 17.1 定稿 | Phase 17.1 已同步（六大顶刊真人体感评估器 Human-Feel Playability Evaluator v4.0 通过 7/7 防作弊验真锁定 + 模式二 25.6 万场 `200×200` 净协同矩阵与非固化初始双白卡定稿） |
| 04 | 关卡与地图节点 | [04_level_and_map.md](./design/04_level_and_map.md) | Phase 1 定稿（远期待深化） | [04_level_and_map_impl.md](./implementation/04_level_and_map_impl.md) | Phase 5.6 定稿 | Phase 5.6 已同步（STS1:1纵向15层+Boss×7轨无交叉广域纯图标地图） |
| 05 | 难度曲线与敌人 AI | [05_difficulty_scaling.md](./design/05_difficulty_scaling.md) | Phase 1 定稿（远期待深化） | [05_difficulty_scaling_impl.md](./implementation/05_difficulty_scaling_impl.md) | Phase 5.4 定稿 | Phase 5.4 已同步（三幕四版81场遭遇+全精英/Boss官方特性1:1精准对齐） |
| 06 | 遗物、成长与存档 | [06_relics_and_progression.md](./design/06_relics_and_progression.md) | Phase 10.0 定稿 | [06_progression_and_save_impl.md](./implementation/06_progression_and_save_impl.md) | Phase 17.1 定稿 | Phase 17.1 已同步（全库 314 件宝物 = 298 STS2 + 12 模式一 + 4 模式二纯战术开局专属轻宝物 100% 生效审计 + 营火举重 + 商店打折升级闭环） |
| 07 | 美术规范与三端 UI | [07_art_and_ui.md](./design/07_art_and_ui.md) | Phase 1.5 定稿 | [07_ui_and_assets_impl.md](./implementation/07_ui_and_assets_impl.md) | Phase 16.0 定稿 | Phase 16.0 已同步（模式二 4 英雄 2×2 首页与全屏选角 + 18 个新机制状态高清纯矢量图标 + Android APK 云端自动签名打包与 GitHub Releases 永久直链发布） |
| 08 | 局域网联机合作模式 | [08_lan_coop_multiplayer.md](./design/08_lan_coop_multiplayer.md) | Phase 8.0 定稿 | [08_lan_coop_multiplayer_impl.md](./implementation/08_lan_coop_multiplayer_impl.md) | Phase 16.1 定稿 | Phase 16.1 已同步（高对比双栏联机大厅 + 内置全触屏大按钮 IP:端口数字小键盘 + 剪贴板智能粘贴 + 局域网 UDP 房间自动发现一键直连 + 2~4人STS2全规则） |

---

## 协作推进节奏
1. **先产品后实现**：逐模块把 `docs/design/` 中的玩法规则讨论定稿；
2. **再对齐实现设计**：依据定稿的产品文档细化对应 `docs/implementation/` 的子模块划分、交互机制与实现原则；
3. **对齐后按阶段编码**：进入开发阶段后，严格按实现文档编写代码与云端测试，每次阶段完成后自动推送验证并部署 HTML5 供手机试玩；
4. **变更必双同步**：后续若修改任何实现原则或子模块划分，必须立即同步重构受影响代码；若编码调整模块设计，必须同步更新对应实现文档与本看板。
