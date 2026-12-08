# 标准模式二 v2（250 张高密度原创精品卡）科学设计圣经与量化红线

> **核心理念**：彻底告别「乘法表式排列组合 + if-else 缝合怪 + 四字古风拼词」！
> 每一张牌都必须拥有**一眼记住的性格、极简锐利的文字、高张力的决策代价，或全库唯一的规则改写玩具**。

---

## 一、7 条量化好玩度死命令（合并时自动脚本门禁，不达标直接打回！）

1. **精准数量与配比（每批 50 张，共 5 批 = 250 张）**：
   - 每批精确 **27 白 (`common`, 54%) + 15 蓝 (`uncommon`, 30%) + 8 金 (`rare`, 16%) = 50 张**！
2. **牌名辨识度铁律（坚决消灭 AI 四字玄幻拼词！）**：
   - **2~3 字强动词/具象短名必须 >= 60%（每批 >= 30 张！）**
     - 好名字示范：`借命`、`透支`、`掀桌`、`压顶`、`抄底`、`空城`、`炸甲`、`甩手`、`洗牌`、`翻盘`、`赌局`、`磨刀`、`截胡`、`偷梁`、`熔渣`、`回旋`、`押注`、`锁喉`、`猛踹`、`倒数`、`断腕`、`加码`、`清账`、`双响`、`连环`、`折刀`、`淬火`、`暗算`、`破门`、`死磕`、`疯狗`、`换命`、`铁砧`、`倒戈`、`借刀`、`回马枪`、`破釜沉舟`、`孤注一掷`！
   - **四字名严格 <= 30%（每批 <= 15 张！）**，且严禁出现“星血骨毒刃影灰蚀”这类AI玄幻堆砌词！
   - 严禁与 `tools/mode2_specs/existing_names.txt` 重名，且 250 张之间 0 重名！
3. **极简反缝合铁律（把“啊哈时刻”还给玩家！）**：
   - **`<= 15 字` 一眼秒懂极简强牌每批 >= 10 张（>= 20%）**（如：“透支 2：立刻获得 3 点能量。” / “清空你的全部格挡，对所有敌人造成等量 2 倍伤害。” / “敌我双方同时获得 3 点力量。”）！
   - **含 `conditional` (if-else) 的牌每批严格 <= 3 张（<= 6%）**！不要把联动写死在单卡 `if-else` 里，而是拆成**纯生产者 + 纯消费者 + 规则改写器**，让玩家自己拼出化学反应！
   - **平均每卡动作数 <= 1.75 个**，严禁“打 6 伤 + 叠 4 甲 + 挂 1 虚弱 + 抽 1 牌”的四不像大杂烩！
4. **费率极化铁律（恢复 0 费连打 + 高费砸场的过山车节奏！）**：
   - **0 费牌每批 >= 8 张（>= 16%）**（允许极爽的 0 费节奏卡，只需避免无条件 0 费净抽不消耗的无限循环漏洞！）
   - **3+ 费 / X 费巨兽大牌每批 >= 6 张（>= 12%）**（可搭配 `cost_modifiers` 动态减费，爽感爆棚！）
   - **1 费牌每批 <= 26 张（<= 52%）**！
5. **硬代价换破格上限（拒绝温水数值平衡！）**：
   - 每批至少 **12~15 张（25%~30%）** 带有真正扭曲决策的硬代价/高风险博弈：
     - 透支下回合能量（`borrow_energy` 加 `debt`）
     - 敌我同时叠力量/易伤（`both_apply_status`）
     - 清空全部护甲引爆（`detonate_block`）
     - 往牌库塞矿渣/厄兆/灼伤/伤口（`add_card_to_pile`）
     - 苛刻打出门槛（`play_conditions`: `draw_pile_lte` / `hand_only_attacks` / `self_has_debt`）
     - 强行烧掉最左/最右端手牌或弃掉高费手牌
     - 永续自残/掉甲/高费慢热但成型后**不设“每回合限 2 次”这种阉割枷锁**（除非会造成无限循环死锁）！
6. **纯轴聚焦铁律（流派界限如刀削！）**：
   - 每批至少 **55% 为纯单轴专精牌（仅 1 个 `mechanic_tags`）**，平均标签数 <= 1.65！
