# 04 - 关卡、地图与节点流转实现设计

- **文档状态**：`Phase 1 单关流程已定稿`
- **对应产品文档**：[04_level_and_map.md](../design/04_level_and_map.md)

---

## 1. 职责边界
负责 Phase 1 顶层场景流转（战前选牌界面 <-> 单关战斗界面 <-> 战斗结算重开），保持流程状态集中管理，为后续扩展多节点爬塔地图状态机预留清晰切换点。

---

## 2. 子模块划分（Phase 1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `Main`（流程主控） | `game/presentation/main.gd` & `game/presentation/main.tscn` | 初始化 `CardDatabase` 与 `EnemyDatabase`，统一管理 `DRAFT` 与 `COMBAT` 两阶段界面切换，保存当前选定卡组以支持“再战一次”或“重新选牌” |

---

## 3. 交互机制
- `DeckDraftView` 发出 `start_battle_requested(deck_ids: Array[String])` -> `Main` 隐藏选牌页并启动 `CombatView.start_encounter(deck_ids, ["ironmaw_sentinel"], seed)`。
- `CombatView` 发出 `retry_battle_requested()` 或 `return_to_draft_requested()` -> `Main` 统一调度重开战斗或切回选牌界面。

---

## 4. 实现原则
1. **集中路由**：子界面严禁自行切换顶层场景树，全部通过信号通知 `Main` 路由。
2. **数据只向下传递**：`CardDatabase` 与 `EnemyDatabase` 由 `Main` 统一初始化并注入给子界面与核心控制器。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化关卡、地图与节点流转实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 `Main` 顶层双阶段路由实现与信号契约 |
