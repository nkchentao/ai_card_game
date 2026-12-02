# 01 - 战斗引擎实现设计

- **文档状态**：`Phase 1 已定稿（待代码同步）`
- **对应产品文档**：[01_combat_core.md](../design/01_combat_core.md)

---

## 1. 职责边界
负责单场战斗的权威状态维护、回合流转、出牌合法性校验、手牌选择挂起（如燃烧契约选牌消耗）、动作结算管线（攻击伤害、自残失血、护甲、状态、能力触发、牌堆洗牌循环）与胜负判定；**严禁**在 `core/combat/` 中依赖任何 UI 控件、贴图或动画计时器。

---

## 2. 子模块划分（Phase 1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| `SeededRNG` | `game/core/shared/seeded_rng.gd` | 确定性伪随机数封装，支持洗牌与意图决策可复现 |
| `UnitState` | `game/core/combat/unit_state.gd` | 玩家/敌人的基础状态容器（ID、名称、HP/MaxHP、护甲、状态表、持续能力计数） |
| `CombatState` | `game/core/combat/combat_state.gd` | 整场战斗权威状态（回合数、阶段、当前/最大能量、玩家、敌人列表、抽/手/弃/消耗堆、挂起选牌上下文、胜负结果） |
| `DamageCalculator` | `game/core/combat/damage_calculator.gd` | 统一攻击伤害计算（`max(0, floor((base + strength) * vulnerable_mult))`）与卡牌动态预览计算 |
| `CombatController` | `game/core/combat/combat_controller.gd` | 战斗主控制器与有序动作管线：处理开始战斗、玩家回合开始、出牌指令、提交手牌选择、结束回合、敌人回合执行与事件输出 |

---

## 3. 交互机制
1. **输入指令接口（Presentation / Tests -> `CombatController`）**：
   - `start_combat(deck_ids: Array[String], enemy_ids: Array[String], seed_value: int) -> Array[Dictionary]`
   - `can_play_card(card_uid: int) -> bool`
   - `play_card(card_uid: int, target_enemy_index: int = 0) -> Array[Dictionary]`
   - `submit_hand_selection(selected_card_uid: int) -> Array[Dictionary]`（用于燃烧契约等 `pending_hand_choice` 挂起状态）
   - `end_player_turn() -> Array[Dictionary]`
   - `preview_card_description(card: CardInstance, target_enemy_index: int = 0) -> String`
2. **内部管线流转**：
   - 出牌时先扣减费用、将卡牌从手牌移至暂存解析区，按 `CardDefinition.effects` 依次执行原子效果；
   - `lose_hp`（自残）明确标记 `from_card = true` 且**绕过护甲与易伤**，若玩家持有 `rupture` 状态层数 `N > 0`，立即触发叠加 `N` 层 `strength` 并产生 `status_gained` 事件；
   - 若卡牌包含 `exhaust_hand_and_draw` 且当前剩余手牌非空，则进入 `PENDING_HAND_CHOICE` 子阶段并挂起等待 `submit_hand_selection`；若剩余手牌为空，直接跳过消耗执行抽牌；
   - 卡牌结算完后按类型分流：`power` 移出牌堆循环，`exhaust_self == true` 移入 `exhaust_pile`，其余移入 `discard_pile`。
3. **输出事件流（`CombatController` -> Presentation / Tests）**：
   - 每次指令返回并同步通过信号 `events_emitted(events: Array[Dictionary])` 广播结构化事件列表（如 `turn_started`、`card_played`、`damage_dealt`、`hp_lost`、`block_gained`、`status_changed`、`card_drawn`、`card_exhausted`、`hand_choice_required`、`enemy_intent_updated`、`combat_ended`）。

---

## 4. 实现原则
1. **纯逻辑零等待**：所有指令同步确定性执行，不使用 `await` 或 `SceneTreeTimer`。
2. **预览与结算同源**：卡面动态伤害预览与实际出牌扣血必须调用同一个 `DamageCalculator.calculate_attack_damage()`。
3. **状态变更可审计**：所有事件均为纯 `Dictionary` 记录，支持日志打印与云端自动化测试精确断言。

---

## 5. 可测试性与验收标准
- 云端 `game/tests/run_tests.gd` 必须覆盖：
  - 基础打击/防御/痛击（易伤 ×1.5 向下取整）；
  - **放血 + 撕裂 + 突破 + 痛击 + 剑柄打击** 完整联动数值断言（自残无视护甲触发撕裂叠力量、突破翻倍力量并自身消耗、剑柄打击吃满力量与易伤并抽 1 牌）；
  - 燃烧契约：有其他手牌时挂起选牌并消耗指定手牌抽 2 张；无其他手牌时直接抽 2 张；
  - 抽牌堆耗尽自动洗入弃牌堆；
  - 敌人回合意图与实际执行数值 100% 一致；
  - 同种子两局复现完全一致。

---

## 6. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化战斗引擎实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 精确文件路径、指令/事件接口、挂起选牌流程与自动化测试覆盖项 |
