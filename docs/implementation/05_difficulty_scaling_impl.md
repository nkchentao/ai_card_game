# 05 - 难度曲线与敌人 AI 实现设计

- **文档状态**：`Phase 1 首个敌人与意图系统已定稿`
- **对应产品文档**：[05_difficulty_scaling.md](../design/05_difficulty_scaling.md)

---

## 1. 职责边界
负责敌人静态配置加载、确定性明牌意图生成（Intent）以及与战斗引擎共享同一套伤害结算逻辑，确保意图预报与执行结果 100% 一致。

---

## 2. 子模块划分（Phase 1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| 敌人配置表 | `game/data/enemies_starter.json` | 铁颚守卫（`ironmaw_sentinel`）生命值与行动招式表配置 |
| `EnemyDefinition` | `game/core/difficulty/enemy_definition.gd` | 敌人静态定义与行动招式数据模型 |
| `EnemyDatabase` | `game/core/difficulty/enemy_database.gd` | 加载敌人配置表并提供 ID 查询与数据完整性校验 |
| `EnemyAIBrain` | `game/core/difficulty/enemy_ai_brain.gd` | 根据敌人当前行动回合数与确定性随机流选择下回合锁定的意图字典（`intent`） |

---

## 3. 交互机制
- 战斗初始化与每个敌人回合结束时，`CombatController` 调用 `EnemyAIBrain.roll_next_intent(enemy_def, turn_index, rng)` 并将意图存入 `UnitState.current_intent`。
- 表现层读取 `current_intent` 并调用 `DamageCalculator` 实时显示敌人预期伤害（计入敌人力量与玩家易伤）。
- 敌人回合执行时直接按 `current_intent.actions` 逐条执行，确保所见即所得。

---

## 4. 实现原则
1. **配置驱动招式**：敌人行为序列存储在 JSON 中，便于后续快速扩展多种怪物与 Boss。
2. **意图预报与执行完全同源**：严禁 UI 自行拼凑敌人伤害数字，统一从 `DamageCalculator` 读取。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化难度曲线与敌人 AI 实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 `EnemyDatabase`、`EnemyAIBrain` 文件路径与意图同源结算规范 |
