# 06 - 遗物（宝物）钩子引擎与奖励梯度实现设计

- **文档状态**：`Phase 17.1 定稿`
- **对应产品文档**：[06_relics_and_progression.md](../design/06_relics_and_progression.md)

---

## 1. 职责边界
负责加载并校验全部初始宝物与《杀戮尖塔 2》全量 298 件官方宝物数据，通过统一纯数据驱动的生命周期钩子引擎驱动战斗内与局外全部宝物效果，并支撑精英/Boss/泉水/商店的宝物掉落、三选一宝箱、顶栏多宝物防溢出展示及四档蓝金升级概率梯度。

---

## 2. 子模块划分与文件路径
- **`game/data/sts2_relics.json`**：权威《杀戮尖塔 2》全量 **298 件**官方宝物纯数据表（含 `id`、`sts2_id`、`name`、`rarity`、`pool`、`merchant_price`、`icon_kind`、`color`、`description`、`effects`），100% 剥离富文本标签并逐件配置真实可执行 `effects`。
- **`game/core/discovery/relic_database.gd` (`RelicDatabase`)**：
  - 同时管理英雄初始宝物表与 298 件 STS2 宝物池，提供 `roll_elite_relic`、`roll_boss_combat_relic`、`roll_boss_relic_choices`、`roll_treasure_relic`、`roll_shop_relics` 及 `validate_sts2_pool()` 全量校验。
  - 内置 `_infer_deck_affinities()` 根据当前卡组自动过滤无关专属职业宝物，全拥有时兜底返回头环 `circlet`。
- **`game/core/combat/relic_effect_engine.gd` (`RelicEffectEngine`)**：
  - 纯数据驱动统一宝物执行引擎，实现 70+ 个效果原语，覆盖：
    - 局外拾起与经济钩子（`apply_pickup_effects`、`get_shop_discount_mult`、`get_card_remove_discount`、`should_auto_upgrade_card`）；
    - 战斗开局（`on_combat_start_pre_draw` / `on_combat_start_post_draw`）、回合起止（`on_turn_start_energy_and_draw_bonus` / `on_turn_end`）；
    - 高频反应钩子（`on_card_played`、`on_card_exhausted`、`on_card_discarded`、`on_deck_shuffled`、`on_enemy_killed`、`on_enemy_block_broken`、`on_player_hp_lost`、`on_orb_channeled`、`on_star_spent`、`on_osty_attack`、`on_post_combat_victory`）；
    - 伤害/格挡/状态实时修正（`DamageCalculator`、`ActionExecutor`、`CombatController` 无缝接入）。
- **`game/presentation/components/relic_badge_widget.gd` (`RelicBadgeWidget`)**：扩展至 **28 种**暗金手绘矢量图腾（严格禁用 `antialiased=true`），支持触发脉冲动效与点击浮窗说明。
- **全链路表现层接入**：
  - `combat_view.gd`：战利品精英/Boss 必掉宝物条目、顶栏横向 `ScrollContainer` 多宝物条、蛋类/熔岩灯升级与金币加成；
  - `run_map_view.gd`：Boss 过幕三选一宝物卡片（带 46×46 矢量徽章）、泉水/宝箱三选项（同精英选牌 / 远古宝匣 / 生命泉水）、顶栏横向滚动宝物条；
  - `shop_view.gd`：底部 3 件在售 STS2 宝物货架 + 会员卡/笑脸面具打折；
  - `rest_site_view.gd` & `main.gd`：全链路 `_grant_relic_to_run()` 统一拾起结算、餐券/永恒羽毛/皇家枕头/壶铃/招财异鱼/五轮书/宾邦/火龙果等局外宝物钩子全生效。
- **四档卡牌奖励梯度**：`card_synergy_service.gd`（`calc_rarity_card_weight`）与 `card_reward_service.gd`（`calc_upgrade_probability` / `_roll_tiered_synergy_cards`）严格区分 `normal` / `elite` / `treasure` / `boss`。

---

## 3. 实现原则
1. **统一引擎，零硬编码 `if has_relic(id)`**：所有宝物能力均通过 `effects` 字典键值对在 `RelicEffectEngine` 与 `CombatState` 中统一声明与结算。
2. **全量实装，零空壳摆设**：298 件宝物全部携带非空可执行 `effects`（除官方彩蛋 `circlet` / `wongo_customer_appreciation_badge` 显式标记 `flavor_only: true` 且不进掉落池），对未实装子系统（药水/附魔）提供等价强力效果并如实描述。
3. **WebGL2 安全渲染与多宝物防溢出**：全部 28 种矢量图腾严格禁用 `antialiased=true`；战斗与地图顶栏宝物条采用横向 `ScrollContainer` 承载任意数量宝物。

---

## 4. 可测试性与验收标准
- `game/tests/run_tests.gd` 第 39 项 `_test_sts2_full_relics_and_tiered_rewards()` 覆盖：298 件宝物全库合法性校验、五大掉落渠道抽取校验、16+ 件代表性宝物实机拾起与战斗行为校验、普通/精英/泉水/Boss 四档蓝金与升级+概率统计学对比断言，以及战斗/商店/地图 UI 冒烟校验。

