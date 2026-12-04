# 05 - 难度曲线、多怪同屏与《杀戮尖塔 2》五关连战敌人 AI 实现设计

- **文档状态**：`Phase 5.4 已定稿（三幕四版 81 场官方遭遇 · 99 只怪物 + 全精英/Boss 核心机制 1:1 精确对齐 STS2）`
- **对应产品文档**：[05_difficulty_scaling.md](../design/05_difficulty_scaling.md)

---

## 1. 五关官方顺序连战配置（`game/data/enemies_starter.json`）
| 关次 | 遭遇名称 | 出场敌人（同屏） | 血量 | 官方特性与精确攻击循环 |
| :--- | :--- | :--- | :--- | :--- |
| 第 1 关 | 海洋混混（Act 1 普通） | `seapunk` | 45 | 海洋踢(11) → 回旋踢(2×4) → 吐泡泡(7甲+1力) 严格循环 |
| 第 2 关 | 旧日雕像（Act 1 精英） | `bygone_effigy` | 127 | **缓慢(Slow)**（本回合每打1张牌受伤+10%）；沉睡 → 苏醒(+10力) → 斩击(13) 循环 |
| 第 3 关 | 残杀千足虫（Act 2 精英） | `decimillipede_front/middle/back` | 42 / 44 / 42 | **接续(Reattach 25)**：单节归 0 若仍有存活节则休眠 2 回合以 25 HP 复活，三节全倒即胜；扭动(5×2)/紧缠(8+1虚弱)/胀大(6+2力) 错位循环 |
| 第 4 关 | 骑士团伙·三骑士（Act 3 精英） | `flail_knight` / `magi_knight` / `spectral_knight` | 101 / 82 / 93 | 连枷骑士(撞击15→连枷9×2→战争吟唱+3力)；魔法骑士(强力护盾6+5甲→**抑制降级光环**→撞击10→蓄力5甲→魔法炸弹35)；幽灵骑士(**恶咒虚无光环**→灵魂斩击15→灵魂火焰3×3)；击杀对应骑士立刻解除光环 |
| 第 5 关 | 实验体 #C14·三头蜥蜴（Act 3 Boss） | `test_subject` | 100 → 200 → 300 | **适者生存**三形态进化：形态1激怒2（噬咬20→颅骨重击14+1易伤）；形态2疼痛戳刺洗伤口+无限递增多次爪击(10×3, 10×4…)；形态3天罚隔回合无实体（撕碎10×3→大力猛扑45→燃烧之吼+2力+2灼伤） |

---

## 2. 子模块划分
- `EnemyDefinition`（`game/core/difficulty/enemy_definition.gd`）：解析 `innate_statuses`、`strict_cycle`、`moves`、`respawn_phases`；
- `EnemyDatabase`（`game/core/difficulty/enemy_database.gd`）：加载全部敌人与 5 关 `encounters` 连战配置并做全量引用校验；
- `EnemyAIBrain`（`game/core/difficulty/enemy_ai_brain.gd`）：确定性意图与多形态/假死休眠/重生状态机；
- `CombatController` & `UnitState` & `DamageCalculator`：多敌人轮流行动、缓慢增伤、接续休眠复活、抑制降级与恶咒虚无光环、三形态 Boss 进化重生、无实体减伤与伤口/灼伤状态牌。
- `CombatView` & `Main`：1~3 怪自适应同屏舞台、独立瞄准准星与 5 关连战流转。

---

## 3. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | Phase 1 初始化铁颚守卫与基础意图循环 |
| 2026-12-02 | Phase 2.5 完整落地《杀戮尖塔 2》5 关官方怪物连战、多怪同屏交互、伤口/灼伤状态牌与全部官方特性机制 |
| 2026-12-02 | Phase 2.6 新增 1~5 级难度配置（`enemies_starter.json.difficulty_levels`：Lv.1 65%/65%、Lv.2 82%/82%、Lv.3 标准原版 100%/100%、Lv.4 125%/120%、Lv.5 155%/140%），在 `UnitState`/`DamageCalculator`/`CombatController` 全链路同源缩放怪物血量、重生/接续血量与意图/结算攻击力 |
| 2026-12-03 | Phase 4.0 全量实装《杀戮尖塔 2》三幕四版地图全部官方怪物与遭遇战：`game/data/enemies_sts2_full.json` 覆盖 `Act 1 - Overgrowth`（密林废墟 23 场）、`Act 1 - Underdocks`（暗港水湾 20 场）、`Act 2 - Hive`（虫巢蜂窝 20 场）、`Act 3 - Glory`（荣耀之殿 18 场）共计 **81 场分幕遭遇、99 只完整怪物（保留 starter 9 只精调版覆盖优先级）**；生成 `game/assets/art/monsters/*.svg` 共 98 张轻量独立矢量立绘（总仅 400 KB）；`EnemyDatabase` 支持分幕/阶层/弱池查询与全量校验，`CombatController` 新增敌人 `heal_self` 治疗、敌方 `metallicize`/`ritual`/`thorns` 反伤与 `run_bonuses` 成长加成透传 |
| 2026-12-04 | Phase 5.4 逐只审阅并 1:1 校准三幕全部精英与 Boss 官方特性（`enemies_sts2_full.json` + 引擎全联动 + 第 33 项专项自动化测试）：机甲骑士与永世沙漏 3 层 `artifact` 真实拦截负面状态；永世沙漏新增 `withering_presence: 4`（每打 4 张非状态牌塞 1 灼伤）；仪式兽首招跺地获 `plow: 150`、血量降至 ≤150 立刻破防眩晕并转二阶段施放野兽咆哮施加 `ringing`（限打 1 张牌）；墨影幻灵 `slippery: 8`；瀑布巨兽 `steam_eruption` 亡语自爆；乐加维林族母 `asleep: 3` + `plating: 12` + 降力敏；知识恶魔三大诅咒（`sloth`/`mind_rot`/`disintegration`）；无厌沙虫 `sandpit` 流沙倒计时；女王 `all_enemies` 全体加力与 99 层负面；同族神官全体强化；花园幽灵鳗精英修正为 4 只同屏 |