7. **全库唯一机制感**：
   - 蓝卡与金卡优先使用本批次专属的高维规则改写原语（`borrow_energy`、`clear_debt`、`play_leftmost_hand`、`play_rightmost_hand`、`discount_adjacent_hand`、`copy_edge_hand`、`mill_draw_pile`、`force_shuffle`、`on_deck_shuffled`、`both_apply_status`、`steal_enemy_intent_block`、`steal_enemy_strength`、`detonate_block`、`randomize_hand_costs`、`discount_highest_cost_in_hand`、`discard_highest_and_damage`、`exhaust_and_gain_cost_energy`、`add_card_to_pile`、`modify_self_cost`、`cost_modifiers`、`play_conditions`、`reboot_deck`、`scrape_draw`、`make_hand_free_turn`、`schedule_copy_next_turn`、`transform_hand_one`、`copy_hand_card`、`put_hand_to_top_draw`、`move_discard_cards_to_hand`、`draw_until_non_attack`、`grant_hand_replay`、`grant_hand_retain`、`grant_hand_sly`、`double_energy` 等）！

---

## 二、模式二 v2 专属 3 张可交互衍生牌（由引擎直接加载，绝不污染模式一）
- `"m2_tok_spark"`（**火种**，0费攻击，消耗）：造成 4 点伤害，抽 1 张牌。
- `"m2_tok_slag"`（**矿渣**，1费技能，消耗，留在手牌回合末对你造成 3 点伤害）：获得 7 点格挡，抽 1 张牌。（被塞进牌库是负担，但花 1 费处理或烧掉就能变废为宝！）
- `"m2_tok_omen"`（**厄兆**，0费技能，虚无，消耗）：失去 2 点生命，给予所有敌人 1 层易伤和 1 层虚弱。（高风险赌博筹码！）

---

## 三、全新注入的高维引擎原语速查表（100% 实装已核验！）

### A. 新增动作原语（可直接用于 `effects` / `upgrade.effects` / `register_rule.actions`）
1. `{"type": "borrow_energy", "amount": 2, "debt": 1}` — 立刻获 `amount` 能量，下回合少获 `debt` 能量（施加 `debt` 状态）
2. `{"type": "clear_debt", "block_per_debt": 0, "draw_per_debt": 0, "damage_per_debt": 0}` — 清偿全部 `debt` 并按每清 1 点触发格挡/抽牌/伤害
3. `{"type": "play_leftmost_hand", "exhaust": false}` / `{"type": "play_rightmost_hand", "exhaust": false}` — 免费打出当前最左/最右端手牌
4. `{"type": "exhaust_leftmost_hand"}` / `{"type": "exhaust_rightmost_hand"}` — 消耗最左/最右端手牌（其费用记入 `last_exhausted_cost`）
5. `{"type": "copy_edge_hand", "side": "left"|"right", "count": 1, "free_this_turn": false}` — 复制最左/最右端手牌入手
6. `{"type": "discount_adjacent_hand", "amount": 1}` — 本张牌打出后，原本左右相邻的手牌本回合费用 -`amount`
7. `{"type": "mill_draw_pile", "count": 3}` — 将抽牌堆顶 `count` 张直接丢入弃牌堆（逼近并触发洗牌与弃牌事件）
8. `{"type": "force_shuffle"}` — 立刻将弃牌堆洗入抽牌堆，触发 `on_deck_shuffled`！
9. `{"type": "both_apply_status", "status": "strength"|"vulnerable"|"weak"|"thorns", "amount": 3, "enemy_target": "all_enemies"|"enemy"}` — 敌我同时施加状态！
10. `{"type": "steal_enemy_intent_block", "base": 0, "mult": 1.0}` — 读取目标意图总攻击伤害，获得 `base + 意图伤 × mult` 点格挡！
11. `{"type": "steal_enemy_strength", "amount": 2}` — 偷取目标 `amount` 点力量加给自己！
12. `{"type": "detonate_block", "target": "all_enemies"|"enemy", "mult": 1.5}` — 清空自身全部格挡，造成 `格挡 × mult` 点毁灭伤害！
13. `{"type": "randomize_hand_costs", "min_cost": 0, "max_cost": 3}` — 本回合随机重掷所有手牌费用！
14. `{"type": "discount_highest_cost_in_hand", "amount": 1, "set_zero": false}` — 手牌中最高费的牌本回合减费或变 0 费！
15. `{"type": "discard_highest_and_damage", "target": "enemy"|"all_enemies", "base": 0, "mult": 8}` — 弃掉手牌中最高费的牌，造成 `base + 费用 × mult` 点伤害！
16. `{"type": "exhaust_and_gain_cost_energy", "side": "highest"|"left"|"right"|"random", "bonus_energy": 0, "draw": 0}` — 消耗指定手牌，获其费用等额能量 + 可选额外能量/抽牌！
17. `{"type": "add_card_to_pile", "card_id": "m2_tok_spark"|"m2_tok_slag"|"m2_tok_omen"|"burn"|"wound"|"dazed", "pile": "hand"|"draw"|"draw_top"|"discard", "count": 1, "free_this_turn": false}`
18. **经典高维牌堆/变形/重打原语（全部已实装，大力启用！）**：
    - `modify_self_cost` (`{"type": "modify_self_cost", "delta": -1, "permanent": true}`)
    - `modify_self_bonus_damage` (`{"type": "modify_self_bonus_damage", "amount": 4}`)
    - `modify_self_bonus_block` (`{"type": "modify_self_bonus_block", "amount": 4}`)
    - `reboot_deck`（弃光手牌重洗重抽）、`scrape_draw`（抽 N 张，非 0 费丢弃）、`draw_until_non_attack`、`make_hand_free_turn`、`double_energy`、`schedule_copy_next_turn`、`copy_hand_card`、`transform_hand_one`、`put_hand_to_top_draw`、`put_self_to_top_draw`、`return_self_to_hand`、`move_discard_to_top_draw`、`move_discard_cards_to_hand`、`play_top_draw`、`play_random_hand_attack`、`play_random_draw_attack`、`play_hand_skill_times`、`grant_hand_replay`、`grant_hand_retain`、`grant_hand_sly`、`grant_hand_ethereal`、`upgrade_hand`、`upgrade_random_discard`、`exhaust_random_draw`、`return_zero_cost_from_discard`、`add_self_zero_copy_discard`、`echo_on_kill`、`gain_max_hp`（记得带 `exhaust_self: true`）。
    - **新通用状态**：`"debt"`（透支债务，下回合少能量）、`"next_card_double"`（接下来打出的 N 张任意牌执行两次！）。