---

## 5. 变更记录
| 日期 | 变更摘要 |
| :--- | :--- |
| 2026-12-02 | 初始化遗物钩子、成长与存档系统实现设计骨架 |
| 2026-12-09 | Phase 10.0 定稿：实现 `sts2_relics.json` (298件)、`RelicEffectEngine`、`RelicDatabase` 五大掉落口、全视图宝物奖励接入与四档卡牌奖励梯度，补齐第 39 项自动化测试 |
| 2026-12-09 | Phase 11.1 标准模式一 12 件初始宝物「去强绑定轻量辅助化」：重构 `game/data/starter_relics.json`，移除开局直接全屏挂 3 毒 / 6 灾厄 / 塞 2 小刀 / 铸造 5 君王剑 / 每回合自动召唤 / 0 费抽牌永动机等强流派锁死效果，统一弱化为战后小回血、首回合多抽 1、起手微甲/活力/首回合 +1 费等轻量微调宝物，强力流派宝物留待爬塔途中凭战利品与商店拼凑，并同步更新第 37 项自动化测试 |
| 2026-12-10 | Phase 15.3 全量 311 件宝物（298 件 STS2 宝物 + 13 件初始宝物）100% 生效审计与局外全链路钩子修复：① `RestSiteView` 与 `Main` 实装【壶铃 / 杠铃（`girya`）】与【微型帐篷（`miniature_tent`）】营火第 3 动作按钮【举重】（两步确认、实时显示 `X/3` 进度与顶栏 `永久力量 +X` 胶囊、3 次封顶置灰、支持重开上房无损回滚，微型帐篷兼享休息/锻造多重力量收益）；② `RelicEffectEngine.apply_pickup_effects` 修复 `pickup_bonus_relics`（召唤铃铛等 11 件宝物）对获赠子宝物递归执行拾起效果并防套娃；③ 新增 `RelicEffectEngine.apply_card_added_relics` 统一纳管战后选牌、商店购牌与宝物赠牌/塞牌的加牌联动（黑石护符 `+1` 最大生命、宾邦复制、招财异鱼加金币联动火龙果、五轮书每 5 张回血）；④ `ShopView` 修正宝物售价读取 `merchant_price`，并在店中当场购入折扣/自动升级宝物（会员卡/送货员/三颗蛋/亮片）后即时重算刷新未售商品；⑤ `CombatView` 放宽 `extra_reward_card_choice` 上限至 `+4`（浮木/转经轮 `5+2=7` 选 `1` 完整生效），并在 `run_tests.gd` 新增第 44 项全库 311 件宝物自动化审计与实机测试 |
| 2026-12-10 | Phase 16.0 标准模式二 4 位原创英雄专属初始宝物升级（`game/data/starter_relics_mode2.json`，全库宝物总数升至 `314` 件 = `298 STS2 + 12 模式一 + 4 模式二`）：为 **时砂裁决者·溯光** 配备【微光沙漏】、**共振铁卫·裂音** 配备【裂音震核】、**诡契千面·幻戏** 配备【千面袖扣】、**禁忌炼金师·墨枢** 配备【双极坩埚】，全部为温和不锁定流派的过渡型轻宝物并通过全库 314 件宝物合法性审计 |
| 2026-12-11 | Phase 17.1 模式二 4 件专属初始宝物心流难度校准（`game/data/starter_relics_mode2.json`）：移除无条件战后自动回血以避免新手无脑乱打续航平推，统一校准为纯开局战术轻宝物——【微光沙漏】（`m2_chrono_hourglass`：首回合 `+1` 能量 + 多抽 `1` 牌 + 开局 `4` 格挡）、【裂音震核】（`m2_sonic_core`：开局 `5` 格挡 + `2` 点活力）、【千面袖扣】（`m2_trick_cufflink`：首回合 `+1` 能量 + 开局 `3` 格挡）、【双极坩埚】（`m2_alchemy_crucible`：开局 `5` 格挡 + 全敌 `1` 层火印） |
| 2026-12-13 | Phase 18.2 原有角色 12 件专属初始宝物注册与加载：在 `game/data/classic_roles.json` 中内置 12 件原有角色初始宝物，`RelicDatabase` 新增 `CLASSIC_ROLES_PATH` 支持直接从 `classic_roles.json` 的 `relics` 字段构建独立 `_relic_db_classic`（既完整加载 12 位原有角色初始宝物又不改动既有 `starter_relics.json` 的 12 件聚类角色宝物表），并在 `_infer_deck_affinities` 中保持单职业卡组对专属职业遗物的精准亲和匹配 |
| 2026-12-14 | Phase 19.0 更新 `game/data/starter_relics_mode2.json` 为标准模式二唯一新角色【剑匣剑尊 · 藏锋】的专属初始轻宝物【青铜剑穗（`m2_bronze_tassel`）】（`role_id: "m2_role_swordbox"`，开局 `+4` 格挡、`+2` 活力、首回合额外抽 `1` 张牌） |
