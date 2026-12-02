# 03 - 卡牌探索与牌池收敛引擎实现设计

- **文档状态**：`Phase 2.6.1 已定稿（新增战后 5 张奖励卡牌随机服务 CardRewardService）`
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