### B. 新增动态数值源（`ValueResolver`）
`self_debt`, `debts_taken_combat`, `shuffles_this_combat`, `alt_chain_this_turn`, `cards_played_this_turn`, `draw_pile_size`, `discard_pile_size`, `hand_total_cost`, `leftmost_hand_cost`, `rightmost_hand_cost`, `last_played_cost`, `last_exhausted_cost`, `last_discarded_cost`, `energy_current`, `self_block`, `x_cost`, `exhaust_pile_count`, `hp_loss_count_combat`, `card_bonus_damage`, `card_bonus_block`, `target_status`, `self_status`, `discards_this_turn`, `attacks_played_this_turn`, `skills_played_this_turn`, `hand_size`, `missing_hp_div`, `zero_cost_played_this_turn`, `target_debuff_types`, `all_enemies_poison_sum`。

### C. 新增高张力条件（可用于 `play_conditions` 或少量 `conditional` / `register_rule.conditions`）
`self_has_debt`, `played_was_edge`, `draw_pile_lte` (`max`), `discard_pile_gte` (`min`), `last_played_type` (`card_type`), `is_first_card_this_turn`, `hand_only_attacks`, `alt_chain_gte` (`min`), `deck_size_lte` (`max`), `draw_pile_empty`, `enemy_intent_is_attack`, `target_has_status`, `self_has_status`, `self_block_gte`, `lost_hp_this_turn`, `exhausted_this_turn`, `exhaust_pile_gte`, `cards_played_gte`, `cards_played_lt`, `event_equals`, `event_cost_eq`, `event_cost_gte`。

### D. 启用顶层动态减费（`cost_modifiers`）与苛刻门槛（`play_conditions`）！
```json
"cost_modifiers": [{"source": "shuffles_this_combat", "per_unit": -1}]
```
合法 `cost_modifiers.source`：`attacks_played_this_turn`, `skills_played_this_turn`, `exhaust_pile_count`, `hp_loss_count_combat`, `ethereal_played_combat`, `any_death_combat`, `shuffles_this_combat`, `alt_chain_this_turn`, `discards_this_turn`, `energy_spent_this_turn`, `self_debt`, `hand_size`, `cards_played_this_turn`, `debts_taken_combat`。

