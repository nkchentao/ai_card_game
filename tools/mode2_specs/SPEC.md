# 标准模式二（500 张原创卡牌）统一 JSON 规范与平衡铁律

## 1. 单卡必填 JSON 结构（所有 500 张严格一致）
```json
{
  "id": "m2_a01_shatter_blow",
  "name": "碎骨裂击",
  "type": "attack",
  "rarity": "common",
  "card_pool": "mode2",
  "cost": 1,
  "target": "enemy",
  "exhaust_self": false,
  "retain": false,
  "innate": false,
  "ethereal": false,
  "sly": false,
  "vfx_preset": "savage_flurry",
  "mechanic_tags": ["vulnerable", "strength"],
  "keywords": ["vulnerable"],
  "description_template": "造成 7 点伤害。给予 1 层易伤。",
  "effects": [
    {"type": "damage", "target": "enemy", "amount": 7},
    {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 1}
  ],
  "upgrade": {
    "description_template": "造成 10 点伤害。给予 2 层易伤。",
    "effects": [
      {"type": "damage", "target": "enemy", "amount": 10},
      {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 2}
    ]
  }
}
```
- **禁止字段错误**：`type` 仅允许 `"attack" | "skill" | "power"`；`rarity` 仅允许 `"common" | "uncommon" | "rare"`；`target` 仅允许 `"enemy" | "all_enemies" | "random_enemy" | "self"`；`card_pool` 一律固定为 `"mode2"`；`art_path` 一律留空字符串 `""`（由引擎专属高饱和程序化矢量艺术按 ID 哈希绘制）。
- 若是 X 费牌：设 `"cost": 0, "is_x_cost": true`；若是星费牌：加 `"star_cost": 1` 或 `"is_x_star_cost": true`；若是奥斯提攻击牌：加 `"is_osty_attack": true`。
- **图文 100% 一致**：`description_template` 与 `upgrade.description_template` 必须精准描述对应 `effects` 中的数值与效果！

## 2. 合法 ECA 动作白名单（严禁自创未注册动作！）
- 基础伤害/格挡：
  - `{"type": "damage", "target": "enemy"|"all_enemies"|"random_enemy", "amount": N或动态对象, "hits": 1}`（可选 `"strength_mult": 2` / `"ignore_block": true`）
  - `{"type": "block", "amount": N或动态对象}`
  - `{"type": "apply_status", "target": "self"|"enemy"|"all_enemies"|"random_enemy", "status": "合法状态", "amount": N}`
  - `{"type": "multiply_status", "target": "self"|"enemy", "status": "strength"|"poison"|"doom"|"vulnerable"|"weak", "factor": 2}`
  - `{"type": "lose_hp", "amount": N}` / `{"type": "heal_hp", "amount": N}` / `{"type": "gain_energy", "amount": N}` / `{"type": "draw", "amount": N}`
  - `{"type": "strip_block", "target": "enemy"}` / `{"type": "trigger_poison", "target": "enemy"|"all_enemies"}` / `{"type": "enemy_lose_hp", "target": "enemy"|"all_enemies", "amount": N}` / `{"type": "spread_debuffs", "target": "enemy"}`
- 牌堆/手牌操作：
  - `{"type": "exhaust_hand", "mode": "choose"|"random"|"all"|"non_attack", "count": 1}`
  - `{"type": "discard_hand", "mode": "choose"|"random"|"all", "count": 1}`
  - `{"type": "upgrade_hand", "mode": "choose"|"random"|"all", "count": 1}`
  - `{"type": "add_named_card_to_hand", "card_id": "shiv"|"soul"|"sweeping_gaze"|"minion_strike", "count": 1, "free_this_turn": false}`
  - `{"type": "generate_random_card", "card_type": "any"|"attack"|"skill"|"power", "pile": "hand", "free_this_turn": true, "count": 1}`
  - `{"type": "move_discard_random_to_hand", "count": 1}` / `{"type": "return_zero_cost_from_discard", "count": 1}` / `{"type": "play_top_draw", "exhaust": false}` / `{"type": "retain_hand_turn"}` / `{"type": "return_self_to_hand"}` / `{"type": "put_self_to_top_draw"}` / `{"type": "draw_and_retain", "amount": 1}`
  - `{"type": "modify_self_bonus_damage", "delta": 3}` / `{"type": "modify_self_bonus_block", "delta": 3}`
