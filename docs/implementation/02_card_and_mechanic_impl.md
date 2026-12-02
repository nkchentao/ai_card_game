# 02 - 千卡数据驱动与机制系统实现设计

- **文档状态**：`Phase 1 已定稿（待代码同步）`
- **对应产品文档**：[02_mechanics_and_cards.md](../design/02_mechanics_and_cards.md)

---

## 1. 职责边界
负责卡牌静态定义、运行时卡牌实例、机制标签元数据注册表、JSON 纯数据仓库加载与完整性校验器，为千张卡牌扩展奠定无职业硬编码的数据结构地基。

---

## 2. 子模块划分（Phase 1 精确落盘结构）

| 子模块 / 类名 | 文件路径 | 核心职责 |
| :--- | :--- | :--- |
| 卡牌配置表 | `game/data/cards_starter.json` | Phase 1 首批 8 张牌的纯数据配置（费用、类型、目标、原子效果数组、消耗标记、机制标签） |
| 机制标签配置表 | `game/data/mechanic_tags.json` | 所有机制标签中文名、配色代码、定位描述与兼容关系基础表 |
| `CardDefinition` | `game/core/cards/card_definition.gd` | 卡牌只读静态模型与 JSON 解析（含 `art_path` 卡面插画路径与 `keywords` 机制关键词提示列表） |
| `CardInstance` | `game/core/cards/card_instance.gd` | 战斗内卡牌运行实例（含唯一 `uid`、指向 `CardDefinition`、动态费用接口） |
| `CardDatabase` | `game/core/cards/card_database.gd` | 加载与索引全量卡牌及机制标签，提供按 ID / 按标签检索及内置数据校验方法 `validate_all()` |

---

## 3. 原子效果数据协议（Phase 1 支持）
所有卡牌的 `effects` 字段由以下可组合的原子效果字典构成：
- `{"type": "damage", "amount": 6}` —— 对目标造成受力量与易伤修饰的攻击伤害
- `{"type": "block", "amount": 5}` —— 为自身获得护甲
- `{"type": "apply_status", "target": "enemy"|"self", "status": "vulnerable"|"strength"|"rupture", "amount": 2}` —— 施加状态或持续能力层数
- `{"type": "lose_hp", "amount": 3}` —— 卡牌自残失血（无视护甲，触发撕裂等 `on_card_hp_loss` 效果）
- `{"type": "gain_energy", "amount": 2}` —— 本回合获得额外能量
- `{"type": "draw", "amount": 1}` —— 抽取指定数量卡牌
- `{"type": "exhaust_hand_and_draw", "exhaust_count": 1, "draw_count": 2}` —— 选择手牌消耗并抽牌
- `{"type": "multiply_status", "target": "self", "status": "strength", "factor": 2}` —— 将指定状态层数翻倍（如突破）

---

## 4. 实现原则
1. **零职业字段硬编码**：`CardDefinition` 中仅通过 `mechanic_tags: Array[String]` 表达体系归属，不存在 `class_id`。
2. **100% 数据驱动首批 8 卡**：全部 8 张卡牌行为完全由 `cards_starter.json` 组合原子效果驱动，不写特化卡牌子类。
3. **CI 强校验**：自动化测试启动时强制运行 `CardDatabase.validate_all()`，确保 ID 唯一、标签全部已在 `mechanic_tags.json` 注册、所有效果 `type` 合法。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化千卡数据驱动与机制系统实现设计骨架 |
| 2026-12-02 | 细化 Phase 1 数据表结构、原子效果字典协议与脚本路径 |