### E. 合法触发器（含全新洗牌触发器！）
`on_deck_shuffled`, `on_turn_start`, `on_turn_end`, `on_card_played`, `on_card_drawn`, `on_card_discarded`, `on_card_exhausted`, `on_status_applied`, `on_block_gained`, `on_hp_lost`, `on_attacked`, `on_enemy_killed`。

### F. 合法状态 & `status_icon` 白名单（严禁使用之外的 key！）
- 通用状态：`strength`, `dexterity`, `vulnerable`, `weak`, `frail`, `poison`, `doom`, `debilitate`, `strangle`, `temp_strength_down`, `thorns`, `plating`, `blur`, `barricade`, `buffer`, `vigor`, `reflect`, `artifact`, `metallicize`, `ritual`, `double_damage`, `double_block_turn`, `next_turn_block`, `next_turn_draw`, `next_turn_energy`, `next_attack_free`, `next_skill_free`, `next_power_free`, `next_ethereal_free`, `debt`, `next_card_double`。
- `register_rule` 专用 `status_icon`（因有 `m2_rule:` 命名空间隔离，绝不串味）：`vicious`, `rupture`, `demon_form`, `juggernaut`, `feel_no_pain`, `dark_embrace`, `inferno`, `crimson_mantle`, `pyre`, `flame_barrier`, `rage`, `cruelty`, `hellraiser`, `aggression`, `juggling`, `accuracy`, `phantom_blades`, `accelerant`, `envenom`, `afterimage`, `noxious_fumes`, `infinite_blades`, `tools_of_the_trade`, `serpent_form`, `speedster`, `corrosive_wave`, `burst`, `loop`, `hailstorm`, `creative_ai`, `echo_form`, `machine_learning`, `storm`, `thunder`, `coolant`, `consuming_shadow`, `feral`, `iteration`, `spinner`, `subroutine`, `smokestack`, `arsenal`, `black_hole`, `child_of_stars`, `furnace`, `genesis`, `monarchs_gaze`, `monologue`, `orbit`, `parry`, `pillar_of_creation`, `spectrum_shift`, `sword_sage`, `tyranny`, `void_form`, `calcify`, `countdown`, `danse_macabre`, `demesne`, `devour_life`, `haunt`, `lethality`, `necro_mastery`, `oblivion`, `pagestorm`, `sentry_mode`, `shroud`, `sic_em`, `sleight_of_flesh`, `spirit_of_ash`, `debt`, `next_card_double`。
- `vfx_preset` 白名单：`earthquake_stomp`, `hellfire_eruption`, `demon_ascension`, `meteor_bludgeon`, `whirlwind_cyclone`, `corruption_abyss`, `golden_fortress`, `flame_barrier_ring`, `thunder_judgment`, `crimson_sacrifice`, `blood_rend`, `savage_flurry`, `ash_incineration`, `titan_surge`, `battle_focus`。

### G. 合法 `mechanic_tags` 白名单（每卡优先仅 1 个纯轴核心标签，少数桥梁牌 2 个！）
`debt`, `gambit`, `edge`, `tempo`, `shuffle`, `alchemy`, `detonate`, `evolve`, `strength`, `vulnerable`, `weak`, `block`, `exhaust`, `discard`, `poison`, `doom`, `self_damage`, `draw`, `energy`, `zero_cost`, `retain`, `sly`, `common`。
（所有新标签 `debt`, `gambit`, `edge`, `tempo`, `shuffle`, `alchemy`, `detonate`, `evolve` 将统一声明在 `cards_mode2.json` 顶层 `"tags"` 中！）

### H. 单卡 JSON 格式
每张牌必须包含：`id`, `name`, `type`, `rarity`, `card_pool` (`"mode2"`), `cost`, `target`, `exhaust_self`, `retain`, `innate`, `ethereal`, `sly`, `art_path` (`""`), `vfx_preset`, `mechanic_tags`, `keywords`, `description_template`, `effects`, `upgrade`（含 `description_template` 与 `effects`，也可改 `cost` / `exhaust_self` / `retain` / `innate`），按需加 `cost_modifiers` / `play_conditions` / `is_x_cost` / `passive_rules`。
**注意**：`conditional` 必须用 `"then_actions"` 和 `"else_actions"`；`damage` 模板里可以用 `{damage}` 或精确数字，推荐与 `effects` 数值 100% 一致；`block` 同理。