- 充能球 / 星星 / 铸造 / 奥斯提：
  - `{"type": "channel_orb", "orb_type": "lightning"|"frost"|"dark"|"plasma"|"glass", "count": 1}`
  - `{"type": "evoke_orb", "times": 1, "remove": true}` / `{"type": "evoke_all_orbs"}` / `{"type": "add_orb_slots", "amount": 1}` / `{"type": "trigger_orb_passives", "filter": "front"|"all"|"lightning"|"frost"}`
  - `{"type": "gain_stars", "amount": 2}` / `{"type": "forge", "amount": 5}` / `{"type": "summon_sovereign_blade"}` / `{"type": "schedule_next_turn_stars", "amount": 2}`
  - `{"type": "summon_osty", "amount": 5}` / `{"type": "osty_damage", "target": "enemy"|"all_enemies"|"random_enemy", "amount": N, "hits": 1}` / `{"type": "heal_osty", "amount": 5}` / `{"type": "kill_osty"}` / `{"type": "trigger_doom_execute", "target": "enemy"|"all_enemies"}` / `{"type": "schedule_next_turn_summon", "amount": 4}`
- 条件分支与能力规则（强协同灵魂！）：
  - `{"type": "conditional", "conditions": [...], "then": [...], "else": [...]}`
  - `{"type": "register_rule", "rule_id": "m2_xxx_rule", "status_icon": "必须来自下方已注册图标白名单!", "display_name": "牌名", "status_value": N, "duration": "combat"|"turn", "trigger": "合法触发器", "conditions": [...], "actions": [...]}`

## 3. 合法动态数值源（ValueResolver）
格式：`{"source": "名称", "base": 0, "mult": 1}`（按需带 `"status"` 或 `"divisor"`）：
- `self_block`, `x_cost`, `x_star_cost`, `exhaust_pile_count`, `target_status`, `target_status_div`, `self_status`, `hp_loss_count_combat`, `card_bonus_damage`, `card_bonus_block`, `last_exhausted_count`, `last_discarded_count`, `discards_this_turn`, `attacks_played_this_turn`, `skills_played_this_turn`, `cards_drawn_this_turn`, `hand_size`, `hand_skill_count`, `all_enemies_poison_sum`, `alive_enemy_count`, `orb_count`, `unique_orb_types`, `lightning_channeled_combat`, `energy_spent_this_turn`, `stars`, `stars_gained_this_turn`, `stars_spent_this_turn`, `cards_generated_combat`, `enemy_hits_this_turn`, `osty_hp`, `osty_max_hp`, `osty_attacks_this_turn`, `ethereal_played_combat`, `target_debuff_types`, `target_all_debuffs_sum`, `self_buff_types`, `missing_hp_div`, `zero_cost_played_this_turn`。

## 4. 合法条件（ConditionEvaluator）
- `target_has_status` (`status`, `min`), `self_has_status` (`status`, `min`), `target_debuff_types_gte` (`min`), `self_block_gte` (`min`), `hand_size_lte` (`max`), `hand_size_gte` (`min`), `lost_hp_this_turn`, `exhausted_this_turn`, `exhaust_pile_gte` (`min`), `enemy_intent_is_attack`, `turn_card_type_count_eq` (`card_type`, `value`), `cards_played_gte` (`min`), `cards_played_lt` (`max`), `has_orb_type` (`orb_type`), `osty_alive`, `doom_applied_this_turn`, `event_equals` (`key`, `value`), `event_cost_eq` (`value`), `event_cost_gte` (`min`), `event_is_ethereal`。

## 5. 合法触发器（RuleEngine）
- `on_turn_start`, `on_turn_end`, `on_card_played` (payload: `card_type`, `card_id`, `turn_type_count`), `on_card_drawn` (payload: `card_type`, `during_turn`, `is_ethereal`), `on_card_discarded`, `on_card_exhausted`, `on_status_applied` (payload: `target_side`: `"enemy"|"player"`, `status`, `amount`), `on_block_gained`, `on_hp_lost`, `on_attacked`, `on_enemy_killed`。

## 6. 合法状态 & `status_icon` 白名单（严禁使用白名单之外的 key！）
- 通用/攻防/负面：`strength`, `dexterity`, `focus`, `vulnerable`, `weak`, `frail`, `poison`, `doom`, `debilitate`, `strangle`, `temp_strength_down`, `thorns`, `plating`, `blur`, `barricade`, `buffer`, `vigor`, `reflect`, `artifact`, `metallicize`, `ritual`, `double_damage`, `double_block_turn`, `next_turn_block`, `next_turn_draw`, `next_turn_energy`, `next_turn_stars`, `next_attack_free`, `next_skill_free`, `next_power_free`, `next_ethereal_free`
- 能力图标专用（仅用于 `register_rule` 的 `status_icon`，严禁随手 apply_status 除非要启用其引擎原生被动）：
  - `vicious`, `rupture`, `demon_form`, `juggernaut`, `feel_no_pain`, `dark_embrace`, `inferno`, `crimson_mantle`, `pyre`, `flame_barrier`, `rage`, `cruelty`, `hellraiser`, `aggression`, `juggling`, `accuracy`, `phantom_blades`, `accelerant`, `envenom`, `afterimage`, `noxious_fumes`, `infinite_blades`, `tools_of_the_trade`, `serpent_form`, `speedster`, `corrosive_wave`, `burst`, `loop`, `hailstorm`, `creative_ai`, `echo_form`, `machine_learning`, `storm`, `thunder`, `coolant`, `consuming_shadow`, `feral`, `iteration`, `spinner`, `subroutine`, `smokestack`, `arsenal`, `black_hole`, `child_of_stars`, `furnace`, `genesis`, `monarchs_gaze`, `monologue`, `orbit`, `parry`, `pillar_of_creation`, `spectrum_shift`, `sword_sage`, `tyranny`, `void_form`, `calcify`, `countdown`, `danse_macabre`, `demesne`, `devour_life`, `haunt`, `lethality`, `necro_mastery`, `oblivion`, `pagestorm`, `sentry_mode`, `shroud`, `sic_em`, `sleight_of_flesh`, `spirit_of_ash`
  - **重要**：给 `register_rule` 写 `rule_id` 时，务必使用唯一 ID（如 `"m2_a35_rule"`），同时将 `status_icon` 设为上面白名单中视觉最契合的图标 ID！

## 7. 合法 `vfx_preset` 白名单
`earthquake_stomp`, `hellfire_eruption`, `demon_ascension`, `meteor_bludgeon`, `whirlwind_cyclone`, `corruption_abyss`, `golden_fortress`, `flame_barrier_ring`, `thunder_judgment`, `crimson_sacrifice`, `blood_rend`, `savage_flurry`, `ash_incineration`, `titan_surge`, `battle_focus`

## 8. 平衡性铁律（必须严格遵守！）
1. **单批 100 张精确配比**：55 张 `common`（白卡）+ 30 张 `uncommon`（蓝卡）+ 15 张 `rare`（金卡）。
2. **绝不造单卡超模神卡**：
   - 白卡：1 费基准 `6~8伤` 或 `5~7甲` + 轻度状态/拼图；2 费基准 `12~14伤` 或 `11~13甲`；0 费基准 `3~4伤/甲` 或单次润滑。
   - 蓝卡：裸打略低于白卡（约 `0.8x`），但满足协同条件或作为转换引擎时达 `1.6x ~ 2.1x`！
   - 金卡：**裸打绝不超模**（高费 / 慢热能力 / 苛刻条件 / 依赖构筑铺垫），但配合对应套路时产生 `2.2x ~ 3.5x` 核爆！
3. **防 0 费无限循环漏洞**：严禁设计 `0 费且无条件净抽 >= 1 牌且不消耗` 的牌！凡是 0 费抽牌/回费，必须 `exhaust_self: true`、或带条件/限制、或需要配合弃牌/消耗/自残代价。
4. **中文牌名严禁与 `tools/mode2_specs/existing_names.txt` 重名，且 500 张之间严禁重名**！
5. **允许并鼓励跨轴联动**：每 50 张里至少安排 15~20 张跨机制桥梁牌（例如“易伤+力量”、“虚弱+格挡”、“消耗+灾厄”、“中毒+易伤”、“弃牌+充能球”、“自残+星星”、“格挡+奥斯提”等）！
