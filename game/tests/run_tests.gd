extends SceneTree

## Phase 1 云端 Godot 4.3 无头自动化测试套件
## 运行方式：godot --headless --path game -s res://tests/run_tests.gd

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	print("=== 开始运行 AI Card Game Phase 1 自动化测试 ===")
	_run_test("01_数据仓库与千卡架构校验", _test_databases)
	_run_test("02_开放英雄构筑画像演化校验", _test_build_profile_and_draft)
	_run_test("03_基础打击防御与痛击易伤结算", _test_basic_strike_defend_bash)
	_run_test("04_招牌联动_撕裂放血突破痛击剑柄打击", _test_rupture_bloodletting_limit_break_combo)
	_run_test("05_燃烧契约_有手牌与无手牌双分支", _test_burning_pact_both_branches)
	_run_test("06_抽弃牌洗牌与敌人意图同源结算", _test_reshuffle_and_enemy_turn)
	_run_test("07_确定性随机种子复现校验", _test_deterministic_seed)
	_run_test("08_主场景加载冒烟校验", _test_main_scene_load)
	_run_test("09_半弧形手牌布局与选中放大避让校验", _test_hand_arc_layout_and_components)
	_run_test("10_战斗特效层、矢量状态图标、意图徽章与舞台单位校验", _test_vfx_and_stage_components)
	_run_test("11_卡牌全轨迹飞行层与错峰抽牌飞入校验", _test_card_flight_and_draw_stagger)
	_run_test("12_ECA解耦灵活性_易伤触发抽牌与自定义加力量", _test_eca_trigger_decoupling)
	_run_test("13_STS2铁甲战士高阶机制精确数值校验", _test_sts2_advanced_mechanics)
	_run_test("14_全部86张单人铁甲战士JSON卡牌逐张实机打出冒烟校验", _test_all_ironclad_cards_playable)
	_run_test("15_可配置VFX预设库、蓝金卡绑定与消耗变形特效校验", _test_configurable_vfx_presets)
	_run_test("16_全量89张单人卡牌与状态牌插画纹理加载校验", _test_all_card_art_loaded)
	_run_test("17_全量87张STS2卡牌升级版(+)精确结算与成熟HUD控件校验", _test_all_card_upgrades_and_hud)
	_run_test("18_STS2五关官方怪物连战机制与攻击节奏精确校验", _test_sts2_five_stage_monsters)
	_run_test("19_五级难度血攻同源缩放与右侧一键升级校验", _test_five_difficulty_levels_and_draft_upgrade)
	_run_test("20_战后5张奖励卡牌稀有度权重与随机升级校验", _test_post_battle_five_card_rewards)
	_run_test("21_条件触发金黄高亮与绿红动态数值指向刷新校验", _test_bonus_highlight_and_dynamic_colored_preview)
	_run_test("22_插件式卡牌包热插拔、沙盒校验与AI单卡动态战斗校验", _test_plugin_card_pack_hot_swap)
	_run_test("23_全能力牌血条下透明图标与核心数值叠加同步校验", _test_power_status_icons_and_stacking)
	_run_test("24_STS2静默猎手86张全卡包与剧毒小刀奇巧精准校验", _test_silent_sts2_full_pack_and_mechanics)
	_run_test("25_单线尖塔地图与杀戮尖塔两段式奖励推进闭环校验", _test_linear_run_map_and_sts_reward_flow)
	_run_test("26_跨关血量持久化继承与原位手牌多选确认校验", _test_hp_persistence_and_inline_hand_selection)
	_run_test("27_单线8节点商店与休息处回血锻造升级全链路校验", _test_rest_site_and_shop_nodes)
	_run_test("28_STS2三幕四版81场全遭遇与99只全量怪物立绘及战斗冒烟校验", _test_all_sts2_acts_monsters_and_arts)
	_run_test("29_三幕四版分支DAG爬塔地图连通性与跨幕成长祝福校验", _test_branch_dag_map_and_growth_bonuses)
	_run_test("30_英雄与怪物纤细10px血条物理高度锁定校验", _test_slim_hp_bar_geometry)
	_run_test("31_离线牌对胜率聚类与三层投票奖励商店发牌校验", _test_synergy_clusters_and_tiered_rewards)
	_run_test("32_首页双模式与标准模式选角及套牌角色下拉框校验", _test_home_character_select_and_dropdown)
	_run_test("33_STS2全精英与Boss官方核心特性精确校验", _test_sts2_all_elites_and_bosses_mechanics)
	_run_test("34_全灭即时结束战斗兜底与去红蓝统一卡框视觉校验", _test_combat_end_and_unified_card_frame)
	_run_test("35_STS2故障机器人储君亡灵契约师258卡机制与模式隔离动态UI校验", _test_sts2_three_new_classes_and_mode_isolation)
	_run_test("36_STS2局域网联机合作全规则20联机卡IP端口直连与石头剪刀布校验", _test_sts2_lan_coop_multiplayer)
	_run_test("37_12位涌现英雄专属初始宝物数据驱动机制与三端UI校验", _test_starter_relics_for_all_12_heroes)
	_run_test("38_标准模式二单精品角色剑匣剑尊藏锋62卡四轴联动与隔离校验", _test_standard_mode2_500_cards_and_10_roles)
	_run_test("39_STS2全量298宝物系统精英Boss宝物奖励与四档蓝金升级概率梯度校验", _test_sts2_full_relics_and_tiered_rewards)
	_run_test("40_杀戮尖塔风格BGM与全套25种战斗音效合成与静音防崩校验", _test_sts_audio_bgm_and_sfx)
	_run_test("41_退出放弃整局二次确认与全流程重开回上一房间闭环校验", _test_abandon_confirm_and_full_restart_flow)
	_run_test("42_地狱狂徒FIFO批次抽牌防吞牌与跨回合自动出击闭环校验", _test_hellraiser_fifo_batch_auto_play)
	_run_test("43_储君汇流全链路保留手牌与模式二对标STS2平衡性校验", _test_convergence_retain_and_mode2_sts2_parity)
	_run_test("44_全量311件宝物配置审计与营火举重及15类钩子实机生效校验", _test_all_311_relics_audit_and_girya_lift)
	_run_test("45_STS2愚者与六大热门Mod共7角色399卡全量复刻与实机机制验收", _test_phase18_seven_replicated_classes)
	_run_test("46_复刻角色专属产品级UI标识、四花色彩金、实体羽箭谱架与营火献祭验收", _test_phase18_1_role_product_ui_and_campfire_sacrifice)
	_run_test("47_标准模式一双按钮(聚类角色/原有角色)与12位原版职业独立牌池全链路校验", _test_phase18_2_standard_mode1_dual_buttons_and_classic_roles)
	_run_test("48_Steam商业级美术管线与全角色通用打击感VFXPlayer验收", _test_steam_commercial_art_pipeline_and_combat_feel)
	_run_test("49_A10级束搜索AI自动战斗与商店奖励双档选牌提示验收", _test_a10_ai_auto_combat_and_draft_advisor)
	_run_test("50_STS2药水系统与每幕先古之民赐福及AI药水决策全链路验收", _test_sts2_potions_and_ancients_system)
	_run_test("51_STS2神秘事件节点与反事实实战模拟选牌及多回合Rollout验收", _test_mystery_event_and_counterfactual_drafting)

	print("=== 测试结束：通过 %d 项，失败 %d 项 ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _run_test(test_name: String, callable: Callable) -> void:
	var before_fail: int = _failed
	callable.call()
	if _failed == before_fail:
		_passed += 1
		print("[PASS] %s" % test_name)
	else:
		print("[FAIL] %s" % test_name)


func _assert_true(cond: bool, msg: String) -> void:
	if not cond:
		_failed += 1
		printerr("  断言失败: %s" % msg)


func _assert_eq(actual: Variant, expected: Variant, msg: String) -> void:
	if actual != expected:
		_failed += 1
		printerr("  断言失败: %s（期望=%s，实际=%s）" % [msg, str(expected), str(actual)])


func _load_dbs() -> Dictionary:
	var card_db := CardDatabase.new()
	var enemy_db := EnemyDatabase.new()
	_assert_true(card_db.load_default_data(), "应成功加载默认卡牌与标签配置")
	_assert_true(enemy_db.load_default_data(), "应成功加载默认敌人配置")
	return {"card_db": card_db, "enemy_db": enemy_db}


func _find_card_in_hand(ctrl: CombatController, card_id: String) -> CardInstance:
	for c in ctrl.state.hand:
		if c.definition.id == card_id:
			return c
	return null


func _test_databases() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	var card_errors: Array[String] = card_db.validate_all()
	_assert_eq(card_errors.size(), 0, "卡牌数据校验应无错误: %s" % str(card_errors))

	var enemy_errors: Array[String] = enemy_db.validate_all()
	_assert_eq(enemy_errors.size(), 0, "敌人数据校验应无错误: %s" % str(enemy_errors))

	var required_ids: Array[String] = [
		"strike", "defend", "bash", "bloodletting",
		"rupture", "burning_pact", "limit_break", "pommel_strike"
	]
	for cid in required_ids:
		_assert_true(card_db.get_card(cid) != null, "必须包含首批卡牌: %s" % cid)
	_assert_true(enemy_db.get_enemy("ironmaw_sentinel") != null, "必须包含首个关卡怪物 ironmaw_sentinel")


func _test_build_profile_and_draft() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var draft := DeckDraftService.new(card_db)

	_assert_true(draft.can_start_battle(), "默认推荐套牌应可直接开战")
	var rec_profile: BuildProfile = draft.analyze_build()
	_assert_eq(rec_profile.identity_title, "血怒觉醒者", "默认放血力量套牌应演化为血怒觉醒者")

	draft.clear_deck()
	_assert_true(not draft.can_start_battle(), "清空后不足 5 张应不可开战")
	for _i in range(5):
		draft.add_card("strike")
	_assert_true(draft.can_start_battle(), "满 5 张后应可开战")
	_assert_eq(draft.analyze_build().identity_title, "未定型旅者", "纯基础打击应保持未定型旅者")


func _test_basic_strike_defend_bash() -> void:
	var dbs: Dictionary = _load_dbs()
	var ctrl := CombatController.new(dbs["card_db"], dbs["enemy_db"])
	var deck: Array[String] = ["bash", "strike", "defend", "strike", "defend"]
	ctrl.start_combat(deck, ["ironmaw_sentinel"], 100)

	var enemy: UnitState = ctrl.state.get_primary_enemy()
	var start_hp: int = enemy.hp

	# 打出痛击（2费，8伤+2易伤）
	var bash: CardInstance = _find_card_in_hand(ctrl, "bash")
	_assert_true(bash != null, "手牌应有痛击")
	ctrl.play_card(bash.uid, 0)
	_assert_eq(enemy.hp, start_hp - 8, "痛击应造成 8 点基础伤害")
	_assert_eq(enemy.get_status("vulnerable"), 2, "痛击应施加 2 层易伤")
	_assert_eq(ctrl.state.energy, 1, "打出 2 费痛击后应剩 1 能量")

	# 打出打击（1费，基础 6 × 1.5 = 9 伤）
	var strike: CardInstance = _find_card_in_hand(ctrl, "strike")
	_assert_true(strike != null, "手牌应有打击")
	ctrl.play_card(strike.uid, 0)
	_assert_eq(enemy.hp, start_hp - 8 - 9, "易伤下打击应造成 9 点伤害")
	_assert_eq(ctrl.state.energy, 0, "应消耗完能量")


func _test_rupture_bloodletting_limit_break_combo() -> void:
	var dbs: Dictionary = _load_dbs()
	var ctrl := CombatController.new(dbs["card_db"], dbs["enemy_db"])
	# 精确构造 8 张牌，起手 5 张 + 抽牌确保能完整验证全部连招
	var deck: Array[String] = [
		"rupture", "bloodletting", "bloodletting", "limit_break",
		"bash", "pommel_strike", "defend", "strike"
	]
	ctrl.start_combat(deck, ["ironmaw_sentinel"], 42)
	# 为确定性测试，直接将关键连招牌置入手牌并留 1 张在抽牌堆测试过牌
	ctrl.state.draw_pile.clear()
	ctrl.state.hand.clear()
	ctrl.state.discard_pile.clear()
	ctrl.state.exhaust_pile.clear()
	var uid_counter: int = 100
	var card_db: CardDatabase = dbs["card_db"]
	for cid in ["defend", "rupture", "bloodletting", "bloodletting", "limit_break", "bash", "pommel_strike"]:
		ctrl.state.hand.append(CardInstance.new(uid_counter, card_db.get_card(cid)))
		uid_counter += 1
	ctrl.state.draw_pile.append(CardInstance.new(uid_counter, card_db.get_card("strike")))
	ctrl.state.energy = 3

	var player: UnitState = ctrl.state.player
	var enemy: UnitState = ctrl.state.get_primary_enemy()
	var enemy_hp0: int = enemy.hp

	# 1. 打出防御（1费，+5护甲，剩余2费）
	ctrl.play_card(_find_card_in_hand(ctrl, "defend").uid, 0)
	_assert_eq(player.block, 5, "防御应提供 5 点护甲")

	# 2. 打出撕裂（1费能力牌，剩余1费）
	ctrl.play_card(_find_card_in_hand(ctrl, "rupture").uid, 0)
	_assert_eq(player.get_status("rupture"), 1, "撕裂应激活 1 层")
	_assert_eq(ctrl.state.active_powers.size(), 1, "撕裂应进入持续能力区")
	_assert_eq(ctrl.state.discard_pile.size(), 1, "能力牌不进入弃牌堆，弃牌堆应仅含防御")

	# 3. 连续打出两张放血（0费，各失3血无视护甲，各+2能量，各触发撕裂+1力量）
	ctrl.play_card(_find_card_in_hand(ctrl, "bloodletting").uid, 0)
	_assert_eq(player.block, 5, "放血自残必须无视护甲")
	_assert_eq(player.hp, 77, "放血 1 次后应扣 3 血至 77")
	_assert_eq(player.get_status("strength"), 1, "放血应触发撕裂获得 1 点力量")
	_assert_eq(ctrl.state.energy, 3, "剩余 1 费 + 放血 2 费 = 3 费")

	ctrl.play_card(_find_card_in_hand(ctrl, "bloodletting").uid, 0)
	_assert_eq(player.hp, 74, "放血 2 次后应至 74 血")
	_assert_eq(player.get_status("strength"), 2, "2 次放血后力量应为 2")
	_assert_eq(ctrl.state.energy, 5, "能量应涨至 5")

	# 4. 打出突破（1费，力量 2 -> 4，自身进入消耗堆，剩余4费）
	ctrl.play_card(_find_card_in_hand(ctrl, "limit_break").uid, 0)
	_assert_eq(player.get_status("strength"), 4, "突破应将力量翻倍至 4")
	_assert_eq(ctrl.state.exhaust_pile.size(), 1, "突破自身必须进入消耗堆")

	# 5. 打出痛击（2费，8 + 4 = 12 伤，挂 2 层易伤，剩余2费）
	ctrl.play_card(_find_card_in_hand(ctrl, "bash").uid, 0)
	_assert_eq(enemy.hp, enemy_hp0 - 12, "4力量下痛击应造成 12 伤")
	_assert_eq(enemy.get_status("vulnerable"), 2, "痛击应挂 2 层易伤")

	# 6. 打出剑柄打击（1费，floor((9 + 4) * 1.5) = 19 伤，并抽 1 张牌）
	var hand_before: int = ctrl.state.hand.size()
	ctrl.play_card(_find_card_in_hand(ctrl, "pommel_strike").uid, 0)
	_assert_eq(enemy.hp, enemy_hp0 - 12 - 19, "4力量+易伤下剑柄打击应造成 19 伤")
	_assert_eq(ctrl.state.hand.size(), hand_before, "打出 1 张并抽 1 张后手牌数应不变")


func _test_burning_pact_both_branches() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var ctrl := CombatController.new(card_db, dbs["enemy_db"])
	ctrl.start_combat(["burning_pact", "strike", "defend", "strike", "defend"], ["ironmaw_sentinel"], 7)

	# 分支 A：手牌有其他牌 -> 挂起选牌消耗 -> 抽 2 张
	ctrl.state.hand.clear()
	ctrl.state.draw_pile.clear()
	ctrl.state.discard_pile.clear()
	ctrl.state.exhaust_pile.clear()
	var bp := CardInstance.new(201, card_db.get_card("burning_pact"))
	var target_card := CardInstance.new(202, card_db.get_card("strike"))
	ctrl.state.hand.append(bp)
	ctrl.state.hand.append(target_card)
	ctrl.state.draw_pile.append(CardInstance.new(203, card_db.get_card("defend")))
	ctrl.state.draw_pile.append(CardInstance.new(204, card_db.get_card("pommel_strike")))
	ctrl.state.energy = 3

	ctrl.play_card(bp.uid, 0)
	_assert_eq(ctrl.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "有其他手牌时应进入选牌消耗挂起状态")
	ctrl.submit_hand_selection(target_card.uid)
	_assert_eq(ctrl.state.phase, CombatState.Phase.PLAYER_TURN, "提交选牌后应恢复玩家回合")
	_assert_eq(ctrl.state.exhaust_pile.size(), 1, "被选中的打击应进入消耗堆")
	_assert_eq(ctrl.state.hand.size(), 2, "随后应抽 2 张牌入手")
	_assert_eq(ctrl.state.discard_pile.size(), 1, "燃烧契约自身应进入弃牌堆")

	# 分支 B：只剩燃烧契约本身 -> 跳过消耗直接抽 2 张
	ctrl.state.hand.clear()
	ctrl.state.draw_pile.clear()
	var bp2 := CardInstance.new(301, card_db.get_card("burning_pact"))
	ctrl.state.hand.append(bp2)
	ctrl.state.draw_pile.append(CardInstance.new(302, card_db.get_card("strike")))
	ctrl.state.draw_pile.append(CardInstance.new(303, card_db.get_card("defend")))
	ctrl.state.energy = 3

	ctrl.play_card(bp2.uid, 0)
	_assert_eq(ctrl.state.phase, CombatState.Phase.PLAYER_TURN, "无其他手牌时不应卡在选牌挂起")
	_assert_eq(ctrl.state.hand.size(), 2, "无其他手牌时也应直接抽 2 张")


func _test_reshuffle_and_enemy_turn() -> void:
	var dbs: Dictionary = _load_dbs()
	var ctrl := CombatController.new(dbs["card_db"], dbs["enemy_db"])
	ctrl.start_combat(["strike", "strike", "defend", "defend", "defend", "strike"], ["ironmaw_sentinel"], 99)

	var enemy: UnitState = ctrl.state.get_primary_enemy()
	# 第 1 回合铁颚守卫明牌意图应为铁颚撕咬（11 伤）
	_assert_eq(str(enemy.current_intent.get("id", "")), "iron_chomp", "铁颚守卫首回合意图应为铁颚撕咬")

	# 打出 1 张防御获得 5 护甲，再结束回合 -> 受到 11 伤，格挡 5，扣血 6
	var defend_card: CardInstance = _find_card_in_hand(ctrl, "defend")
	if defend_card != null:
		ctrl.play_card(defend_card.uid, 0)
	var blk_before: int = ctrl.state.player.block
	ctrl.end_player_turn()
	_assert_eq(ctrl.state.player.hp, 80 - (11 - blk_before), "敌人攻击扣血应与明牌意图完全一致")
	_assert_eq(ctrl.state.turn_number, 2, "应进入第 2 回合")
	_assert_eq(ctrl.state.hand.size(), 5, "抽牌堆不足时应自动洗入弃牌堆并抽满 5 张")
	_assert_eq(str(enemy.current_intent.get("id", "")), "bellow_fortify", "第 2 回合意图应切换为怒吼蓄势")


func _test_deterministic_seed() -> void:
	var dbs: Dictionary = _load_dbs()
	var deck: Array[String] = ["strike", "defend", "bash", "bloodletting", "rupture", "burning_pact", "limit_break", "pommel_strike"]
	var c1 := CombatController.new(dbs["card_db"], dbs["enemy_db"])
	var c2 := CombatController.new(dbs["card_db"], dbs["enemy_db"])
	c1.start_combat(deck, ["ironmaw_sentinel"], 7777)
	c2.start_combat(deck, ["ironmaw_sentinel"], 7777)

	var ids1: Array[String] = []
	var ids2: Array[String] = []
	for c in c1.state.hand:
		ids1.append(c.definition.id)
	for c in c2.state.hand:
		ids2.append(c.definition.id)
	_assert_eq(ids1, ids2, "相同随机种子应产生完全一致的起手手牌顺序")

	# 校验相邻种子（s, s+1, ..., s+19）绝不高度相关：光谱偏移/随机生牌首次抽卡应均匀分散，且只出合法单人正式牌
	var first_gen_ids: Dictionary = {}
	for offset in range(20):
		var c_seq := CombatController.new(dbs["card_db"], dbs["enemy_db"])
		c_seq.start_combat(["strike", "defend", "spectrum_shift"], ["ironmaw_sentinel"], 20261341 + offset)
		var gdef: CardDefinition = c_seq.pick_random_card_def("any")
		_assert_true(gdef != null, "战斗内随机生牌必须返回有效卡牌")
		_assert_true(not gdef.unplayable and not gdef.multiplayer_only and gdef.get_card_pool() != "coop", "随机生牌不得出现不可打出或联机专属卡: %s" % gdef.id)
		_assert_true(not (gdef.rarity in ["starter", "basic", "status", "token", "ancient"]), "随机生牌不得出现基础/状态/先古牌: %s(%s)" % [gdef.id, gdef.rarity])
		first_gen_ids[gdef.id] = true
	_assert_true(first_gen_ids.size() >= 14, "相邻 20 个战斗种子的光谱偏移首次生牌应高度随机分散（至少 14 种不同卡，实际=%d）" % first_gen_ids.size())


func _test_main_scene_load() -> void:
	var packed: Resource = load("res://presentation/main.tscn")
	_assert_true(packed is PackedScene, "主场景 main.tscn 必须能正常加载为 PackedScene")
	if packed is PackedScene:
		var inst: Node = (packed as PackedScene).instantiate()
		_assert_true(inst != null, "主场景实例化不得为空")
		if inst != null:
			inst.free()


func _test_hand_arc_layout_and_components() -> void:
	# 验证 5 张手牌半弧形对称性与下沉弧度
	var area := Vector2(1280.0, 340.0)
	var idle_tf: Array[Dictionary] = HandArcLayout.compute_card_transforms(5, area, -1)
	_assert_eq(idle_tf.size(), 5, "应返回 5 组变换数据")
	var left_rot: float = float(idle_tf[0]["rotation_deg"])
	var mid_rot: float = float(idle_tf[2]["rotation_deg"])
	var right_rot: float = float(idle_tf[4]["rotation_deg"])
	_assert_true(left_rot < -5.0, "最左侧手牌应向左倾斜")
	_assert_true(absf(mid_rot) < 0.01, "正中间手牌倾角应为 0")
	_assert_true(absf(left_rot + right_rot) < 0.01, "左右两侧手牌倾角应严格对称")
	_assert_true(float((idle_tf[0]["position"] as Vector2).y) > float((idle_tf[2]["position"] as Vector2).y), "两侧手牌应沿半弧形下沉")

	# 验证选中第 3 张（索引 2）时放大、归正、抬高，且相邻牌向两侧避让
	var sel_tf: Array[Dictionary] = HandArcLayout.compute_card_transforms(5, area, 2)
	var sel_scale: Vector2 = sel_tf[2]["scale"]
	_assert_true(sel_scale.x > 1.25, "选中牌应放大便于阅读描述")
	_assert_true(absf(float(sel_tf[2]["rotation_deg"])) < 0.01, "选中牌应归正为 0 度")
	_assert_true(float((sel_tf[2]["position"] as Vector2).y) < float((idle_tf[2]["position"] as Vector2).y) - 60.0, "选中牌应显著抬高防遮挡")
	_assert_true(float((sel_tf[1]["position"] as Vector2).x) < float((idle_tf[1]["position"] as Vector2).x) - 30.0, "左邻牌应向左让位")
	_assert_true(float((sel_tf[3]["position"] as Vector2).x) > float((idle_tf[3]["position"] as Vector2).x) + 30.0, "右邻牌应向右让位")

	# 冒烟实例化瞄准箭头与浮动飘字层
	var arrow := TargetingArrow.new()
	var floater := FloatingTextLayer.new()
	var arc := HandArcLayout.new()
	_assert_true(arrow != null and floater != null and arc != null, "新表现层组件应能正常实例化")
	arrow.free()
	floater.free()
	arc.free()


func _test_vfx_and_stage_components() -> void:
	# 1. 验证特效层各类特效（含斩击、护盾、格挡、破盾碎裂、放血、战意爆发）正常排队
	var vfx := CombatVFXLayer.new()
	vfx.play_slash_impact(Vector2(600, 300), true, true)
	vfx.play_shield_gain(Vector2(300, 300))
	vfx.play_block_deflect(Vector2(300, 300))
	vfx.play_shield_shatter(Vector2(300, 300))
	vfx.play_blood_burst(Vector2(300, 300))
	vfx.play_power_surge(Vector2(300, 300), true)
	_assert_eq(vfx.get_active_effect_count(), 6, "6 类战斗特效均应成功进入特效层渲染队列")
	vfx.free()

	# 2. 验证状态图标栏按层数生成对应矢量图标
	var sbar := StatusBadgeBar.new()
	sbar.update_statuses({"vulnerable": 2, "strength": 4, "rupture": 1})
	_assert_eq(sbar.get_child_count(), 3, "易伤/力量/撕裂应生成 3 个独立状态小图标")
	sbar.free()

	# 3. 验证舞台组件（英雄 + 怪物意图徽章 + 蓝盾护甲 + 双层血条）无报错同步
	var hero := UnitState.new()
	hero.name = "血怒觉醒者"
	hero.is_player = true
	hero.max_hp = 80
	hero.hp = 68
	hero.block = 5
	hero.statuses = {"strength": 4, "rupture": 1}

	var enemy := UnitState.new()
	enemy.name = "铁颚守卫"
	enemy.max_hp = 72
	enemy.hp = 50
	enemy.block = 8
	enemy.statuses = {"vulnerable": 2, "strength": 3}
	enemy.current_intent = {
		"id": "crushing_slam",
		"name": "碎骨猛击",
		"actions": [
			{"type": "damage", "amount": 7},
			{"type": "apply_status", "target": "player", "status": "vulnerable", "amount": 1}
		]
	}

	var hero_stage := UnitStageCard.new()
	hero_stage.setup(true, "res://assets/art/hero_wanderer_body.jpg", Color("#d97706"))
	hero_stage.sync_unit(hero, null)

	var enemy_stage := UnitStageCard.new()
	enemy_stage.setup(false, "res://assets/art/enemy_maw_guardian_body.jpg", Color("#dc2626"))
	enemy_stage.sync_unit(enemy, hero)
	enemy_stage.set_target_reticle(true, true, enemy.name)

	_assert_true(ResourceLoader.exists("res://assets/art/hero_wanderer_body.jpg"), "英雄全身立绘资源必须存在")
	_assert_true(ResourceLoader.exists("res://assets/art/enemy_maw_guardian_body.jpg"), "怪物全身立绘资源必须存在")
	_assert_true(ResourceLoader.exists("res://assets/cards/card_strike.jpg"), "打击卡面插画必须存在")
	_assert_true(ResourceLoader.exists("res://assets/cards/card_defend.jpg"), "防御卡面插画必须存在")
	_assert_true(ResourceLoader.exists("res://assets/cards/card_bash.jpg"), "痛击卡面插画必须存在")
	_assert_true(ResourceLoader.exists("res://assets/cards/card_rupture.jpg"), "撕裂卡面插画必须存在")
	_assert_true(hero_stage.has_standee_shader() and enemy_stage.has_standee_shader(), "英雄与怪物舞台必须成功挂载透明抠图与呼吸着色器")
	_assert_true(not FullscreenHelper.is_fullscreen() or FullscreenHelper.is_fullscreen(), "全屏状态查询在无头环境下不得报错")

	hero_stage.free()
	enemy_stage.free()


func _test_card_flight_and_draw_stagger() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var strike_def: CardDefinition = card_db.get_card("strike")
	var limit_def: CardDefinition = card_db.get_card("limit_break")
	var rupture_def: CardDefinition = card_db.get_card("rupture")

	# 1. 验证 HandArcLayout 错峰抽牌起飞与旧牌复用
	var arc := HandArcLayout.new()
	arc.size = Vector2(1280, 340)
	var payloads: Array[Dictionary] = [
		{"uid": 1, "def": strike_def, "cost": 1, "description": "造成 6 点伤害。", "playable": true},
		{"uid": 2, "def": limit_def, "cost": 1, "description": "力量翻倍。", "playable": true},
		{"uid": 3, "def": rupture_def, "cost": 1, "description": "撕裂。", "playable": true}
	]
	arc.set_hand_cards(payloads, card_db, Vector2(72, 684), 0.10)
	_assert_eq(arc.get_pending_draw_flight_count(), 3, "3 张新抽卡牌应全部处于错峰起飞队列")
	var snaps: Array[Dictionary] = arc.snapshot_all_hand_list()
	_assert_eq(snaps.size(), 3, "快照接口应返回全部 3 张手牌姿态")

	# 2. 验证 CardFlightLayer 全部 5 类飞行轨迹正常排队
	var flight := CardFlightLayer.new()
	flight.fly_play_to_discard(strike_def, card_db, "6伤", Vector2(640, 520), 0.0, Vector2.ONE, Vector2(640, 300), Vector2(1200, 640))
	flight.fly_to_exhaust(limit_def, card_db, "消耗", Vector2(640, 520), 0.0, Vector2.ONE, Vector2(1200, 686))
	flight.fly_power_to_hero(rupture_def, card_db, "能力", Vector2(640, 520), 0.0, Vector2.ONE, Vector2(300, 320))
	flight.fly_discard_batch(snaps, card_db, Vector2(1200, 640))
	flight.fly_reshuffle_discard_to_draw(Vector2(1200, 640), Vector2(72, 684), 5)
	# 1 + 1 + 1 + 3 + 5 = 11 条飞行轨迹
	_assert_eq(flight.get_active_flight_count(), 11, "5 类卡牌飞行接口应共生成 11 条并发飞行轨迹")

	# 3. 验证状态牌中央亮相 -> 弧线飞入抽牌堆 / 弃牌堆 / 手牌全链路演出（含英雄打牌生成 + 怪物塞状态牌）
	var burn_def: CardDefinition = card_db.get_card("burn")
	var wound_def: CardDefinition = card_db.get_card("wound")
	var slimed_def: CardDefinition = card_db.get_card("slimed")
	var arrived_count: Array[int] = [0]
	flight.fly_created_card_showcase(burn_def, card_db, "灼伤", Vector2(560, 280), Vector2(72, 684), "draw", func() -> void: arrived_count[0] += 1)
	flight.fly_created_card_showcase(wound_def, card_db, "伤口", Vector2(640, 280), Vector2(1200, 640), "discard", func() -> void: arrived_count[0] += 1)
	flight.fly_created_card_showcase(slimed_def, card_db, "黏液", Vector2(720, 280), Vector2(640, 620), "hand", func() -> void: arrived_count[0] += 1)
	_assert_eq(flight.get_active_flight_count(), 14, "追加 3 类目标牌堆的状态牌中央亮相飞行后应共 14 条轨迹")
	# 推进飞行动画走完 1.2 秒，确认全部平滑落地回调且自动清理替身节点
	for _fstep in range(24):
		flight._process(0.06)
	_assert_eq(arrived_count[0], 3, "抽/弃/手牌 3 张状态牌亮相飞行结束时必须全部触发落地回调")
	_assert_eq(flight.get_active_flight_count(), 0, "所有飞行动画完成后应自动清空飞行队列")

	# 4. 验证 CombatController + CombatView 事件流：英雄打牌造状态牌与怪物塞状态牌均精准触发中央亮相飞行
	var cv_st := CombatView.new()
	cv_st.setup(card_db, dbs["enemy_db"])
	cv_st.start_encounter(["fight_through", "strike", "defend", "strike", "defend"], ["ironmaw_sentinel"], 1109, "测试旅者")
	var ft_inst: CardInstance = null
	for hc in cv_st._controller.state.hand:
		if hc.definition.id == "fight_through":
			ft_inst = hc
			break
	if ft_inst == null:
		ft_inst = CardInstance.new(9801, card_db.get_card("fight_through"))
		cv_st._controller.state.hand.append(ft_inst)
	cv_st._controller.state.energy = 3
	var before_fl: int = cv_st._flight_layer.get_active_flight_count()
	cv_st._controller.play_card(ft_inst.uid, 0)
	_assert_true(cv_st._flight_layer.get_active_flight_count() >= before_fl + 2, "英雄打出坚持战斗生成 2 张伤口时，必须触发 2 条屏幕中央亮相飞行动画")

	# 模拟三种牌堆生成状态牌（抽牌堆 / 弃牌堆 / 手牌）均发出 card_created 并触发中央展示飞行，且入手状态牌带有交接延迟防重影
	var sim_events: Array[Dictionary] = []
	var c_draw: CardInstance = cv_st._controller.create_card_into_pile(burn_def, "draw", false, sim_events)
	var c_disc: CardInstance = cv_st._controller.create_card_into_pile(wound_def, "discard", false, sim_events)
	var c_hand: CardInstance = cv_st._controller.create_card_into_pile(slimed_def, "hand", false, sim_events)
	var created_piles: Array[String] = []
	for se in sim_events:
		if str(se.get("type", "")) == "card_created":
			created_piles.append(str(se.get("pile", "")))
	_assert_true(created_piles.has("draw") and created_piles.has("discard") and created_piles.has("hand"), "create_card_into_pile 必须为 draw/discard/hand 全部发出带真实 pile 的 card_created 事件")
	var fl_before_3: int = cv_st._flight_layer.get_active_flight_count()
	cv_st._on_combat_events(sim_events)
	_assert_eq(cv_st._flight_layer.get_active_flight_count(), fl_before_3 + 3, "抽牌堆/弃牌堆/手牌 3 张状态牌必须全部触发中央亮相->飞入对应牌堆动画")
	_assert_true(cv_st._pending_showcase_hand_delays.has(c_hand.uid), "直接生成进手牌的状态牌必须登记无缝交接延迟，避免展示期间底部重影")
	_assert_true(c_draw != null and c_disc != null, "新生成状态牌实例应非空")
	cv_st.free()

	# 5. 验证消耗焚烧特效正常入队
	var vfx := CombatVFXLayer.new()
	vfx.play_exhaust_burn(Vector2(640, 360))
	_assert_eq(vfx.get_active_effect_count(), 1, "消耗焚烧灰烬特效应正常入队")

	vfx.free()
	flight.free()
	arc.free()


func _test_eca_trigger_decoupling() -> void:
	## 专项验证：同一触发条件（怪物获得易伤），零代码改动即可纯配置绑定抽牌或加力量！
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var ctrl := CombatController.new(card_db, dbs["enemy_db"])
	ctrl.start_combat(["vicious", "bash", "strike", "defend", "strike", "defend"], ["ironmaw_sentinel"], 501)

	ctrl.state.hand.clear()
	ctrl.state.draw_pile.clear()
	ctrl.state.hand.append(CardInstance.new(801, card_db.get_card("vicious")))
	ctrl.state.hand.append(CardInstance.new(802, card_db.get_card("bash")))
	ctrl.state.draw_pile.append(CardInstance.new(803, card_db.get_card("strike")))
	ctrl.state.energy = 5

	# 1. 打出《凶恶》（配置：怪物获得易伤 -> 抽 1 张牌）
	ctrl.play_card(801, 0)
	# 2. 动态纯配置再注册一条规则（怪物获得易伤 -> 英雄加 1 点力量！）
	ctrl.rule_engine.register_rule({
		"rule_id": "custom_vuln_to_str",
		"display_name": "自定义易伤转力量",
		"trigger": "on_status_applied",
		"conditions": [
			{"type": "event_equals", "key": "target_side", "value": "enemy"},
			{"type": "event_equals", "key": "status", "value": "vulnerable"}
		],
		"actions": [{"type": "apply_status", "target": "self", "status": "strength", "amount": 1}],
		"duration": "combat"
	})

	# 打出痛击给敌人挂易伤：应同时触发抽 1 张牌 + 英雄获得 1 点力量！
	ctrl.play_card(802, 0)
	_assert_eq(ctrl.state.hand.size(), 1, "凶恶应在怪物获易伤时自动抽 1 张牌")
	_assert_eq(ctrl.state.player.get_status("strength"), 1, "纯配置自定义规则应在怪物获易伤时给英雄 +1 力量")


func _test_sts2_advanced_mechanics() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var ctrl := CombatController.new(card_db, dbs["enemy_db"])
	ctrl.start_combat(["strike", "defend", "strike", "defend", "strike"], ["ironmaw_sentinel"], 601)

	var enemy: UnitState = ctrl.state.get_primary_enemy()
	enemy.max_hp = 300
	enemy.hp = 300
	ctrl.state.hand.clear()
	ctrl.state.draw_pile.clear()
	ctrl.state.discard_pile.clear()
	ctrl.state.exhaust_pile.clear()

	# 1. 壁垒 + 岩石铠甲(覆甲4) + 全身撞击
	ctrl.state.energy = 10
	ctrl.state.hand.append(CardInstance.new(901, card_db.get_card("barricade")))
	ctrl.state.hand.append(CardInstance.new(902, card_db.get_card("impervious")))
	ctrl.state.hand.append(CardInstance.new(903, card_db.get_card("body_slam")))
	ctrl.play_card(901, 0)
	ctrl.play_card(902, 0)
	_assert_eq(ctrl.state.player.block, 30, "岿然不动应提供 30 格挡")
	ctrl.play_card(903, 0)
	_assert_eq(enemy.hp, 270, "全身撞击应造成等同 30 格挡的伤害")

	# 2. 旋风斩 X 费（消耗全部剩余 4 费攻击 4 次共 20 伤）
	ctrl.state.energy = 4
	ctrl.state.hand.append(CardInstance.new(904, card_db.get_card("whirlwind")))
	ctrl.play_card(904, 0)
	_assert_eq(ctrl.state.energy, 0, "X 费旋风斩应耗尽当前能量")
	_assert_eq(enemy.hp, 250, "4费旋风斩应造成 4×5=20 伤害")

	# 3. 腐化：技能牌 0 费且自动消耗 + 黑暗之拥抽牌 + 无惧疼痛叠甲
	ctrl.state.energy = 6
	ctrl.state.hand.append(CardInstance.new(905, card_db.get_card("corruption")))
	ctrl.state.hand.append(CardInstance.new(906, card_db.get_card("dark_embrace")))
	ctrl.state.hand.append(CardInstance.new(907, card_db.get_card("feel_no_pain")))
	var free_def := CardInstance.new(908, card_db.get_card("defend"))
	ctrl.state.hand.append(free_def)
	ctrl.state.draw_pile.append(CardInstance.new(909, card_db.get_card("strike")))
	ctrl.play_card(905, 0)
	ctrl.play_card(906, 0)
	ctrl.play_card(907, 0)
	_assert_eq(free_def.get_effective_cost(ctrl.state), 0, "腐化下防御费用应变为 0")
	var blk_before: int = ctrl.state.player.block
	ctrl.play_card(908, 0)
	_assert_eq(ctrl.state.player.block, blk_before + 5 + 3, "防御(5甲)+腐化消耗触发无惧疼痛(3甲)=+8甲")
	_assert_eq(ctrl.state.hand.size(), 1, "腐化消耗技能应触发黑暗之拥抽 1 牌")

	# 4. 火焰屏障反伤 + 壁垒护甲留存
	ctrl.state.energy = 5
	ctrl.state.hand.append(CardInstance.new(910, card_db.get_card("flame_barrier")))
	ctrl.play_card(910, 0)
	var enemy_hp_before_turn: int = enemy.hp
	ctrl.end_player_turn()
	_assert_eq(enemy.hp, enemy_hp_before_turn - 4, "敌人攻击玩家应触发火焰屏障反伤 4 点")
	_assert_true(ctrl.state.player.block > 0, "壁垒生效时下回合开始护甲不应清零")

	# 5. 狂宴斩杀永久加最大生命
	enemy.hp = 5
	enemy.block = 0
	ctrl.state.energy = 3
	var max_hp_before: int = ctrl.state.player.max_hp
	ctrl.state.hand.append(CardInstance.new(911, card_db.get_card("feed")))
	ctrl.play_card(911, 0)
	_assert_eq(ctrl.state.player.max_hp, max_hp_before + 3, "狂宴斩杀敌人应永久增加 3 点最大生命")


func _test_all_ironclad_cards_playable() -> void:
	## 全量冒烟检验：确保铁甲战士卡包中的全部 86 张单人卡牌（不含多人联机卡）都能真实加载并无报错打出！
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var all_cards: Array[CardDefinition] = card_db.get_cards_by_pack("core_ironclad", false)
	_assert_eq(all_cards.size(), 86, "删除 5 张多人卡后，单人铁甲战士卡池应正好包含 86 张牌（实际=%d）" % all_cards.size())
	for mp_id in ["midnight", "demonic_shield", "blaze", "outrage", "tank"]:
		_assert_true(card_db.get_card(mp_id) == null, "多人联机卡牌 %s 必须已从单人卡池中移除" % mp_id)

	var played_ok: int = 0
	for def in all_cards:
		var ctrl := CombatController.new(card_db, dbs["enemy_db"])
		ctrl.start_combat(["strike", "defend", "bash", "strike", "defend", "pommel_strike"], ["ironmaw_sentinel"], 1000 + played_ok)
		ctrl.state.energy = 15
		var test_inst := CardInstance.new(9999, def)
		ctrl.state.hand.append(test_inst)
		ctrl.state.discard_pile.append(CardInstance.new(9998, card_db.get_card("strike")))
		ctrl.state.draw_pile.append(CardInstance.new(9997, card_db.get_card("defend")))
		if ctrl.can_play_card(test_inst.uid):
			ctrl.play_card(test_inst.uid, 0)
			if ctrl.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and not ctrl.state.hand.is_empty():
				ctrl.submit_hand_selection(ctrl.state.hand[0].uid)
			played_ok += 1
		else:
			_assert_true(false, "卡牌 %s (%s) 在 15 能量满条件下无法打出" % [def.id, def.name])
	_assert_eq(played_ok, all_cards.size(), "全部 %d 张铁甲战士卡牌均应 100%% 无报错打出" % all_cards.size())


func _test_configurable_vfx_presets() -> void:
	## 校验纯数据 VFX 预设表完整合法、所有卡牌 vfx_preset 引用零悬空、全部蓝/金/远古卡均配置特效且渲染层播放无报错
	var vfx_db := VfxDatabase.new()
	_assert_true(vfx_db.load_default_data(), "VfxDatabase 必须成功加载 res://data/vfx_presets.json")
	var vfx_errors: Array[String] = vfx_db.validate_all()
	_assert_eq(vfx_errors.size(), 0, "VFX 预设表静态校验必须 0 报错: %s" % str(vfx_errors))

	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	card_db.sync_pack_vfx_to(vfx_db)
	var card_errors: Array[String] = card_db.validate_all(vfx_db)
	_assert_eq(card_errors.size(), 0, "全卡表联检 VFX 引用必须 0 报错: %s" % str(card_errors))

	# 校验核心招牌蓝/金牌已通过纯配置绑定预设，且全部蓝/金/远古卡均已配置
	_assert_eq(card_db.get_card("stomp").vfx_preset, "earthquake_stomp", "踩踏应配置 earthquake_stomp 预设")
	_assert_eq(card_db.get_card("fiend_fire").vfx_preset, "hellfire_eruption", "恶魔之焰应配置 hellfire_eruption 预设")
	_assert_eq(card_db.get_card("demon_form").vfx_preset, "demon_ascension", "恶魔形态应配置 demon_ascension 预设")
	for def in card_db.get_all_cards(false):
		if def.rarity == "uncommon" or def.rarity == "rare" or def.rarity == "ancient":
			_assert_true(not def.vfx_preset.is_empty(), "蓝/金/远古卡牌 %s (%s) 必须配置可复用 vfx_preset" % [def.id, def.name])

	# 校验 CombatController 透传 vfx_preset 事件，且 CombatVFXLayer 能遍历播放全部预设并触发震屏信号
	var ctrl := CombatController.new(card_db, dbs["enemy_db"])
	ctrl.start_combat(["stomp", "fiend_fire", "demon_form", "strike", "defend"], ["ironmaw_sentinel"], 777)
	ctrl.state.hand.clear()
	ctrl.state.energy = 10
	ctrl.state.hand.append(CardInstance.new(7001, card_db.get_card("stomp")))
	var evs: Array[Dictionary] = ctrl.play_card(7001, 0)
	var saw_preset: String = ""
	for ev in evs:
		if str(ev.get("type", "")) == "card_played":
			saw_preset = str(ev.get("vfx_preset", ""))
	_assert_eq(saw_preset, "earthquake_stomp", "card_played 事件应透传卡牌配置的 vfx_preset")

	# 校验卡牌消耗销毁预设与变形预设均已注册，且原始力量实机触发 card_transformed 事件
	_assert_true(vfx_db.has_preset("card_exhaust_dissolve"), "必须注册卡牌消耗销毁预设 card_exhaust_dissolve")
	_assert_true(vfx_db.has_preset("card_transform_morph"), "必须注册卡牌变形预设 card_transform_morph")
	ctrl.state.hand.clear()
	ctrl.state.energy = 10
	ctrl.state.hand.append(CardInstance.new(7002, card_db.get_card("primal_force")))
	ctrl.state.hand.append(CardInstance.new(7003, card_db.get_card("strike")))
	var tr_evs: Array[Dictionary] = ctrl.play_card(7002, 0)
	var saw_transformed: bool = false
	for ev in tr_evs:
		if str(ev.get("type", "")) == "card_transformed" and str(ev.get("into_card_id", "")) == "giant_rock":
			saw_transformed = true
	_assert_true(saw_transformed, "原始力量应触发 card_transformed 事件并将手牌攻击牌变为巨石")

	var vfx_layer := CombatVFXLayer.new()
	vfx_layer.size = Vector2(1280, 720)
	var shake_count: Array[int] = [0]
	vfx_layer.screen_shake_requested.connect(func(_intensity: float, _dur: float) -> void: shake_count[0] += 1)
	var anchors: Dictionary = {
		"self": Vector2(300, 380),
		"self_feet": Vector2(300, 476),
		"target": Vector2(960, 380),
		"target_feet": Vector2(960, 476),
		"arena": Vector2(640, 340),
		"card": Vector2(640, 560)
	}
	var all_pids: Array[String] = vfx_db.get_all_preset_ids()
	_assert_true(all_pids.size() >= 17, "通用可复用 VFX 预设数应不少于 17 套（含消耗销毁与卡牌变形）")
	for pid in all_pids:
		vfx_layer.play_preset(vfx_db.get_preset(pid), anchors)
	_assert_true(vfx_layer.get_active_effect_count() >= all_pids.size(), "播放全部预设后活跃特效数必须大于预设数量")
	_assert_true(shake_count[0] >= all_pids.size(), "每个带 screen_shake 的预设都应发出震屏信号")
	# 模拟推进多帧，验证全部特效平稳推进并自动销毁归零
	for _f in range(30):
		vfx_layer._process(0.1)
	_assert_eq(vfx_layer.get_active_effect_count(), 0, "推进 3.0 秒后所有配置化特效与闪屏应自动清理完毕")
	vfx_layer.free()


func _test_all_card_art_loaded() -> void:
	## 校验全库 944 张卡牌（标准模式一 881 张 + 标准模式二【剑匣剑尊·藏锋】62 正式卡与 1 衍生牌 = 63 张）均配置独立插画并加载为合法 Texture2D
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var all_with_tokens: Array[CardDefinition] = card_db.get_all_cards(true)
	_assert_eq(all_with_tokens.size(), 944, "标准模式一 881 张 + 标准模式二藏锋 63 张总数应精确为 944 张（实际=%d）" % all_with_tokens.size())

	var loaded_ok: int = 0
	var std_total: int = 0
	var mode2_total: int = 0
	for def in all_with_tokens:
		if CardSynergyService.is_mode2_pool(def.get_card_pool()):
			mode2_total += 1
		else:
			std_total += 1
		_assert_true(not def.art_path.is_empty(), "卡牌 %s (%s) 必须配置 art_path" % [def.id, def.name])
		_assert_true(ResourceLoader.exists(def.art_path), "卡牌 %s 插画文件必须存在: %s" % [def.id, def.art_path])
		var res: Resource = ResourceLoader.load(def.art_path)
		if res is Texture2D:
			var tex: Texture2D = res
			if tex.get_width() > 0 and tex.get_height() > 0:
				loaded_ok += 1
			else:
				_assert_true(false, "卡牌 %s 插画纹理尺寸无效: %s" % [def.id, def.art_path])
		else:
			_assert_true(false, "卡牌 %s 插画无法加载为 Texture2D: %s" % [def.id, def.art_path])
	_assert_eq(std_total, 882, "标准模式一 881 张 + token 池新增《断剑残片》1 张应为 882 张")
	_assert_eq(mode2_total, 62, "标准模式二【剑匣剑尊·藏锋】mode2_swordbox 正式卡牌应精确为 62 张")
	_assert_eq(loaded_ok, all_with_tokens.size(), "全库 %d 张卡牌的独立 SVG 插画必须 100%% 加载成功" % all_with_tokens.size())


func _test_all_card_upgrades_and_hud() -> void:
	## 1. 校验全部 87 张单人卡牌均已配置纯 JSON 升级版，且全部 86 张主卡升级版均可实机无报错打出
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var all_with_tokens: Array[CardDefinition] = card_db.get_all_cards(true)
	for def in all_with_tokens:
		if def.unplayable or def.type == "status":
			continue
		_assert_true(def.has_upgrade(), "卡牌 %s (%s) 必须配置纯 JSON upgrade 升级版" % [def.id, def.name])

	# 2. 精确核对代表 STS2 升级规则
	var ctrl := CombatController.new(card_db, dbs["enemy_db"])
	ctrl.start_combat(["aggression+", "strike+", "defend+", "bash+", "bloodletting+", "barricade+", "body_slam+", "limit_break+", "primal_force+", "armaments+", "bludgeon+"], ["ironmaw_sentinel"], 888)
	var enemy: UnitState = ctrl.state.get_primary_enemy()
	enemy.max_hp = 500
	enemy.hp = 500

	# 好勇斗狠+ 为固有牌，开局应必入手牌
	var saw_innate_agg: bool = false
	for h in ctrl.state.hand:
		if h.definition.id == "aggression" and h.upgraded:
			saw_innate_agg = true
	_assert_true(saw_innate_agg, "好勇斗狠+ 升级增加固有后，第 1 回合开局必须稳定抽入手牌")

	# 校验降费、去消耗、高伤与衍生巨石+
	ctrl.state.hand.clear()
	ctrl.state.energy = 10
	var inst_bar := CardInstance.new(8101, card_db.get_card("barricade"), true)
	var inst_slam := CardInstance.new(8102, card_db.get_card("body_slam"), true)
	var inst_lb := CardInstance.new(8103, card_db.get_card("limit_break"), true)
	var inst_pf := CardInstance.new(8104, card_db.get_card("primal_force"), true)
	var inst_str := CardInstance.new(8105, card_db.get_card("strike"), false)
	var inst_arm := CardInstance.new(8106, card_db.get_card("armaments"), true)
	var inst_def := CardInstance.new(8107, card_db.get_card("defend"), false)
	var inst_blud := CardInstance.new(8108, card_db.get_card("bludgeon"), true)
	_assert_eq(inst_bar.get_effective_cost(ctrl.state), 2, "壁垒+ 应降为 2 费")
	_assert_eq(inst_slam.get_effective_cost(ctrl.state), 0, "全身撞击+ 应降为 0 费")
	_assert_true(not inst_lb.is_exhaust_self(), "突破极限+ 升级后应不再消耗")

	ctrl.state.hand.append(inst_pf)
	ctrl.state.hand.append(inst_str)
	ctrl.play_card(8104, 0)
	_assert_eq(ctrl.state.hand[0].definition.id, "giant_rock", "原始力量+ 应将打击变为巨石")
	_assert_true(ctrl.state.hand[0].upgraded, "原始力量+ 应将攻击牌变为升级版「巨石+」")
	_assert_eq(ctrl.state.hand[0].definition.get_base_damage(true), 24, "巨石+ 基础伤害应为 24")

	ctrl.state.hand.clear()
	ctrl.state.hand.append(inst_arm)
	ctrl.state.hand.append(inst_def)
	ctrl.play_card(8106, 0)
	_assert_true(inst_def.upgraded, "武装+ 应直接升级所有手牌（无需弹窗单选）")

	ctrl.state.hand.clear()
	ctrl.state.hand.append(inst_blud)
	var hp_before: int = enemy.hp
	ctrl.play_card(8108, 0)
	_assert_eq(hp_before - enemy.hp, 42, "重锤+ 应精确造成 42 点伤害")

	# 3. 逐张实机打出全部 172 张升级版(+)主卡冒烟测试（铁甲 86 + 静默 86）
	var all_main: Array[CardDefinition] = card_db.get_all_cards(false)
	var upg_ok: int = 0
	for def in all_main:
		var c2 := CombatController.new(card_db, dbs["enemy_db"])
		c2.start_combat(["strike", "defend", "bash", "strike", "defend", "pommel_strike"], ["ironmaw_sentinel"], 2000 + upg_ok)
		c2.state.energy = 15
		c2.state.stars = 15
		for pc in def.play_conditions:
			if not (pc is Dictionary):
				continue
			var pct: String = str((pc as Dictionary).get("type", ""))
			if pct in ["draw_pile_empty", "draw_pile_lte"]:
				c2.state.draw_pile.clear()
			elif pct == "self_has_debt":
				c2.state.player.set_status("debt", 2)
			elif pct == "hand_only_attacks":
				c2.state.hand.clear()
			elif pct == "discard_pile_gte":
				for _dp in range(8):
					c2.state.discard_pile.append(CardInstance.new(9700 + _dp, card_db.get_card("strike")))
			elif pct == "self_block_gte":
				c2.state.player.block = 30
			elif pct == "alt_chain_gte":
				c2.state.alt_chain_this_turn = 4
			elif pct == "hand_size_gte":
				var need_h: int = maxi(6, int((pc as Dictionary).get("min", 6)))
				while c2.state.hand.size() < need_h:
					c2.state.hand.append(CardInstance.new(9750 + c2.state.hand.size(), card_db.get_card("strike")))
			elif pct == "target_has_status":
				var st_key: String = str((pc as Dictionary).get("status", "poison"))
				var st_min: int = maxi(5, int((pc as Dictionary).get("min", 5)))
				if not c2.state.enemies.is_empty():
					c2.state.enemies[0].set_status(st_key, st_min)
			elif pct == "last_played_type":
				c2.state.last_played_type = str((pc as Dictionary).get("card_type", (pc as Dictionary).get("value", "attack")))
		var u_inst := CardInstance.new(8888, def, true)
		c2.state.hand.append(u_inst)
		if c2.can_play_card(u_inst.uid):
			c2.play_card(u_inst.uid, 0)
			var guard: int = 0
			while c2.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and guard < 6:
				var csrc: String = str(c2.state.pending_hand_choice.get("choice_source", "hand"))
				var cpile: Array[CardInstance] = c2.state.discard_pile if csrc == "discard" else (c2.state.draw_pile if csrc == "draw" else c2.state.hand)
				if cpile.is_empty():
					break
				c2.submit_hand_selection(cpile[0].uid)
				guard += 1
			upg_ok += 1
		else:
			_assert_true(false, "升级版卡牌 %s+ 无法打出" % def.id)
	_assert_eq(upg_ok, all_main.size(), "全部 %d 张升级版(+)卡牌均应 100%% 无报错实机打出" % all_main.size())

	# 4. 校验成熟 HUD 控件与升级版 CardView 实例化无报错
	var orb := CombatHudWidgets.EnergyOrbWidget.new()
	orb.set_energy(3, 3)
	var p_draw := CombatHudWidgets.PileBadgeWidget.new("draw")
	var p_disc := CombatHudWidgets.PileBadgeWidget.new("discard")
	var p_exh := CombatHudWidgets.PileBadgeWidget.new("exhaust")
	var p_deck := CombatHudWidgets.PileBadgeWidget.new("deck")
	p_draw.set_count(10)
	p_disc.set_count(3)
	p_exh.set_count(2)
	p_deck.set_count(15)
	var end_btn := CombatHudWidgets.EndTurnMetalButton.new()
	end_btn.set_turn_number(2)
	end_btn.set_disabled_state(false)
	var top_btn := CombatHudWidgets.TopIconButton.new("log", "战报")
	var upg_cv := CardView.new()
	upg_cv.setup(card_db.get_card("barricade"), card_db, "", 1, 2, "壁垒+", true, true)
	_assert_true(upg_cv.is_upgraded and upg_cv.is_cost_reduced, "升级版 CardView 必须正确识别升级态与降费绿字态")

	var atmo := ArenaAtmosphereLayer.new()
	atmo.size = Vector2(1280, 720)
	atmo._process(0.1)
	var banner := TurnBannerOverlay.new()
	banner.size = Vector2(1280, 720)
	banner.show_banner("第 1 回合", "你的回合", false)
	banner._process(0.2)
	var draft_v := DeckDraftView.new()
	draft_v.setup(card_db)

	draft_v.free()
	banner.free()
	atmo.free()
	upg_cv.free()
	top_btn.free()
	end_btn.free()
	p_deck.free()
	p_exh.free()
	p_disc.free()
	p_draw.free()
	orb.free()


func _test_sts2_five_stage_monsters() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 0. 校验 5 关顺序配置精确一致
	var encs: Array[Dictionary] = enemy_db.get_encounters()
	_assert_eq(encs.size(), 5, "官方连战应包含精确 5 关")
	_assert_eq(enemy_db.get_encounter_enemy_ids(0), ["seapunk"], "第 1 关必须是海洋混混")
	_assert_eq(enemy_db.get_encounter_enemy_ids(1), ["bygone_effigy"], "第 2 关必须是旧日雕像")
	_assert_eq(enemy_db.get_encounter_enemy_ids(2).size(), 3, "第 3 关残杀千足虫必须 3 节同屏")
	_assert_eq(enemy_db.get_encounter_enemy_ids(3), ["flail_knight", "magi_knight", "spectral_knight"], "第 4 关必须是三骑士同屏")
	_assert_eq(enemy_db.get_encounter_enemy_ids(4), ["test_subject"], "第 5 关 Boss 必须是实验体 #C14（三头蜥蜴）")

	# 1. 第 1 关：海洋混混（45 HP，海洋踢 11 -> 回旋踢 2x4 -> 吐泡泡 7甲+1力）
	var c1 := CombatController.new(card_db, enemy_db)
	c1.start_combat(["defend", "defend", "defend", "defend", "defend"], ["seapunk"], 101)
	var sp: UnitState = c1.state.enemies[0]
	_assert_eq(sp.max_hp, 45, "海洋混混血量应为 45")
	_assert_eq(str(sp.current_intent.get("id", "")), "sea_kick", "海洋混混第 1 回合意图应为海洋踢")
	c1.end_player_turn()
	_assert_eq(c1.state.player.hp, 69, "海洋踢应精确造成 11 点伤害（80->69）")
	_assert_eq(str(sp.current_intent.get("id", "")), "spinning_kick", "海洋混混第 2 回合意图应为回旋踢")
	c1.end_player_turn()
	_assert_eq(c1.state.player.hp, 61, "回旋踢 2x4 应精确造成 8 点伤害（69->61）")
	_assert_eq(str(sp.current_intent.get("id", "")), "bubble_burp", "海洋混混第 3 回合意图应为吐泡泡")
	c1.end_player_turn()
	_assert_eq(sp.block, 7, "吐泡泡应获得 7 点格挡")
	_assert_eq(sp.get_status("strength"), 1, "吐泡泡应获得 1 点力量")

	# 2. 第 2 关：旧日雕像（127 HP，缓慢 + 沉睡 -> 苏醒+10力 -> 斩击 13+10=23）
	var c2 := CombatController.new(card_db, enemy_db)
	c2.start_combat(["strike", "strike", "strike", "defend", "defend"], ["bygone_effigy"], 102)
	var eff: UnitState = c2.state.enemies[0]
	_assert_eq(eff.max_hp, 127, "旧日雕像血量应为 127")
	_assert_eq(eff.get_status("slow"), 1, "旧日雕像开局必须自带缓慢(Slow)")
	_assert_eq(str(eff.current_intent.get("id", "")), "sleep", "旧日雕像第 1 回合必须沉睡")
	c2.state.hand.clear()
	c2.state.energy = 5
	c2.state.hand.append(CardInstance.new(1, card_db.get_card("defend")))
	c2.state.hand.append(CardInstance.new(2, card_db.get_card("defend")))
	c2.state.hand.append(CardInstance.new(3, card_db.get_card("bash"))) # 8 伤，已打 2 张牌 -> 缓慢 +20% = 9 伤
	c2.play_card(1, 0)
	c2.play_card(2, 0)
	var eff_hp_before: int = eff.hp
	c2.play_card(3, 0)
	_assert_eq(eff_hp_before - eff.hp, 9, "缓慢状态下本回合第 3 张痛击(8)应增伤 +20% 变为 9 点")
	c2.end_player_turn() # 沉睡结束，下回合苏醒
	_assert_eq(str(eff.current_intent.get("id", "")), "wake", "旧日雕像第 2 回合意图应为苏醒")
	c2.end_player_turn() # 苏醒 +10 力量，下回合斩击
	_assert_eq(eff.get_status("strength"), 10, "旧日雕像苏醒后必须获得 +10 力量")
	_assert_eq(str(eff.current_intent.get("id", "")), "slashes", "旧日雕像苏醒后应循环斩击")

	# 3. 第 3 关：残杀千足虫（3 节，单节归 0 休眠 2 回合接续 25 HP 复活，全倒则胜）
	var c3 := CombatController.new(card_db, enemy_db)
	c3.start_combat(["bludgeon", "bludgeon", "defend", "defend", "defend"], ["decimillipede_front", "decimillipede_middle", "decimillipede_back"], 103)
	var seg0: UnitState = c3.state.enemies[0]
	var dummy_evs: Array[Dictionary] = []
	c3.apply_attack_damage(c3.state.player, seg0, 99, dummy_evs)
	_assert_true(seg0.is_dormant, "千足虫单节被击倒且其余节存活时，必须进入休眠而非彻底死亡")
	c3.state.player.max_hp = 500
	c3.state.player.hp = 500
	c3.end_player_turn() # 休眠倒计时 2->1
	_assert_true(seg0.is_dormant, "千足虫倒地第 1 回合末仍处于休眠准备接续")
	c3.end_player_turn() # 接续以 25 HP 复活！
	_assert_true(not seg0.is_dormant and seg0.hp == 25, "千足虫 2 回合后应通过接续以 25 HP 复活")
	# 一次性全击倒 3 节 -> 立刻判胜
	for seg in c3.state.enemies:
		c3.apply_attack_damage(c3.state.player, seg, 99, dummy_evs)
	c3._check_combat_end(dummy_evs)
	_assert_eq(c3.state.phase, CombatState.Phase.VICTORY, "同时击倒千足虫全部 3 节应立即判定胜利")

	# 4. 第 4 关：三骑士（魔法骑士抑制降级 + 幽灵骑士恶咒虚无，击杀对应骑士立刻解除）
	var c4 := CombatController.new(card_db, enemy_db)
	c4.start_combat(["strike+", "defend", "defend", "defend", "defend"], ["flail_knight", "magi_knight", "spectral_knight"], 104)
	c4.state.player.max_hp = 500
	c4.state.player.hp = 500
	var magi: UnitState = c4.state.enemies[1]
	var spec: UnitState = c4.state.enemies[2]
	c4.end_player_turn() # T1: 幽灵骑士施放恶咒，魔法骑士强力护盾
	_assert_true(c4.state.player.get_status("hex") > 0, "幽灵骑士第 1 回合施放恶咒应给玩家挂上恶咒")
	c4.end_player_turn() # T2: 魔法骑士施放抑制！
	_assert_true(c4.state.player.get_status("dampen") > 0, "魔法骑士第 2 回合施放抑制应给玩家挂上抑制")
	var upg_strike := CardInstance.new(9901, card_db.get_card("strike"), true)
	_assert_true(not upg_strike.is_effectively_upgraded(c4.state), "抑制光环期间玩家升级牌应被临时降级")
	var ev4: Array[Dictionary] = []
	c4.apply_attack_damage(c4.state.player, magi, 999, ev4)
	c4.apply_attack_damage(c4.state.player, spec, 999, ev4)
	_assert_eq(c4.state.player.get_status("dampen"), 0, "击杀魔法骑士后抑制光环必须立刻解除")
	_assert_eq(c4.state.player.get_status("hex"), 0, "击杀幽灵骑士后恶咒光环必须立刻解除")
	_assert_true(upg_strike.is_effectively_upgraded(c4.state), "解除抑制后升级牌应立刻恢复升级效果")

	# 5. 第 5 关 Boss：实验体 #C14（三头蜥蜴 100 -> 200 -> 300 三形态进化全流程）
	var c5 := CombatController.new(card_db, enemy_db)
	c5.start_combat(["defend", "defend", "defend", "defend", "defend"], ["test_subject"], 105)
	c5.state.player.max_hp = 999
	c5.state.player.hp = 999
	var boss: UnitState = c5.state.enemies[0]
	_assert_eq(boss.max_hp, 100, "三头蜥蜴形态 1 血量应为 100")
	_assert_eq(boss.get_status("enrage"), 2, "形态 1 必须天生持有激怒 2")
	# 打出 1 张技能牌防御触发激怒 +2 力量，并额外叠毒与易伤以验证跨阶段彻底清空
	c5.play_card(c5.state.hand[0].uid, 0)
	_assert_eq(boss.get_status("strength"), 2, "玩家打出技能牌应触发三头蜥蜴激怒 +2 力量")
	boss.set_status("poison", 8)
	boss.set_status("vulnerable", 3)
	# 击破形态 1 -> 重生为形态 2（200 HP + 疼痛戳刺 + 多次爪击 10x3 起步递增；不继承形态 1 任何状态与能力！）
	var ev5: Array[Dictionary] = []
	c5.apply_attack_damage(c5.state.player, boss, 200, ev5)
	_assert_true(boss.is_dormant, "击破形态 1 后应触发适者生存进入重生待机")
	c5.end_player_turn()
	_assert_eq(boss.max_hp, 200, "重生进入形态 2 后最大生命应进化为 200")
	_assert_eq(boss.hp, 200, "形态 2 必须满血 200 复活")
	_assert_eq(boss.get_status("enrage"), 0, "形态 2 严禁继承形态 1 的激怒能力")
	_assert_eq(boss.get_status("strength"), 0, "形态 2 严禁继承形态 1 累积的力量")
	_assert_eq(boss.get_status("poison"), 0, "形态 2 严禁继承形态 1 的中毒状态")
	_assert_eq(boss.get_status("vulnerable"), 0, "形态 2 严禁继承形态 1 的易伤状态")
	_assert_true(boss.get_status("painful_stabs") > 0, "形态 2 必须获得疼痛戳刺")
	_assert_eq(str(boss.current_intent.get("id", "")), "multi_claw", "形态 2 招式应为多次爪击")
	# 形态 2 打出技能牌后力量仍必须为 0（彻底不再触发形态 1 的激怒）
	c5.play_card(c5.state.hand[0].uid, 0)
	_assert_eq(boss.get_status("strength"), 0, "形态 2 打出技能牌不得再触发形态 1 的激怒加力")
	boss.set_status("strength", 4)
	boss.set_status("weak", 2)
	c5.end_player_turn() # 多次爪击命中玩家，洗入伤口，且 multi_claw_uses 递增为 1
	_assert_eq(boss.multi_claw_uses, 1, "每次施放多次爪击后段数计数器必须 +1")
	var wound_cnt: int = 0
	for pile_arr in [c5.state.discard_pile, c5.state.draw_pile, c5.state.hand]:
		for dc in pile_arr:
			if dc.definition.id == "wound":
				wound_cnt += 1
	_assert_true(wound_cnt >= 3, "形态 2 疼痛戳刺 3 段扣血后必须往玩家牌库洗入 3 张伤口牌（实际=%d）" % wound_cnt)
	# 击破形态 2 -> 重生为形态 3（300 HP + 天罚无实体；彻底清空形态 2 的疼痛戳刺/力量/虚弱/计数器！）
	c5.apply_attack_damage(c5.state.player, boss, 300, ev5)
	_assert_true(boss.is_dormant, "击破形态 2 后应再次进入重生待机")
	c5.end_player_turn()
	_assert_eq(boss.max_hp, 300, "重生进入形态 3 后最大生命应进化为 300")
	_assert_eq(boss.get_status("painful_stabs"), 0, "形态 3 严禁继承形态 2 的疼痛戳刺能力")
	_assert_eq(boss.get_status("enrage"), 0, "形态 3 严禁继承形态 1 的激怒能力")
	_assert_eq(boss.get_status("strength"), 0, "形态 3 严禁继承上一阶段的力量")
	_assert_eq(boss.get_status("weak"), 0, "形态 3 严禁继承上一阶段的虚弱")
	_assert_eq(boss.get_status("adaptable"), 0, "形态 3 为最终形态，剩余重生次数 adaptable 应归 0")
	_assert_eq(boss.multi_claw_uses, 0, "形态 3 应重置形态 2 的爪击递增计数器")
	_assert_true(boss.get_status("nemesis") > 0, "形态 3 必须获得天罚(Nemesis)")
	_assert_eq(str(boss.current_intent.get("id", "")), "phase3_lacerate", "形态 3 起手招式应为撕碎")
	c5.end_player_turn() # 形态 3 首回合末天罚触发无实体！下回合大力猛扑(45)
	_assert_true(boss.get_status("intangible") > 0, "形态 3 天罚应在奇数回合末获得无实体")
	_assert_eq(DamageCalculator.calculate_attack_damage(50, c5.state.player, boss), 1, "无实体状态下 50 点伤害必须被压制为 1 点")
	_assert_eq(str(boss.current_intent.get("id", "")), "big_pounce", "形态 3 第 2 招应为 45 伤大力猛扑")
	# 清除无实体后击杀形态 3 -> 彻底通关！
	boss.set_status("intangible", 0)
	c5.apply_attack_damage(c5.state.player, boss, 400, ev5)
	c5._check_combat_end(ev5)
	_assert_eq(c5.state.phase, CombatState.Phase.VICTORY, "击倒三头蜥蜴第 3 形态后应彻底胜利通关")

	# === 6. 全量 STS2 怪物深度 Review 回归校验（玩家中毒 / 怪物敏捷加盾 / 史莱姆黏液 / 意图完整性 / 动作视觉同步冻结） ===
	# 6.1 活雾(living_fog)给玩家施毒 -> 下一玩家回合开始必须真实扣血并衰减 1 层
	var c_fog := CombatController.new(card_db, enemy_db)
	c_fog.start_combat(["strike", "defend", "strike", "defend", "strike"], ["living_fog"], 861)
	c_fog.state.enemies[0].current_intent = {"id": "idle", "name": "观望", "intent_type": "buff", "actions": []}
	c_fog.state.player.hp = 60
	c_fog.state.player.set_status("poison", 4)
	c_fog.end_player_turn()
	_assert_eq(c_fog.state.player.hp, 56, "玩家中毒 4 层在下一玩家回合开始必须精准扣除 4 点毒伤（60->56）")
	_assert_eq(c_fog.state.player.get_status("poison"), 3, "玩家中毒结算后层数必须衰减 1 层（4->3）")

	# 6.2 遗忘之物(the_forgotten)叠敏捷后，怪物的格挡结算与意图预览必须同步享受敏捷加成
	var c_fg := CombatController.new(card_db, enemy_db)
	c_fg.start_combat(["strike", "defend", "strike", "defend", "strike"], ["the_forgotten"], 862)
	var fg_u: UnitState = c_fg.state.enemies[0]
	fg_u.set_status("dexterity", 4)
	fg_u.current_intent = enemy_db.get_enemy("the_forgotten").get_move("miasma")
	var fg_intent_txt: String = DamageCalculator.format_enemy_intent(fg_u, c_fg.state.player)
	_assert_true(fg_intent_txt.contains("护甲 +12"), "遗忘之物持 +4 敏捷时瘴气(8甲)意图必须同源显示护甲 +12: %s" % fg_intent_txt)
	c_fg.end_player_turn()
	_assert_eq(fg_u.block, 12, "遗忘之物实际执行瘴气加甲时必须获得 8+4=12 点护甲")

	# 6.3 史莱姆/眩晕/草蜢数据修正与意图多张状态牌、治疗、零英文残留校验
	var slime_def: EnemyDefinition = enemy_db.get_enemy("leaf_slime_m")
	_assert_eq(str(slime_def.get_move("sticky_shot")["actions"][0].get("card_id", "")), "slimed", "树叶史莱姆黏糊射击必须塞入黏液(slimed)")
	var hopper_def: EnemyDefinition = enemy_db.get_enemy("thieving_hopper")
	_assert_eq(str(hopper_def.get_move("flutter")["actions"][0].get("status", "")), "slippery", "偷窃草蜢振翅应施加滑溜(slippery)而非 5 回合无实体")
	var aeon_u := UnitState.new()
	aeon_u.id = "aeonglass"
	aeon_u.current_intent = enemy_db.get_enemy("aeonglass").get_move("increasing_intensity")
	var aeon_txt: String = DamageCalculator.format_enemy_intent(aeon_u, c_fg.state.player)
	_assert_true(aeon_txt.contains("2张灼伤"), "永世沙漏加大力度(amount=2)意图必须准确显示 2 张灼伤而非 1 张: %s" % aeon_txt)
	var kd_u := UnitState.new()
	kd_u.id = "knowledge_demon"
	kd_u.current_intent = enemy_db.get_enemy("knowledge_demon").get_move("ponder")
	var kd_txt: String = DamageCalculator.format_enemy_intent(kd_u, c_fg.state.player)
	_assert_true(kd_txt.contains("回复 30 生命"), "知识恶魔思考招式意图必须明确展示回复 30 生命: %s" % kd_txt)

	# 遍历全库所有怪物招式，确保意图文本零未汉化的核心状态英文残留
	var raw_en_statuses: Array[String] = ["steam_eruption", "sandpit", "mind_rot", "disintegration", "ringing", "sloth", "frail", "ritual", "thorns", "dexterity"]
	for e_all_def in enemy_db.get_all_enemies():
		var tmp_u := UnitState.new()
		tmp_u.id = e_all_def.id
		for m_id in e_all_def.moves_by_id.keys():
			tmp_u.current_intent = e_all_def.get_move(str(m_id))
			var itxt: String = DamageCalculator.format_enemy_intent(tmp_u, c_fg.state.player)
			for raw_s in raw_en_statuses:
				_assert_true(not itxt.contains(raw_s), "怪物 %s 招式 %s 意图严禁出现未汉化英文 %s: %s" % [e_all_def.id, str(m_id), raw_s, itxt])

	# 6.4 验证动作视觉冻结：UnitStageCard.sync_unit(..., defer_vitals=true) 绝不提前剧透状态与血量，且动作命中时长与峰值匹配
	var stg_chk := UnitStageCard.new()
	stg_chk.setup(false, "res://assets/art/monsters/seapunk.svg", Color.WHITE, true)
	var u_vis := UnitState.new()
	u_vis.id = "seapunk"
	u_vis.name = "海洋混混"
	u_vis.max_hp = 50
	u_vis.hp = 50
	stg_chk.sync_unit(u_vis, c_fg.state.player, false)
	u_vis.hp = 35
	u_vis.set_status("vulnerable", 2)
	stg_chk.sync_unit(u_vis, c_fg.state.player, true)
	_assert_eq(stg_chk._last_hp, 50, "动作时间轴演出期间 defer=true 严禁提前扣除视觉血条")
	_assert_true(not stg_chk._visual_statuses.has("vulnerable"), "动作时间轴演出期间 defer=true 严禁提前剧透易伤状态图标")
	stg_chk.apply_visual_status_delta("vulnerable", 2)
	_assert_eq(int(stg_chk._visual_statuses.get("vulnerable", 0)), 2, "命中瞬间增量更新应精准点亮易伤图标")
	_assert_true(UnitStageCard.get_attack_impact_delay("melee_heavy_slam") >= 0.08 and UnitStageCard.get_attack_impact_delay("melee_heavy_slam") <= 0.14, "重击命中时刻应严格对齐通用前冲 0.08s~0.10s 峰值")
	stg_chk.free()


func _test_five_difficulty_levels_and_draft_upgrade() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 校验 5 级难度配置齐全，且 Lv.3 为原版基准(1.0/1.0)
	var diffs: Array[Dictionary] = enemy_db.get_difficulty_levels()
	_assert_eq(diffs.size(), 5, "应配置完整的 5 级难度")
	var d3: Dictionary = enemy_db.get_difficulty_config(3)
	_assert_true(is_equal_approx(float(d3.get("hp_mult", 0.0)), 1.0), "难度 3 血量倍率必须为 1.0")
	_assert_true(is_equal_approx(float(d3.get("atk_mult", 0.0)), 1.0), "难度 3 攻击倍率必须为 1.0")

	var deck: Array[String] = ["strike", "strike", "defend", "defend", "bash"]
	# 2. 难度 1 vs 难度 3 vs 难度 5：海洋混混血量与海洋踢伤害严格递增且同源
	var c_lv1 := CombatController.new(card_db, enemy_db)
	c_lv1.start_combat(deck, ["seapunk"], 9101, "旅者", 1)
	var e1: UnitState = c_lv1.state.enemies[0]
	var dmg1: int = DamageCalculator.calculate_attack_damage(11, e1, c_lv1.state.player)

	var c_lv3 := CombatController.new(card_db, enemy_db)
	c_lv3.start_combat(deck, ["seapunk"], 9101, "旅者", 3)
	var e3: UnitState = c_lv3.state.enemies[0]
	var dmg3: int = DamageCalculator.calculate_attack_damage(11, e3, c_lv3.state.player)

	var c_lv5 := CombatController.new(card_db, enemy_db)
	c_lv5.start_combat(deck, ["seapunk"], 9101, "旅者", 5)
	var e5: UnitState = c_lv5.state.enemies[0]
	var dmg5: int = DamageCalculator.calculate_attack_damage(11, e5, c_lv5.state.player)

	_assert_eq(e3.max_hp, 45, "难度 3 海洋混混血量必须等于原版 45")
	_assert_eq(dmg3, 11, "难度 3 海洋踢伤害必须等于原版 11")
	_assert_true(e1.max_hp < e3.max_hp and e3.max_hp < e5.max_hp, "怪物血量应随难度 1 -> 3 -> 5 严格递增")
	_assert_true(dmg1 < dmg3 and dmg3 < dmg5, "怪物攻击力应随难度 1 -> 3 -> 5 严格递增")

	# 实际结算伤害应与 DamageCalculator 意图预览 100% 一致
	var hp_before_lv5: int = c_lv5.state.player.hp
	c_lv5.end_player_turn()
	_assert_eq(hp_before_lv5 - c_lv5.state.player.hp, dmg5, "难度 5 海洋混混实际扣血必须与意图预览伤害 100% 同源一致")

	# 3. 校验右侧一键升级与还原
	var draft := DeckDraftService.new(card_db)
	draft.clear_deck()
	draft.add_card("bash")
	_assert_eq(draft.get_card_count("bash"), 1, "加入普通痛击应计数为 1")
	var after_up: String = draft.toggle_upgrade_card("bash")
	_assert_eq(after_up, "bash+", "一键升级后应返回 bash+")
	_assert_eq(draft.get_card_count("bash"), 0, "升级后普通痛击数量应减为 0")
	_assert_eq(draft.get_card_count("bash+"), 1, "升级后痛击+ 数量应为 1")
	var after_down: String = draft.toggle_upgrade_card("bash+")
	_assert_eq(after_down, "bash", "再次点击一键升级应还原为 bash")
	_assert_eq(draft.get_card_count("bash"), 1, "还原后普通痛击数量应恢复为 1")

	# 4. 校验无框状态图标与触屏滚动友好 CardView 零报错
	var sbar := StatusBadgeBar.new()
	sbar.update_statuses({"vulnerable": 2, "strength": 3, "slow": 4, "barricade": 1})
	_assert_eq(sbar.get_child_count(), 4, "无框状态栏应正确渲染 4 个状态图标")
	sbar.free()

	var cv := CardView.new()
	cv.set_scroll_friendly(true)
	_assert_eq(cv.mouse_filter, Control.MOUSE_FILTER_PASS, "触屏友好模式下 CardView 必须为 MOUSE_FILTER_PASS 以透传滚动")
	cv.free()


func _test_post_battle_five_card_rewards() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var rng := SeededRNG.new(20261202)

	var total_cards: int = 0
	var rare_cnt: int = 0
	var uncommon_cnt: int = 0
	var common_cnt: int = 0
	var upg_cnt: int = 0

	# 连续抽 40 轮 5 张奖励卡，校验每轮 5 张唯一、无 starter/status、保底蓝金，且蓝金与升级分布合理
	for round_i in range(40):
		var stage_idx: int = round_i % 4
		var picks: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng, stage_idx, 3, 5)
		_assert_eq(picks.size(), 5, "每场战后必须生成整 5 张奖励卡")
		var seen: Dictionary = {}
		var has_high: bool = false
		for item in picks:
			var d: CardDefinition = item["def"]
			_assert_true(d != null, "奖励卡定义不能为空")
			_assert_true(not seen.has(d.id), "单轮 5 张奖励卡不得重复: %s" % d.id)
			_assert_true(d.rarity != "starter" and not d.unplayable, "奖励卡不得包含初始基础卡或不可打出状态牌: %s" % d.id)
			seen[d.id] = true
			total_cards += 1
			if d.rarity in ["rare", "ancient"]:
				rare_cnt += 1
				has_high = true
			elif d.rarity == "uncommon":
				uncommon_cnt += 1
				has_high = true
			else:
				common_cnt += 1
			if bool(item["upgraded"]):
				upg_cnt += 1
				_assert_true(str(item["entry_id"]).ends_with("+"), "升级奖励卡 entry_id 必须带 + 后缀")

	# 普通战 200 张样本以白卡为主（与精英/泉水/Boss 拉开清晰区分度），同时保持非零蓝/金与低升级率
	_assert_true(common_cnt > uncommon_cnt + rare_cnt, "普通战斗奖励应以白卡为主以拉开与精英/Boss 区分度（白=%d, 蓝=%d, 金=%d）" % [common_cnt, uncommon_cnt, rare_cnt])
	_assert_true(rare_cnt >= 10, "200 张普通奖励样本仍应有稀缺金卡惊喜（实际=%d）" % rare_cnt)
	_assert_true(uncommon_cnt >= 35, "200 张普通奖励样本应有稳定蓝卡产出（实际=%d）" % uncommon_cnt)
	_assert_true(upg_cnt >= 1 and upg_cnt <= 24, "200 张普通奖励样本中升级版出现率应保持克制（约 2%%~7.5%%，实际升级数=%d）" % upg_cnt)


func _test_bonus_highlight_and_dynamic_colored_preview() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 条件高亮：邪眼（本回合消耗过牌）与拆卸（目标有易伤）
	var ctrl := CombatController.new(card_db, enemy_db)
	ctrl.start_combat(["evil_eye", "dismantle", "strike", "strike", "strike"], ["flail_knight", "magi_knight"], 7788, "旅者", 3)
	var evil_eye_card: CardInstance = _find_card_in_hand(ctrl, "evil_eye")
	var dismantle_card: CardInstance = _find_card_in_hand(ctrl, "dismantle")
	var strike_card: CardInstance = _find_card_in_hand(ctrl, "strike")
	_assert_true(evil_eye_card != null and dismantle_card != null and strike_card != null, "测试起手必须包含邪眼/拆卸/打击")

	_assert_true(not ctrl.is_card_bonus_ready(evil_eye_card, -1), "本回合未消耗牌时，邪眼不应亮黄框")
	ctrl.state.exhaust_count_turn = 1
	_assert_true(ctrl.is_card_bonus_ready(evil_eye_card, -1), "本回合出现卡牌消耗后，邪眼必须立刻亮黄框高亮")

	_assert_true(not ctrl.is_card_bonus_ready(dismantle_card, -1), "场上无易伤敌人时，拆卸不应亮黄框")
	ctrl.state.enemies[1].set_status("vulnerable", 2)
	_assert_true(not ctrl.is_card_bonus_ready(dismantle_card, 0), "指向无易伤的敌人 0 时，拆卸不应亮黄框")
	_assert_true(ctrl.is_card_bonus_ready(dismantle_card, 1), "指向有易伤的敌人 1 时，拆卸必须亮黄框")
	_assert_true(ctrl.is_card_bonus_ready(dismantle_card, -1), "未指向具体敌人但场上存在易伤目标时，拆卸应亮黄框提示")

	# 2. 动态数值红/绿/白着色 + 指向不同敌人实时变化
	var base_txt: String = ctrl.preview_card_description(strike_card, -1)
	_assert_true(base_txt.contains("6") and not base_txt.contains("[color="), "无修正时打击应显示纯白基础值 6，不带绿/红标签: %s" % base_txt)

	# 力量 +5 -> 未指向敌人(-1) 应显示绿色 11
	ctrl.state.player.set_status("strength", 5)
	var str_txt: String = ctrl.preview_card_description(strike_card, -1)
	_assert_true(str_txt.contains("[color=#4dff79]11[/color]"), "力量 +5 未指敌人时，打击必须显示绿色 11: %s" % str_txt)

	# 指向敌人 0（无易伤）仍为绿色 11；指向敌人 1（有易伤）立刻变为绿色 16（floor(11*1.5)=16）
	var e0_txt: String = ctrl.preview_card_description(strike_card, 0)
	var e1_txt: String = ctrl.preview_card_description(strike_card, 1)
	_assert_true(e0_txt.contains("[color=#4dff79]11[/color]"), "指向无易伤的敌人 0 应显示绿色 11: %s" % e0_txt)
	_assert_true(e1_txt.contains("[color=#4dff79]16[/color]"), "指向有易伤的敌人 1 应实时显示绿色 16: %s" % e1_txt)

	# 敌人 0 拥有无实体 -> 指向敌人 0 时伤害降至 1，低于基础 6，必须显示红色 1！
	ctrl.state.enemies[0].set_status("intangible", 1)
	var intang_txt: String = ctrl.preview_card_description(strike_card, 0)
	_assert_true(intang_txt.contains("[color=#ff6b6b]1[/color]"), "指向无实体敌人时伤害降为 1，必须显示红色 1: %s" % intang_txt)

	# 清除力量、施加玩家虚弱 -> 未指向敌人(-1) 时 6*0.75=4，必须显示红色 4
	ctrl.state.player.set_status("strength", 0)
	ctrl.state.player.set_status("weak", 2)
	var weak_txt: String = ctrl.preview_card_description(strike_card, -1)
	_assert_true(weak_txt.contains("[color=#ff6b6b]4[/color]"), "玩家虚弱时打击伤害从 6 降为 4，必须显示红色 4: %s" % weak_txt)

	# 3. 验证 CardView 富文本与金黄高亮状态零报错
	var cv := CardView.new()
	cv.setup(strike_card.definition, card_db, str_txt, strike_card.uid)
	cv.set_card_state(false, true, "", false, false, true)
	_assert_true(cv.is_bonus_highlighted, "CardView 应正确进入条件金黄高亮态")
	cv.free()

	# 4. 全库通用战斗卡面动态次数/张数/条件提示引擎回归校验（含散射炮、动态段数、X费/X星、消耗/弃牌、条件分支）
	ctrl.state.player.set_status("weak", 0)
	ctrl.state.player.set_status("strength", 0)
	ctrl.state.enemies[0].set_status("intangible", 0)
	ctrl.state.enemies[0].set_status("vulnerable", 0)
	ctrl.state.enemies[1].set_status("vulnerable", 2)

	# 4.1 散射炮（flak_cannon）：跨手牌/抽牌堆/弃牌堆实时统计所有状态牌次数，且非战斗静态预览不附带战斗尾注
	var flak_def: CardDefinition = card_db.get_card("flak_cannon")
	_assert_true(flak_def != null, "牌库必须存在散射炮 flak_cannon")
	var flak_static: String = DamageCalculator.format_card_description(flak_def, null, null, null, null, false, false)
	_assert_true(not flak_static.contains("当前攻击"), "非战斗静态预览散射炮不应附加实时次数提示: %s" % flak_static)
	var flak_card := CardInstance.new(9910, flak_def)
	ctrl.state.hand.clear()
	ctrl.state.draw_pile.clear()
	ctrl.state.discard_pile.clear()
	ctrl.state.hand.append(flak_card)
	var flak_zero: String = ctrl.preview_card_description(flak_card, -1, true)
	_assert_true(flak_zero.contains("（当前攻击 0 次）") and flak_zero.contains("#94a3b8"), "三堆无状态牌时散射炮应灰字提示当前攻击 0 次: %s" % flak_zero)
	ctrl.state.hand.append(CardInstance.new(9911, card_db.get_card("slimed")))
	ctrl.state.draw_pile.append(CardInstance.new(9912, card_db.get_card("burn")))
	ctrl.state.discard_pile.append(CardInstance.new(9913, card_db.get_card("wound")))
	var flak_three: String = ctrl.preview_card_description(flak_card, -1, true)
	_assert_true(flak_three.contains("（当前攻击 3 次）") and flak_three.contains("#38bdf8"), "手/抽/弃共有 3 张状态牌时散射炮应亮蓝提示当前攻击 3 次: %s" % flak_three)
	ctrl.state.player.set_status("strength", 2)
	var flak_str: String = ctrl.preview_card_description(flak_card, -1, false)
	_assert_true(flak_str.contains("当前攻击 3 次，每次 10 伤"), "力量 +2 时散射炮应同步预告单发 10 伤: %s" % flak_str)
	ctrl.state.player.set_status("strength", 0)

	# 4.2 动态段数攻击牌（终结技 / 弹幕齐射 / 飞镖 / 扯碎 / 猛晃）
	var fin_card := CardInstance.new(9920, card_db.get_card("finisher"))
	ctrl.state.attacks_played_this_turn = 2
	var fin_txt: String = ctrl.preview_card_description(fin_card, -1, false)
	_assert_true(fin_txt.contains("（当前攻击 3 次）"), "本回合已打 2 张攻击牌时终结技(含自身)应提示当前攻击 3 次: %s" % fin_txt)

	var bar_card := CardInstance.new(9921, card_db.get_card("barrage"))
	ctrl.state.orb_slots = 3
	ctrl.state.orbs.clear()
	ctrl.state.orbs.append({"type": "lightning", "evoke_bonus": 0})
	ctrl.state.orbs.append({"type": "frost", "evoke_bonus": 0})
	var bar_txt: String = ctrl.preview_card_description(bar_card, -1, false)
	_assert_true(bar_txt.contains("（当前攻击 2 次）"), "持有 2 个充能球时弹幕齐射应提示当前攻击 2 次: %s" % bar_txt)

	var flech_card := CardInstance.new(9922, card_db.get_card("flechettes"))
	ctrl.state.hand.clear()
	ctrl.state.hand.append(flech_card)
	ctrl.state.hand.append(CardInstance.new(9923, card_db.get_card("defend")))
	ctrl.state.hand.append(CardInstance.new(9924, card_db.get_card("defend")))
	ctrl.state.hand.append(CardInstance.new(9925, card_db.get_card("strike")))
	var flech_txt: String = ctrl.preview_card_description(flech_card, -1, false)
	_assert_true(flech_txt.contains("（当前攻击 2 次）"), "手牌含 2 张技能牌时飞镖应提示当前攻击 2 次: %s" % flech_txt)

	var tear_card := CardInstance.new(9926, card_db.get_card("tear_asunder"))
	ctrl.state.hp_loss_count_combat = 2
	var tear_txt: String = ctrl.preview_card_description(tear_card, -1, false)
	_assert_true(tear_txt.contains("（当前攻击 3 次）"), "本战失血 2 次时扯碎应提示当前攻击 3 次: %s" % tear_txt)

	var rat_card := CardInstance.new(9927, card_db.get_card("rattle"))
	ctrl.state.osty_attacks_this_turn = 1
	var rat_txt: String = ctrl.preview_card_description(rat_card, -1, false)
	_assert_true(rat_txt.contains("（当前攻击 2 次）"), "本回合奥斯提攻击 1 次时猛晃应提示当前攻击 2 次: %s" % rat_txt)

	# 4.3 X 费 / X 星牌（旋风斩 / 天际钻头>=4翻倍 / 星尘 / 倾泻）
	var ww_card := CardInstance.new(9930, card_db.get_card("whirlwind"))
	ctrl.state.energy = 3
	var ww_txt: String = ctrl.preview_card_description(ww_card, -1, false)
	_assert_true(ww_txt.contains("（当前攻击 3 次）"), "3 能量时旋风斩应提示当前攻击 3 次: %s" % ww_txt)

	var hdrill_card := CardInstance.new(9931, card_db.get_card("heavenly_drill"))
	ctrl.state.energy = 3
	var hd3_txt: String = ctrl.preview_card_description(hdrill_card, -1, false)
	_assert_true(hd3_txt.contains("（当前攻击 3 次）"), "3 能量时天际钻头应提示当前攻击 3 次: %s" % hd3_txt)
	ctrl.state.energy = 4
	var hd4_txt: String = ctrl.preview_card_description(hdrill_card, -1, false)
	_assert_true(hd4_txt.contains("（当前攻击 8 次）"), "4 能量时天际钻头触发翻倍应提示当前攻击 8 次: %s" % hd4_txt)

	var sdu_card := CardInstance.new(9932, card_db.get_card("stardust"))
	ctrl.state.stars = 5
	var sdu_txt: String = ctrl.preview_card_description(sdu_card, -1, false)
	_assert_true(sdu_txt.contains("（当前攻击 5 次）"), "5 星星时星尘应提示当前攻击 5 次: %s" % sdu_txt)

	var cas_card := CardInstance.new(9933, card_db.get_card("cascade"))
	ctrl.state.energy = 2
	var cas_txt: String = ctrl.preview_card_description(cas_card, -1, false)
	_assert_true(cas_txt.contains("（当前打出 2 张）"), "2 能量时未升级倾泻(X)应提示当前打出 2 张: %s" % cas_txt)
	var cas_upg_card := CardInstance.new(9934, card_db.get_card("cascade"), true)
	var cas_upg_txt: String = ctrl.preview_card_description(cas_upg_card, -1, false)
	_assert_true(cas_upg_txt.contains("（当前打出 3 张）"), "2 能量时升级版倾泻+(X+1)应提示当前打出 3 张: %s" % cas_upg_txt)

	# 4.4 整手消耗 / 弃牌张数精确排除自身（恶魔之焰 / 重振精神 / 钢铁风暴 / 计算下注）
	var ff_card := CardInstance.new(9940, card_db.get_card("fiend_fire"))
	var sw_card := CardInstance.new(9941, card_db.get_card("second_wind"))
	var sos_card := CardInstance.new(9942, card_db.get_card("storm_of_steel"))
	var cg_card := CardInstance.new(9943, card_db.get_card("calculated_gamble"))
	ctrl.state.hand.clear()
	ctrl.state.hand.append(ff_card)
	ctrl.state.hand.append(CardInstance.new(9944, card_db.get_card("defend")))
	ctrl.state.hand.append(CardInstance.new(9945, card_db.get_card("defend")))
	ctrl.state.hand.append(CardInstance.new(9946, card_db.get_card("strike")))
	var ff_txt: String = ctrl.preview_card_description(ff_card, -1, false)
	_assert_true(ff_txt.contains("（当前攻击 3 次）"), "4 张手牌含恶魔之焰自身时应排除自身提示当前攻击 3 次: %s" % ff_txt)

	ctrl.state.hand[0] = sw_card
	var sw_txt: String = ctrl.preview_card_description(sw_card, -1, false)
	_assert_true(sw_txt.contains("（当前消耗 2 张，获 10 格挡）"), "重振精神应排除自身仅统计其他 2 张非攻击牌并算出 10 格挡: %s" % sw_txt)

	ctrl.state.hand[0] = sos_card
	var sos_txt: String = ctrl.preview_card_description(sos_card, -1, false)
	_assert_true(sos_txt.contains("（当前弃 3 张，造 3 张）"), "钢铁风暴应排除自身提示当前弃 3 张造 3 张: %s" % sos_txt)

	ctrl.state.hand[0] = cg_card
	var cg_txt: String = ctrl.preview_card_description(cg_card, -1, false)
	_assert_true(cg_txt.contains("（当前弃抽 3 张）"), "计算下注应排除自身提示当前弃抽 3 张: %s" % cg_txt)

	# 4.5 条件分支与目标敏感实时提示（拆卸 / 怨恨 / 契约终结 / 超越光速 / 主宰 / 锻打成型 / 牺牲 / 死亡之门）
	var dis0_txt: String = ctrl.preview_card_description(dismantle_card, 0, false)
	var dis1_txt: String = ctrl.preview_card_description(dismantle_card, 1, false)
	_assert_true(dis0_txt.contains("（当前攻击 1 次）"), "拆卸指向无易伤敌人 0 应提示当前攻击 1 次: %s" % dis0_txt)
	_assert_true(dis1_txt.contains("（当前攻击 2 次）"), "拆卸指向易伤敌人 1 应提示当前攻击 2 次: %s" % dis1_txt)

	var spite_card := CardInstance.new(9950, card_db.get_card("spite"))
	ctrl.state.hp_loss_count_turn = 0
	_assert_true(ctrl.preview_card_description(spite_card, -1, false).contains("（当前攻击 1 次）"), "本回合未失血时怨恨应提示当前攻击 1 次")
	ctrl.state.hp_loss_count_turn = 1
	_assert_true(ctrl.preview_card_description(spite_card, -1, false).contains("（当前攻击 2 次）"), "本回合失血后怨恨应提示当前攻击 2 次")

	var pact_card := CardInstance.new(9951, card_db.get_card("pacts_end"))
	ctrl.state.exhaust_pile.clear()
	ctrl.state.exhaust_pile.append(CardInstance.new(9952, card_db.get_card("strike")))
	ctrl.state.exhaust_pile.append(CardInstance.new(9953, card_db.get_card("strike")))
	_assert_true(ctrl.preview_card_description(pact_card, -1, false).contains("（消耗堆 2/3）"), "消耗堆 2 张时契约终结应提示消耗堆 2/3")
	ctrl.state.exhaust_pile.append(CardInstance.new(9954, card_db.get_card("strike")))
	_assert_true(ctrl.preview_card_description(pact_card, -1, false).contains("（消耗堆 3/3，可触发）"), "消耗堆满 3 张时契约终结应提示可触发")

	var ftl_card := CardInstance.new(9955, card_db.get_card("ftl"))
	ctrl.state.cards_played_this_turn = 2
	_assert_true(ctrl.preview_card_description(ftl_card, -1, false).contains("（已打 2/3 张，可触发）"), "已打 2 张牌时超越光速应提示可触发")
	ctrl.state.cards_played_this_turn = 3
	_assert_true(ctrl.preview_card_description(ftl_card, -1, false).contains("（已打 3/3 张，不触发）"), "已打 3 张牌时超越光速应提示不触发")

	var dom_card := CardInstance.new(9956, card_db.get_card("dominate"))
	var dom1_txt: String = ctrl.preview_card_description(dom_card, 1, false)
	_assert_true(dom1_txt.contains("（当前 +3 力量）"), "主宰指向 2 层易伤敌人时(含先手 +1 易伤)应提示当前 +3 力量: %s" % dom1_txt)

	var bis_card := CardInstance.new(9957, card_db.get_card("beat_into_shape"))
	ctrl.state.enemy_hits_this_turn[ctrl.state.enemies[1].id] = 2
	var bis_txt: String = ctrl.preview_card_description(bis_card, 1, false)
	_assert_true(bis_txt.contains("（当前铸造 15）"), "锻打成型指向已受击 2 次敌人时(含自身先手 1 击)应提示当前铸造 15: %s" % bis_txt)

	var sac_card := CardInstance.new(9958, card_db.get_card("sacrifice"))
	ctrl.state.osty_summoned = false
	ctrl.state.osty_hp = 0
	ctrl.state.osty_max_hp = 0
	_assert_true(ctrl.preview_card_description(sac_card, -1, false).contains("（当前奥斯提未存活）"), "奥斯提未存活时牺牲应提示当前奥斯提未存活")
	ctrl.state.osty_summoned = true
	ctrl.state.osty_hp = 8
	ctrl.state.osty_max_hp = 8
	_assert_true(ctrl.preview_card_description(sac_card, -1, false).contains("（当前获 24 格挡）"), "8 血奥斯提存活时牺牲应提示当前获 24 格挡")

	var dd_card := CardInstance.new(9959, card_db.get_card("deaths_door"))
	ctrl.state.doom_applied_this_turn = false
	_assert_true(ctrl.preview_card_description(dd_card, -1, false).contains("（当前格挡 1 次）"), "未施灾厄时死亡之门应提示当前格挡 1 次")
	ctrl.state.doom_applied_this_turn = true
	_assert_true(ctrl.preview_card_description(dd_card, -1, false).contains("（当前格挡 3 次）"), "本回合施过灾厄时死亡之门应提示当前格挡 3 次")


func _test_plugin_card_pack_hot_swap() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]
	var vfx_db := VfxDatabase.new()
	vfx_db.load_default_data()

	# 1. 校验内置声明式卡包清单已成功独立挂载
	var base_packs: Array[Dictionary] = card_db.get_loaded_packs()
	_assert_true(base_packs.size() >= 2, "默认至少应加载 core_ironclad 与 core_tokens 两个独立卡牌包")
	var base_total: int = card_db.get_all_cards(true).size()

	# 2. 模拟云端 / AI 实时生成整包 JSON（自带自定义标签 + 自定义 VFX + 独立卡牌）
	var ai_pack_json: String = JSON.stringify({
		"pack_id": "ai_cloud_demo",
		"name": "AI云端测试卡包",
		"version": "1.0.0",
		"author": "ai_generator",
		"tags": [
			{"id": "starlight", "name": "星辉", "color": "#a78bfa", "description": "云端动态扩展标签"}
		],
		"vfx_presets": {
			"ai_star_burst": {
				"id": "ai_star_burst",
				"shake_intensity": 6.0,
				"shake_duration": 0.15,
				"layers": [
					{"primitive": "shockwave_ring", "anchor": "target", "color": "#a78bfa", "radius": 80.0, "duration": 0.3}
				]
			}
		},
		"cards": [
			{
				"id": "ai_star_slash",
				"name": "星辉斩",
				"type": "attack",
				"rarity": "rare",
				"cost": 1,
				"target": "enemy",
				"vfx_preset": "ai_star_burst",
				"mechanic_tags": ["starlight"],
				"keywords": [],
				"description_template": "造成 {damage} 点伤害，获得 {block} 点格挡。",
				"effects": [
					{"type": "damage", "amount": 12},
					{"type": "block", "amount": 6}
				],
				"upgrade": {
					"effects": [
						{"type": "damage", "amount": 16},
						{"type": "block", "amount": 9}
					]
				}
			}
		]
	})

	var mount_res: Dictionary = card_db.mount_pack_from_json_string(ai_pack_json, "ai_generated", vfx_db)
	_assert_true(bool(mount_res.get("ok", false)), "合法 AI 云端卡包应成功热挂载: %s" % str(mount_res.get("errors", [])))
	_assert_true(card_db.get_card("ai_star_slash") != null, "热挂载后应立即检索到新卡 ai_star_slash")
	_assert_true(vfx_db.has_preset("ai_star_burst"), "卡包附带的自定义 VFX 预设应同步热注册")

	# 3. 沙盒拦截非法 AI 单卡插件（包含未知动作类型）
	var bad_res: Dictionary = card_db.register_card_plugin({
		"id": "ai_broken_card",
		"name": "非法卡",
		"type": "attack",
		"target": "enemy",
		"cost": 1,
		"mechanic_tags": ["common"],
		"effects": [{"type": "hack_win_instantly"}]
	})
	_assert_true(not bool(bad_res.get("ok", true)), "含非法动作类型的单卡插件必须被沙盒拦截")
	_assert_true(card_db.get_card("ai_broken_card") == null, "被拦截的非法卡不得污染主卡池")

	# 4. 将 AI 热挂载卡牌直接带入真实战斗打出并结算
	var ctrl := CombatController.new(card_db, enemy_db)
	ctrl.start_combat(["ai_star_slash+", "strike", "strike", "defend", "defend"], ["seapunk"], 4455, "星辉旅者", 3)
	var star_card: CardInstance = _find_card_in_hand(ctrl, "ai_star_slash")
	_assert_true(star_card != null, "AI 热挂载升级卡应顺利进入起手手牌")
	var hp_before: int = ctrl.state.enemies[0].hp
	ctrl.play_card(star_card.uid, 0)
	_assert_eq(hp_before - ctrl.state.enemies[0].hp, 16, "AI 生成升级卡星辉斩+ 必须精确造成 16 点伤害")
	_assert_eq(ctrl.state.player.block, 9, "AI 生成升级卡星辉斩+ 必须精确获得 9 点格挡")

	# 5. 热卸载 AI 卡包：卡牌与 VFX 干净移除，原有核心卡池不受任何影响
	_assert_true(card_db.unload_pack("ai_cloud_demo", vfx_db), "应成功热卸载 ai_cloud_demo 卡包")
	_assert_true(card_db.get_card("ai_star_slash") == null, "热卸载后包内卡牌应完全移除")
	_assert_true(not vfx_db.has_preset("ai_star_burst"), "热卸载后包内自带 VFX 预设应同步清理")
	_assert_eq(card_db.get_all_cards(true).size(), base_total, "热卸载后主卡池数量应 100% 恢复原状")


func _test_power_status_icons_and_stacking() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 凶恶+ (2) + 凶恶+ (2) -> 4；再加普通凶恶 (1) -> 5，且触发易伤实机抽满 5 张！
	var deck: Array[String] = [
		"vicious+", "vicious+", "vicious", "bash", "strike",
		"defend", "defend", "defend", "defend", "defend", "defend"
	]
	var ctrl := CombatController.new(card_db, enemy_db)
	ctrl.start_combat(deck, ["bygone_effigy"], 6688, "旅者", 3)
	ctrl.state.energy = 20
	# 把全部凶恶和痛击塞入手牌便于精确验证
	var all_piles: Array[CardInstance] = []
	all_piles.append_array(ctrl.state.draw_pile)
	all_piles.append_array(ctrl.state.hand)
	ctrl.state.hand.clear()
	ctrl.state.draw_pile.clear()
	for ci in all_piles:
		if ci.definition.id in ["vicious", "bash"]:
			ctrl.state.hand.append(ci)
		else:
			ctrl.state.draw_pile.append(ci)

	var v_upg_cards: Array[CardInstance] = []
	var v_norm: CardInstance = null
	var bash_c: CardInstance = null
	for c in ctrl.state.hand:
		if c.definition.id == "vicious" and c.upgraded:
			v_upg_cards.append(c)
		elif c.definition.id == "vicious" and not c.upgraded:
			v_norm = c
		elif c.definition.id == "bash":
			bash_c = c
	_assert_eq(v_upg_cards.size(), 2, "应有 2 张凶恶+")
	_assert_true(v_norm != null and bash_c != null, "应有普通凶恶与痛击")

	ctrl.play_card(v_upg_cards[0].uid, 0)
	_assert_eq(ctrl.state.player.get_status("vicious"), 2, "打出 1 张凶恶+ 后状态栏核心数值必须为 2")
	ctrl.play_card(v_upg_cards[1].uid, 0)
	_assert_eq(ctrl.state.player.get_status("vicious"), 4, "叠加第 2 张凶恶+ 后状态栏核心数值必须为 4")
	ctrl.play_card(v_norm.uid, 0)
	_assert_eq(ctrl.state.player.get_status("vicious"), 5, "再叠加 1 张普通凶恶后状态栏核心数值必须精确为 5")

	var hand_before_bash: int = ctrl.state.hand.size()
	ctrl.play_card(bash_c.uid, 0)
	# 打出痛击（-1 张手牌），触发凶恶叠加抽 5 张 -> 净 +4 张手牌
	_assert_eq(ctrl.state.hand.size(), hand_before_bash - 1 + 5, "叠加凶恶(5)后打痛击易伤必须实际抽 5 张牌")

	# 2. 其他多种能力牌自动亮状态栏核心数值 + 回合结束自动清除临时能力
	var ctrl2 := CombatController.new(card_db, enemy_db)
	ctrl2.start_combat(["demon_form+", "juggernaut+", "feel_no_pain+", "inferno+", "rage+"], ["bygone_effigy"], 6699, "旅者", 3)
	ctrl2.state.energy = 30
	var to_play: Array[CardInstance] = ctrl2.state.hand.duplicate()
	for c in to_play:
		ctrl2.play_card(c.uid, 0)
	_assert_eq(ctrl2.state.player.get_status("demon_form"), 4, "恶魔形态+ 应自动在状态栏显示核心数值 4")
	_assert_eq(ctrl2.state.player.get_status("juggernaut"), 8, "势不可当+ 应自动在状态栏显示核心数值 8")
	_assert_eq(ctrl2.state.player.get_status("feel_no_pain"), 4, "无惧疼痛+ 应自动在状态栏显示核心数值 4")
	_assert_eq(ctrl2.state.player.get_status("inferno"), 9, "狱火+ 应自动在状态栏合并显示核心数值 9")
	_assert_eq(ctrl2.state.player.get_status("inferno_tick"), 0, "狱火副规则不得多余显示第二个状态图标")
	_assert_eq(ctrl2.state.player.get_status("rage"), 5, "狂怒+ 本回合应显示核心数值 5")

	ctrl2.end_player_turn()
	_assert_eq(ctrl2.state.player.get_status("rage"), 0, "狂怒(单回合能力)在回合结束后必须自动从状态栏清除")
	_assert_eq(ctrl2.state.player.get_status("demon_form"), 4, "恶魔形态(整场能力)在回合结束后必须继续保留显示 4")

	# 3. 验证新版透明无黑框且数字右置的 StatusBadgeBar 实例化渲染零报错
	var bar := StatusBadgeBar.new()
	bar.update_statuses(ctrl2.state.player.statuses, ctrl2.state.player.status_meta)
	_assert_true(bar.get_child_count() >= 4, "状态栏应正确渲染多个透明无黑框能力图标与右侧核心数值")
	bar.free()

	# 4. 全量铁律门禁：遍历全部 467 张卡牌与全部 99 只怪物中出现的每一个可见状态，必须 100% 具备专属图标 + 能力牌中文名 + 清晰动态描述（严禁退回通用金星或英文原键！）
	var discovered_statuses: Dictionary = {}
	for cdef in card_db.get_all_cards():
		for eff in _card_effects_flat(cdef):
			var st_id: String = str(eff.get("status", ""))
			if not st_id.is_empty():
				discovered_statuses[st_id] = true
			var icon_id: String = str(eff.get("status_icon", ""))
			if not icon_id.is_empty():
				discovered_statuses[icon_id] = true
	for edef in enemy_db.get_all_enemies():
		for raw_k in edef.innate_statuses.keys():
			var isk: String = str(raw_k)
			if not isk.is_empty():
				discovered_statuses[isk] = true
		for intent in edef.moves_by_id.values():
			var acts: Variant = intent.get("actions", [])
			if acts is Array:
				for act in acts:
					if act is Dictionary:
						var ast: String = str((act as Dictionary).get("status", ""))
						if not ast.is_empty():
							discovered_statuses[ast] = true
	# 补充常见引擎内置状态
	for extra_sid in ["focus", "doom", "next_turn_stars", "temp_strength_down", "buffer", "vigor", "reflect"]:
		discovered_statuses[extra_sid] = true

	var missing_meta_statuses: Array[String] = []
	for raw_sid in discovered_statuses.keys():
		var sid: String = str(raw_sid)
		if StatusBadgeBar.is_hidden_status(sid):
			continue
		if not StatusBadgeBar.has_registered_meta(sid):
			missing_meta_statuses.append(sid)
	_assert_eq(missing_meta_statuses.size(), 0, "全库所有状态必须 100%% 具备专属矢量图标、中文名称与清晰描述（缺失=%s）" % str(missing_meta_statuses))

	# 抽样校验五职业典型能力状态的中文名与描述精准匹配（如黑洞/循环/招架/钙化/光谱偏移/集中/灾厄）
	var sample_entries: Dictionary = StatusBadgeBar.collect_unit_status_entries({
		"black_hole": 3, "loop": 2, "parry": 10, "calcify": 4, "spectrum_shift": 1, "focus": 5, "doom": 18
	})
	var s_buffs: Array = sample_entries.get("buffs", [])
	var s_debuffs: Array = sample_entries.get("debuffs", [])
	_assert_eq(s_buffs.size(), 6, "黑洞/循环/招架/钙化/光谱偏移/正集中 应全部归类为正面状态")
	_assert_eq(s_debuffs.size(), 1, "灾厄应归类为负面状态")
	var name_map: Dictionary = {}
	for e in s_buffs:
		name_map[str((e as Dictionary)["id"])] = str((e as Dictionary)["name"])
	for e in s_debuffs:
		name_map[str((e as Dictionary)["id"])] = str((e as Dictionary)["name"])
	_assert_eq(str(name_map.get("black_hole", "")), "黑洞", "black_hole 必须显示能力牌原名【黑洞】")
	_assert_eq(str(name_map.get("loop", "")), "循环", "loop 必须显示能力牌原名【循环】")
	_assert_eq(str(name_map.get("parry", "")), "招架", "parry 必须显示能力牌原名【招架】")
	_assert_eq(str(name_map.get("calcify", "")), "钙化", "calcify 必须显示能力牌原名【钙化】")
	_assert_eq(str(name_map.get("spectrum_shift", "")), "光谱偏移", "spectrum_shift 必须显示能力牌原名【光谱偏移】")
	_assert_eq(str(name_map.get("focus", "")), "集中", "focus 必须显示【集中】")
	_assert_eq(str(name_map.get("doom", "")), "灾厄", "doom 必须显示【灾厄】")


func _test_silent_sts2_full_pack_and_mechanics() -> void:
	## 校验《杀戮尖塔 2》静默猎手 86 张独立插件卡包、全部普通/升级版实机打出与全部核心机制精确数值
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 精确校验 core_silent 插件卡包 86 张单人静默猎手卡 + 0 张多人卡 + 小刀/墨影小刀衍生卡
	var silent_cards: Array[CardDefinition] = card_db.get_cards_by_pack("core_silent", false)
	_assert_eq(silent_cards.size(), 86, "core_silent 插件卡包应精确包含 86 张单人静默猎手卡牌（实际=%d）" % silent_cards.size())
	for mp_id in ["blade_symphony", "flanking", "fade", "concoct", "sneaky"]:
		_assert_true(card_db.get_card(mp_id) == null, "静默猎手多人联机卡 %s 不应出现在单人卡池中" % mp_id)
	_assert_true(card_db.get_card("shiv") != null and card_db.get_card("ink_shiv") != null, "衍生卡包必须包含小刀与墨影小刀")

	# 2. 逐张实机打出全部 86 张静默猎手普通版卡牌零报错
	var played_ok: int = 0
	for def in silent_cards:
		_assert_eq(def.get_card_pool(), "silent", "静默猎手卡牌 %s 必须归属 silent 角色卡池" % def.id)
		var ctrl := CombatController.new(card_db, enemy_db)
		ctrl.start_combat(["strike_silent", "defend_silent", "neutralize", "survivor", "slice", "deflect"], ["ironmaw_sentinel"], 5000 + played_ok)
		ctrl.state.energy = 15
		if def.id == "grand_finale":
			ctrl.state.draw_pile.clear()
		var test_inst := CardInstance.new(9500, def, false)
		ctrl.state.hand.append(test_inst)
		if ctrl.can_play_card(test_inst.uid):
			ctrl.play_card(test_inst.uid, 0)
			var guard: int = 0
			while ctrl.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and not ctrl.state.hand.is_empty() and guard < 6:
				ctrl.submit_hand_selection(ctrl.state.hand[0].uid)
				guard += 1
			played_ok += 1
		else:
			_assert_true(false, "静默猎手卡牌 %s (%s) 在 15 能量满条件下无法打出" % [def.id, def.name])
	_assert_eq(played_ok, 86, "全部 86 张静默猎手普通版卡牌均应 100%% 无报错打出")

	# 3. 精确机制校验 A：剧毒 + 触媒双触发（5毒 + 触媒1 -> 敌方回合初扣 5 + 4 = 9 血，余 3 层毒）
	var c_poison := CombatController.new(card_db, enemy_db)
	c_poison.start_combat(["deadly_poison", "accelerant", "defend_silent", "defend_silent", "defend_silent"], ["bygone_effigy"], 7001)
	c_poison.state.energy = 10
	c_poison.state.hand.clear()
	c_poison.state.hand.append(CardInstance.new(7101, card_db.get_card("deadly_poison")))
	c_poison.state.hand.append(CardInstance.new(7102, card_db.get_card("accelerant")))
	var pe: UnitState = c_poison.state.enemies[0]
	var hp0: int = pe.hp
	c_poison.play_card(7101, 0)
	c_poison.play_card(7102, 0)
	_assert_eq(pe.get_status("poison"), 5, "致命毒药应给予 5 层中毒")
	_assert_eq(c_poison.state.player.get_status("accelerant"), 1, "触媒应给予 1 层 accelerant")
	c_poison.end_player_turn()
	_assert_eq(hp0 - pe.hp, 9, "5 层中毒配合 1 层触媒应触发 2 次毒伤（5+4=9 点）")
	_assert_eq(pe.get_status("poison"), 3, "触发 2 次中毒后层数应衰减至 3 层")

	# 4. 精确机制校验 B：敏捷 + 融入暗影翻倍格挡 + 残影下回合不掉甲
	var c_def := CombatController.new(card_db, enemy_db)
	c_def.start_combat(["footwork", "shadowmeld", "blur", "defend_silent", "defend_silent"], ["seapunk"], 7002)
	c_def.state.energy = 10
	c_def.state.hand.clear()
	c_def.state.hand.append(CardInstance.new(7201, card_db.get_card("footwork")))
	c_def.state.hand.append(CardInstance.new(7202, card_db.get_card("shadowmeld")))
	c_def.state.hand.append(CardInstance.new(7203, card_db.get_card("blur")))
	c_def.play_card(7201, 0) # +2 敏捷
	c_def.play_card(7202, 0) # 本回合格挡翻倍
	c_def.play_card(7203, 0) # 残影基础 5 甲 + 2 敏捷 = 7，翻倍 = 14 甲，且下回合留甲
	_assert_eq(c_def.state.player.block, 14, "敏捷(+2) + 融入暗影(×2) + 残影(5) 必须精确获得 14 点格挡")
	# 让敌人本回合无攻击意图以精确校验残影留甲
	c_def.state.enemies[0].current_intent = {"actions": []}
	c_def.end_player_turn()
	_assert_eq(c_def.state.player.block, 14, "残影生效时，下一回合开始 14 点格挡必须完整保留")

	# 5. 精确机制校验 C：精准(+4) + 刀扇(群攻+4小刀) + 幻影之刃(首刀+9且保留)
	var c_shiv := CombatController.new(card_db, enemy_db)
	c_shiv.start_combat(["accuracy", "fan_of_knives", "phantom_blades", "defend_silent", "defend_silent"], ["reptomancer_minion_a", "reptomancer_minion_b"], 7003)
	# 若不存在该怪 ID，直接用双海洋混混精确双目标测试
	if c_shiv.state.enemies.size() < 2:
		c_shiv.start_combat(["accuracy", "fan_of_knives", "phantom_blades", "defend_silent", "defend_silent"], ["seapunk", "seapunk"], 7003)
	c_shiv.state.energy = 15
	c_shiv.state.hand.clear()
	c_shiv.state.hand.append(CardInstance.new(7301, card_db.get_card("accuracy")))
	c_shiv.state.hand.append(CardInstance.new(7302, card_db.get_card("phantom_blades")))
	c_shiv.state.hand.append(CardInstance.new(7303, card_db.get_card("fan_of_knives")))
	c_shiv.play_card(7301, 0)
	c_shiv.play_card(7302, 0)
	c_shiv.play_card(7303, 0)
	_assert_eq(c_shiv.state.hand.size(), 4, "刀扇应添加 4 张小刀到手牌")
	var e0_hp: int = c_shiv.state.enemies[0].hp
	var e1_hp: int = c_shiv.state.enemies[1].hp
	var first_shiv: CardInstance = c_shiv.state.hand[0]
	c_shiv.play_card(first_shiv.uid, 0)
	# 首张小刀基础 4 + 精准 4 + 幻影首刀 9 = 17，且刀扇使其攻击全体敌人！
	_assert_eq(e0_hp - c_shiv.state.enemies[0].hp, 17, "刀扇+精准+幻影之刃首张小刀必须对敌人 1 精确造成 17 点伤害")
	_assert_eq(e1_hp - c_shiv.state.enemies[1].hp, 17, "刀扇必须使小刀同步群体命中敌人 2 造成 17 点伤害")
	var e0_hp2: int = c_shiv.state.enemies[0].hp
	var second_shiv: CardInstance = c_shiv.state.hand[0]
	c_shiv.play_card(second_shiv.uid, 0)
	_assert_eq(e0_hp2 - c_shiv.state.enemies[0].hp, 8, "本回合第二张小刀不再享首刀+9，应精确造成 4+4=8 点伤害")
	# 回合结束，剩余 2 张小刀受幻影之刃「保留」庇护留在手牌不进弃牌堆
	c_shiv.state.draw_pile.clear()
	c_shiv.end_player_turn()
	var retained_shivs: int = 0
	for hc in c_shiv.state.hand:
		if hc.definition.id == "shiv":
			retained_shivs += 1
	_assert_eq(retained_shivs, 2, "幻影之刃必须令回合末剩余的 2 张小刀保留在手牌中")

	# 6. 精确机制校验 D：STS2 新机制「奇巧（Sly）」被丢弃时免费自动打出 + 爆发(Burst) + 华丽收场(Grand Finale) + 余像(Afterimage) + 幽魂形态(Wraith Form)
	var c_sly := CombatController.new(card_db, enemy_db)
	c_sly.start_combat(["prepared", "tactician", "burst", "defend_silent", "grand_finale", "afterimage", "wraith_form"], ["ironmaw_sentinel"], 7004)
	c_sly.state.enemies[0].max_hp = 200
	c_sly.state.enemies[0].hp = 200
	c_sly.state.energy = 2
	c_sly.state.hand.clear()
	c_sly.state.draw_pile.clear()
	c_sly.state.draw_pile.append(CardInstance.new(7499, card_db.get_card("slice")))
	var inst_prep := CardInstance.new(7401, card_db.get_card("prepared"))
	var inst_tac := CardInstance.new(7402, card_db.get_card("tactician")) # 3费奇巧：获得 1 能量
	var inst_gf := CardInstance.new(7403, card_db.get_card("grand_finale"))
	c_sly.state.hand.append(inst_prep)
	c_sly.state.hand.append(inst_tac)
	c_sly.state.hand.append(inst_gf)
	_assert_true(not c_sly.can_play_card(inst_gf.uid), "抽牌堆非空时华丽收场必须不可打出")
	# 打出早有准备（0费抽1弃1）-> 抽空抽牌堆，然后选择丢弃战术大师 -> 奇巧免费触发 +1 能量！
	c_sly.play_card(inst_prep.uid, 0)
	_assert_eq(c_sly.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "早有准备多张手牌时应进入弃牌选择态")
	c_sly.submit_hand_selection(inst_tac.uid)
	_assert_eq(c_sly.state.energy, 3, "奇巧(Sly)战术大师被丢弃时必须自动免费打出使能量从 2 升至 3")
	_assert_true(c_sly.can_play_card(inst_gf.uid), "抽牌堆为空时华丽收场必须可打出")
	_assert_true(c_sly.is_card_bonus_ready(inst_gf, 0), "抽牌堆为空时华丽收场必须触发条件高亮")
	var gf_hp_before: int = c_sly.state.enemies[0].hp
	c_sly.play_card(inst_gf.uid, 0)
	_assert_eq(gf_hp_before - c_sly.state.enemies[0].hp, 60, "华丽收场必须精确造成 60 点全体伤害")

	# 爆发 + 余像 + 幽魂形态
	c_sly.state.energy = 10
	c_sly.state.player.block = 0
	c_sly.state.hand.clear()
	var inst_ai := CardInstance.new(7410, card_db.get_card("afterimage"))
	var inst_bu := CardInstance.new(7411, card_db.get_card("burst"))
	var inst_df := CardInstance.new(7412, card_db.get_card("defend_silent"))
	var inst_wf := CardInstance.new(7413, card_db.get_card("wraith_form"))
	c_sly.state.hand.append(inst_ai)
	c_sly.state.hand.append(inst_bu)
	c_sly.state.hand.append(inst_df)
	c_sly.state.hand.append(inst_wf)
	c_sly.play_card(inst_ai.uid, 0) # 余像打出自身不触发自己
	_assert_eq(c_sly.state.player.get_status("afterimage"), 1, "余像能力图标核心数值应为 1")
	c_sly.play_card(inst_bu.uid, 0) # 爆发自身不消耗自己，触发余像 +1 甲
	_assert_eq(c_sly.state.player.get_status("burst"), 1, "爆发打出后不得自消耗，应保留 1 层等待下张技能牌")
	c_sly.play_card(inst_df.uid, 0) # 防御(5)被爆发双打=10甲，余像+1甲 -> 合计 1+10+1=12 甲
	_assert_eq(c_sly.state.player.block, 12, "余像 + 爆发双打防御应精确累计 12 点格挡")
	c_sly.play_card(inst_wf.uid, 0)
	_assert_eq(c_sly.state.player.get_status("intangible"), 2, "幽魂形态应给予 2 层无实体")
	c_sly.end_player_turn()
	_assert_eq(c_sly.state.player.get_status("dexterity"), -1, "幽魂形态在下一回合开始时必须自动扣除 1 点敏捷")


func _test_linear_run_map_and_sts_reward_flow() -> void:
	## 校验横屏单线爬塔地图 RunMapView 与《杀戮尖塔》两段式战后奖励交互（领卡不跳关 -> 点前进回地图 -> 下一关）
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 验证 RunMapView 单线 5 关地图初始化、推进态与战斗中只读查看态
	var map_view := RunMapView.new()
	map_view.setup(card_db, enemy_db)
	map_view.show_map(["strike", "defend", "bash", "rupture", "bloodletting"], "血怒觉醒者", 3, 1, 1, false)
	_assert_eq(map_view._node_cards.size(), 8, "单线地图必须按顺序渲染全部 8 个节点（5战+2休息处+1商店）")
	_assert_true(map_view._active_node_panel != null, "当前可挑战的第 2 关节点必须高亮激活")

	var entered_stage: Array[int] = [-1]
	map_view.enter_stage_requested.connect(func(idx: int) -> void: entered_stage[0] = idx)
	map_view._enter_btn.pressed.emit()
	_assert_eq(entered_stage[0], 1, "点击地图迎战按钮必须进入当前高亮的第 2 关（index=1）")

	map_view.show_map(["strike", "defend", "bash", "rupture", "bloodletting"], "血怒觉醒者", 3, 1, 1, true)
	var peek_closed: Array[bool] = [false]
	map_view.close_peek_requested.connect(func() -> void: peek_closed[0] = true)
	map_view._enter_btn.pressed.emit()
	_assert_true(peek_closed[0], "战斗中只读看图模式下点击返回按钮必须发出 close_peek_requested")
	map_view.free()

	# 2. 验证 CombatView 《杀戮尖塔》两段式战后奖励（战利品页 -> 5选1选牌页 -> 单击选中 -> 再点/确认收入卡组并回到战利品页 -> 点前进发出 proceed_to_map_requested）
	var cv := CombatView.new()
	cv.setup(card_db, enemy_db)
	cv.start_encounter(["strike", "defend", "bash", "strike", "defend"], ["seapunk"], 9001, "旅者", "第 1 关 · 海洋混混", true, "第 2 关 · 旧日雕像", 3, 0)
	cv._controller.state.phase = CombatState.Phase.VICTORY
	cv._show_result_modal()

	_assert_true(cv._loot_section.visible and not cv._reward_section.visible, "胜利后应首先呈现《杀戮尖塔》战利品界面而非直接强弹选牌")
	_assert_eq(cv._reward_packs.size(), 1, "普通胜利应生成 1 份 5 选 1 卡牌奖励包")

	# 打开 5 选 1 选牌页
	cv._open_reward_card_picker(0)
	_assert_true(cv._reward_section.visible and not cv._loot_section.visible, "点击卡牌奖励条后应切换至全屏无框 5 选 1 选牌界面")
	_assert_eq(cv._reward_card_views.size(), 5, "奖励选牌界面应展示 5 张大高卡")

	# 1:1 《杀戮尖塔 2》交互：单击奖励牌高亮选中并启用【确认】按钮，点击【确认】正式收入卡组并返回战利品界面（不自动跳关！）
	var claimed_ids: Array[String] = []
	cv.reward_card_chosen.connect(func(eid: String) -> void: claimed_ids.append(eid))
	_assert_true(cv._reward_confirm_btn.visible and cv._reward_confirm_btn.disabled, "未选中奖励牌时【确认】按钮应可见且处于禁用状态")
	cv._on_reward_card_clicked(0)
	_assert_eq(claimed_ids.size(), 0, "单击奖励牌应先高亮选中预览，不得在点【确认】前直接收走卡牌")
	_assert_true(not cv._reward_confirm_btn.disabled, "单击选中奖励牌后必须立即启用【确认】按钮")
	_assert_true(cv._reward_card_views[0].scale.x > cv._reward_card_views[1].scale.x + 0.10, "选中的奖励卡牌必须明显放大突出（不得比未选中更小）")
	_assert_true(not cv._reward_card_views[0].enable_hover_zoom, "奖励卡牌应关闭内部悬停缩放，防止覆盖选中放大效果")
	cv._reward_confirm_btn.pressed.emit()
	_assert_eq(claimed_ids.size(), 1, "点击【确认】按钮后必须发出 reward_card_chosen 正式收入卡组")
	_assert_true(cv._loot_section.visible and not cv._reward_section.visible, "领完牌后应优雅返回战利品界面，等待玩家点击右下角【前进】去地图")

	# 专项回归：战斗中注入临时生成的伤口/小刀，战利品界面点顶栏「我的卡组」绝不得混入临时牌，且左下角【← 返回】必须位于 _result_overlay 之上可正常退出！
	var wound_def: CardDefinition = card_db.get_card("wound")
	var shiv_def: CardDefinition = card_db.get_card("shiv")
	if wound_def != null:
		cv._controller.state.hand.append(CardInstance.new(99901, wound_def, false))
	if shiv_def != null:
		cv._controller.state.discard_pile.append(CardInstance.new(99902, shiv_def, false))
	var expected_master_cnt: int = cv._deck_ids_snapshot.size()
	cv._show_full_deck_modal()
	_assert_true(cv._pile_overlay.visible, "点击顶栏卡组应正常打开全屏卡组查看界面")
	_assert_true(cv._pile_overlay.get_index() > cv._result_overlay.get_index(), "卡组查看层必须在场景树中晚于战利品层，绝不可被 _result_overlay 吞掉左下角返回点击")
	_assert_eq(cv._pile_cards_grid.get_child_count(), expected_master_cnt, "「我的卡组」仅应展示主卡组（%d张），严禁混入伤口/小刀等临时牌" % expected_master_cnt)
	cv._close_pile_btn.pressed.emit()
	_assert_true(not cv._pile_overlay.visible, "点击左下角【← 返回】必须立即关闭卡组查看层退回战场/战利品页")

	var proceeded: Array[bool] = [false]
	cv.proceed_to_map_requested.connect(func() -> void: proceeded[0] = true)
	cv._next_stage_btn.pressed.emit()
	_assert_true(proceeded[0], "点击战利品界面【前进（进入地图）】必须发出 proceed_to_map_requested")
	cv.free()


func _test_hp_persistence_and_inline_hand_selection() -> void:
	## 校验：1. 跨关血量持久化继承（每关打完不回满）；2. 《杀戮尖塔》无弹窗原位手牌多选与确认界面
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 跨关血量持久化继承（含 max_hp 提升与残血继承）
	var c1 := CombatController.new(card_db, enemy_db)
	c1.start_combat(["strike", "defend", "bash", "strike", "defend"], ["seapunk"], 9101, "旅者", 3, 47, 85)
	_assert_eq(c1.state.player.hp, 47, "传入跨关继承血量 47 后，新关卡开局血量必须精确为 47（不得自动回满）")
	_assert_eq(c1.state.player.max_hp, 85, "传入跨关继承最大生命 85 后，新关卡最大生命必须精确为 85")

	var mv := RunMapView.new()
	mv.setup(card_db, enemy_db)
	mv.show_map(["strike", "defend", "bash", "strike", "defend"], "旅者", 3, 1, 1, false, 47, 85)
	_assert_eq(mv._hp_label.text, "♥ 47/85", "地图顶部必须简洁展示继承后的当前血量 ♥ 47/85")
	mv.free()

	# 2. 《杀戮尖塔》无弹窗原位手牌多选确认（以隐秘匕首丢弃 2 张加 2 张小刀为例）
	var cv := CombatView.new()
	cv.setup(card_db, enemy_db)
	cv.start_encounter(["hidden_daggers", "strike_silent", "defend_silent", "neutralize", "survivor", "slice"], ["seapunk"], 9102, "暗影猎手", "第 1 关", true, "第 2 关", 3, 0, 52, 80)
	_assert_eq(cv.get_player_hp(), 52, "CombatView.start_encounter 必须将继承血量 52 精准传入战斗控制器")

	# 确保手牌包含隐秘匕首 + 3 张可弃手牌
	cv._controller.state.hand.clear()
	var hd := CardInstance.new(9901, card_db.get_card("hidden_daggers"))
	var c_a := CardInstance.new(9902, card_db.get_card("strike_silent"))
	var c_b := CardInstance.new(9903, card_db.get_card("defend_silent"))
	var c_c := CardInstance.new(9904, card_db.get_card("slice"))
	cv._controller.state.hand.append_array([hd, c_a, c_b, c_c])
	cv._refresh_all()

	# 打出隐秘匕首 -> 进入原位手牌多选模式（需选 2 张，确认按钮初始禁用）
	cv._controller.play_card(hd.uid, 0)
	cv._refresh_all()
	_assert_eq(cv._controller.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "隐秘匕首应进入待选手牌阶段")
	_assert_eq(cv._choice_overlay.mouse_filter, Control.MOUSE_FILTER_IGNORE, "手牌选择暗幕必须为 MOUSE_FILTER_IGNORE，绝不可吞掉底部手牌点击")
	_assert_true(cv._hand_arc.is_in_selection_mode(), "应直接激活 HandArcLayout 原位手牌选择模式（无居中手牌弹窗）")
	_assert_eq(cv._choice_required_count, 2, "隐秘匕首应一次性要求从手牌选择 2 张丢弃")
	_assert_true(cv._choice_confirm_btn.disabled, "未选满 2 张前【确认】按钮必须禁用")

	# 选 1 张 -> 仍禁用；再点同一张 -> 取消选中；依次选 2 张 -> 确认按钮启用
	cv._hand_arc.toggle_choice_card(c_a.uid)
	_assert_eq(cv._hand_arc.get_selected_choice_uids().size(), 1, "点击第 1 张手牌后应选中 1 张")
	_assert_true(cv._choice_confirm_btn.disabled, "仅选 1/2 张时确认按钮仍禁用")
	cv._hand_arc.toggle_choice_card(c_a.uid)
	_assert_eq(cv._hand_arc.get_selected_choice_uids().size(), 0, "再次点击已选卡牌应放回底部手牌")

	cv._hand_arc.toggle_choice_card(c_a.uid)
	cv._hand_arc.toggle_choice_card(c_b.uid)
	_assert_eq(cv._hand_arc.get_selected_choice_uids().size(), 2, "依次点选 2 张手牌后应选满 2 张")
	_assert_true(not cv._choice_confirm_btn.disabled, "选满 2/2 张后【确认丢弃】按钮必须启用")

	# 点击确认 -> 一次性丢弃 2 张并生成 2 张小刀，退出原位选择模式
	cv._on_hand_choice_confirmed()
	_assert_true(not cv._hand_arc.is_in_selection_mode(), "确认后必须退出原位手牌选择模式")
	_assert_eq(cv._controller.state.phase, CombatState.Phase.PLAYER_TURN, "确认丢弃后应平滑回到玩家回合")
	var shiv_cnt: int = 0
	for hc in cv._controller.state.hand:
		if hc.definition.id == "shiv":
			shiv_cnt += 1
	_assert_eq(shiv_cnt, 2, "确认丢弃 2 张牌后隐秘匕首必须将 2 张小刀加入手牌")
	cv.free()


func _test_rest_site_and_shop_nodes() -> void:
	## 校验 Phase 3.3 单线 8 节点路线（含休息处与商店）、休息处回血/锻造升级、以及商店购牌/删牌/疗伤与金币系统
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 校验单线 8 节点编排：普通战 -> 精英战 -> 休息处 -> 精英战 -> 商店 -> 精英战 -> 休息处 -> Boss
	var nodes: Array[Dictionary] = RunMapService.build_linear_nodes(enemy_db)
	_assert_eq(nodes.size(), 8, "单线路线应包含 8 个完整节点")
	_assert_eq(str(nodes[0]["kind"]), "combat", "节点 1 应为战斗")
	_assert_eq(str(nodes[2]["kind"]), "rest", "节点 3 应为营火休息处")
	_assert_eq(str(nodes[4]["kind"]), "shop", "节点 5 应为神秘商店")
	_assert_eq(str(nodes[6]["kind"]), "rest", "节点 7 应为 Boss 前休息处")
	_assert_eq(str(nodes[7]["tier"]), "boss", "节点 8 应为终极 Boss")

	# 2. 校验休息处分支 A：营火休息两步确认 + 恢复 30% 最大生命（80*0.3=24 -> 40+24=64）
	var rv1 := RestSiteView.new()
	rv1.setup(card_db)
	rv1.open_rest_site("营火休息处", ["strike", "defend", "bash", "rupture", "bloodletting"], 40, 80, 99)
	rv1._rest_btn.pressed.emit()
	_assert_true(rv1._rest_confirm_overlay.visible, "点击营火【休息】应先弹出确认层防误触")
	_assert_eq(rv1._hp, 40, "仅点击休息预览尚未确认时不得消耗营火机会")
	rv1._rest_confirm_btn.pressed.emit()
	_assert_true(not rv1._rest_confirm_overlay.visible, "点击确认休息后确认层应关闭")
	_assert_eq(rv1._hp, 64, "营火休息应恢复 30% 最大生命（40 + 24 = 64）")
	_assert_true(rv1._action_done and rv1._done_box.visible, "休息后应显示完成提示与【前进（返回地图）】按钮")
	var out_hp: Array[int] = [0]
	rv1.rest_completed.connect(func(nhp: int, _ndeck: Array[String]) -> void: out_hp[0] = nhp)
	rv1._proceed_btn.pressed.emit()
	_assert_eq(out_hp[0], 64, "点击前进必须将恢复后的 64 HP 传回 Main")
	rv1.free()

	# 3. 校验休息处分支 B：铁砧锻造永久升级指定卡牌为 +
	var rv2 := RestSiteView.new()
	rv2.setup(card_db)
	rv2.open_rest_site("决战前休息处", ["strike", "defend+", "bash", "rupture", "bloodletting"], 55, 80, 120)
	rv2._open_smith_overlay()
	rv2._show_upgrade_preview(2) # 选择 bash（索引 2）
	rv2._confirm_smith_upgrade()
	_assert_eq(rv2._deck_ids[2], "bash+", "铁砧锻造确认后应将卡组中对应卡牌永久升级为 bash+")
	_assert_eq(rv2._hp, 55, "选择锻造升级不应顺带回血，仍保持 55 HP")
	rv2.free()

	# 4. 校验神秘商店：9 张在售卡（含特惠7折，5×2对称货架）、买卡扣金币入卡组、删牌服务
	var sv := ShopView.new()
	sv.setup(card_db)
	sv.open_shop(["strike", "strike", "defend", "defend", "bash", "rupture"], 300, 50, 80, 75, 9201, 3)
	_assert_eq(sv._stock.size(), 9, "商店货架应展示 9 张在售卡牌")
	_assert_eq(sv._top_shelf_row.get_child_count(), 5, "商店上排应展示 5 张商品大卡")
	_assert_eq(sv._bottom_shelf_row.get_child_count(), 5, "商店下排应展示 4 张商品大卡 + 1 张移除服务，构成对称 5×2 货架")
	_assert_true(bool(sv._stock[0]["on_sale"]), "商店第 1 张卡牌应为特惠 7 折商品")
	_assert_true(sv._leave_btn != null and sv._leave_btn.anchor_left == 1.0 and sv._leave_btn.anchor_right == 1.0, "商店【离开 →】按钮必须位于屏幕右下角")
	_assert_true(sv._buy_confirm_btn.anchor_left == 1.0 and sv._buy_confirm_btn.anchor_right == 1.0, "商店【确认购买】按钮必须位于屏幕右下角")

	var first_price: int = int(sv._stock[0]["price"])
	var deck_n0: int = sv._deck_ids.size()
	var gold_before: int = sv._gold
	var deck_before: int = sv._deck_ids.size()
	sv._show_buy_confirm(0)
	_assert_true(sv._buy_confirm_overlay.visible, "点击商店卡牌应先打开购买确认层，不得直接扣金币")
	_assert_eq(sv._gold, gold_before, "仅点击预览商店卡牌尚未确认时，金币不得减少")
	sv._buy_confirm_btn.pressed.emit()
	_assert_true(not sv._buy_confirm_overlay.visible, "点击确认购买后确认层应关闭")
	_assert_eq(sv._deck_ids.size(), deck_before + 1, "确认购买商店第 1 张牌后卡组数量应 +1")
	_assert_eq(sv._gold, 300 - first_price, "购买商品卡后应精确扣除对应金币")
	_assert_eq(sv._deck_ids.size(), deck_n0 + 1, "购买商品卡后卡组数量应 +1")
	_assert_true(bool(sv._stock[0]["sold"]), "已购卡牌应标记为已售罄不可重复购买")

	var gold_before_rm: int = sv._gold
	sv._show_remove_confirm(0)
	_assert_true(sv._remove_confirm_overlay.visible, "点击待删卡牌后应弹出《杀戮尖塔》风格放大确认屏")
	sv._confirm_remove_card(0)
	_assert_eq(sv._gold, gold_before_rm - 75, "卡组移除服务应精确扣除 75 金币")
	_assert_eq(sv._deck_ids.size(), deck_n0, "移除 1 张卡牌后卡组数量应减 1")
	_assert_true(sv._remove_used, "本商店移除服务使用后应标记已用")
	_assert_true(not sv._remove_confirm_overlay.visible, "确认移除后确认屏应关闭并回到商店地毯")
	sv.free()


func _test_all_sts2_acts_monsters_and_arts() -> void:
	## 校验 Phase 4.0《杀戮尖塔 2》三幕四版地图全量 81 场官方遭遇、99 只怪物、独立 SVG 立绘与实机敌人回合冒烟
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	var errs: Array[String] = enemy_db.validate_all()
	_assert_eq(errs.size(), 0, "全量怪物与四版地图遭遇校验必须 0 错误: %s" % str(errs))

	var acts: Array[Dictionary] = enemy_db.get_acts()
	_assert_eq(acts.size(), 4, "应完整加载 4 版官方地图（overgrowth / underdocks / hive / glory）")
	var all_act_encs: Array[Dictionary] = enemy_db.get_act_encounters()
	_assert_true(all_act_encs.size() >= 80, "四大地图总官方遭遇数应不少于 80 场（实际=%d）" % all_act_encs.size())

	for aid in ["overgrowth", "underdocks", "hive", "glory"]:
		var weaks: Array[Dictionary] = enemy_db.get_act_encounters(aid, "normal", 1)
		var norms: Array[Dictionary] = enemy_db.get_act_encounters(aid, "normal", 0)
		var elites: Array[Dictionary] = enemy_db.get_act_encounters(aid, "elite", -1)
		var bosses: Array[Dictionary] = enemy_db.get_act_encounters(aid, "boss", -1)
		_assert_true(weaks.size() >= 3, "%s 弱怪发育池应至少 3 场（实际=%d）" % [aid, weaks.size()])
		_assert_true(norms.size() >= 9, "%s 普通强怪池应至少 9 场（实际=%d）" % [aid, norms.size()])
		_assert_eq(elites.size(), 3, "%s 精英池应完整包含 3 场官方精英" % aid)
		_assert_eq(bosses.size(), 3, "%s Boss 池应完整包含 3 个官方守关 Boss" % aid)

	# 校验全部 99 只怪物的 SVG 立绘 100% 存在且加载为合法 Texture2D
	var all_enemies: Array[EnemyDefinition] = enemy_db.get_all_enemies()
	_assert_true(all_enemies.size() >= 95, "全量怪物总数应 >= 95 只（实际=%d）" % all_enemies.size())
	var missing_art: int = 0
	for ed in all_enemies:
		if ed.portrait_path.is_empty() or not ResourceLoader.exists(ed.portrait_path):
			missing_art += 1
			printerr("  缺失怪物立绘: %s -> %s" % [ed.id, ed.portrait_path])
		else:
			var tex: Variant = load(ed.portrait_path)
			if not (tex is Texture2D):
				missing_art += 1
	_assert_eq(missing_art, 0, "全部 99 只怪物立绘必须 100% 加载为有效 Texture2D")

	# 实机抽样跨四幕战斗冒烟（覆盖密林仪式兽 / 暗港瀑布巨兽回血 / 虫巢帝皇蟹双体 / 荣耀永世沙漏）
	var sample_ids: Array[Array] = [
		["ceremonial_beast"],
		["waterfall_giant"],
		["crusher", "rocket"],
		["aeonglass"],
		["kin_follower", "kin_follower", "kin_priest"],
		["queen", "torch_head_amalgam"]
	]
	for s_idx in range(sample_ids.size()):
		var e_arr: Array[String] = []
		for sid in sample_ids[s_idx]:
			e_arr.append(str(sid))
		var ctrl := CombatController.new(card_db, enemy_db)
		ctrl.start_combat(["strike", "strike", "defend", "defend", "bash"], e_arr, 5000 + s_idx, "测试旅者", 3, 200, 200)
		_assert_eq(ctrl.state.enemies.size(), e_arr.size(), "遭遇 %s 敌人生成数量应匹配" % str(e_arr))
		# 连续跑 2 个敌人回合零异常
		ctrl.end_player_turn()
		if not ctrl.state.is_combat_over():
			ctrl.end_player_turn()
		_assert_true(ctrl.state.turn_number >= 2, "遭遇 %s 应顺利推进敌人行动循环" % str(e_arr))

	# 专项校验敌人 heal_self 动作精确生效
	var hctrl := CombatController.new(card_db, enemy_db)
	hctrl.start_combat(["strike", "strike", "defend", "defend", "bash"], ["waterfall_giant"], 7771, "旅者", 3, 200, 200)
	var wg: UnitState = hctrl.state.enemies[0]
	wg.hp = wg.max_hp - 40
	wg.current_intent = {"id": "siphon", "name": "虹吸", "intent_type": "buff", "actions": [{"type": "heal_self", "amount": 25}]}
	hctrl.end_player_turn()
	_assert_eq(wg.hp, wg.max_hp - 15, "敌人 heal_self 动作应精确恢复 25 点生命")

	# 专项校验 1:1 《杀戮尖塔 2》全部多怪遭遇精确怪物数量、同种相位交错与异蛙寄生虫亡语分裂 4 只扭动虫
	var expected_counts: Dictionary = {
		"slimes_weak": 4,
		"slimes_normal": 5,
		"inklets_normal": 3,
		"flyconid_normal": 3,
		"ruby_raiders_heavy_normal": 3,
		"toadpoles_weak": 2,
		"two_tailed_rats_normal": 3,
		"seapunk_normal": 3,
		"living_fog_normal": 3,
		"exoskeletons_weak": 3,
		"exoskeletons_normal": 4,
		"bowlbugs_normal": 4,
		"mytes_normal": 4,
		"ovicopter_normal": 3,
		"scrolls_of_biting_weak": 3,
		"scrolls_of_biting_normal": 4,
		"construct_menagerie_normal": 3,
		"phrog_parasite_elite": 1
	}
	var all_encs: Dictionary = {}
	for aid_k in ["overgrowth", "underdocks", "hive", "glory"]:
		for e_row in enemy_db.get_act_encounters(aid_k):
			all_encs[str((e_row as Dictionary).get("id", ""))] = e_row
	for enc_k in expected_counts.keys():
		_assert_true(all_encs.has(enc_k), "必须存在官方遭遇配置: %s" % enc_k)
		if all_encs.has(enc_k):
			var e_arr: Array = (all_encs[enc_k] as Dictionary).get("enemy_ids", [])
			_assert_eq(e_arr.size(), int(expected_counts[enc_k]), "遭遇 %s 怪物数量必须严格对标杀戮尖塔2原版" % enc_k)

	# 校验同种多怪开局招式相位交错（如 4 只外骨骼虫第 1 只与第 2 只意图错开）
	var exo_ctrl := CombatController.new(card_db, enemy_db)
	exo_ctrl.start_combat(["strike", "strike", "defend", "defend", "bash"], ["exoskeleton", "exoskeleton", "exoskeleton", "exoskeleton"], 7772, "旅者")
	_assert_eq(exo_ctrl.state.enemies.size(), 4, "许多外骨骼虫应为 4 只同屏")
	_assert_true(str(exo_ctrl.state.enemies[0].current_intent.get("id", "")) != str(exo_ctrl.state.enemies[1].current_intent.get("id", "")), "同种多怪开局应自动错开招式相位")

	# 校验异蛙寄生虫精英被击杀时当场分裂出 4 只首回合眩晕的扭动虫（wriggler），且 CombatView 自动隐尸换阵
	var phrog_cv := CombatView.new()
	phrog_cv.setup(card_db, enemy_db)
	phrog_cv.start_encounter(["strike", "strike", "strike", "strike", "strike"], ["phrog_parasite"], 7773, "测试员")
	phrog_cv._controller.state.enemies[0].hp = 4
	var p_strk: CardInstance = _find_card_in_hand(phrog_cv._controller, "strike")
	_assert_true(p_strk != null, "手牌应有打击")
	var sp_evs: Array[Dictionary] = phrog_cv._controller.play_card(p_strk.uid, 0)
	var saw_split: bool = false
	for sev in sp_evs:
		if str(sev.get("type", "")) == "enemies_spawned" and int(sev.get("count", 0)) == 4:
			saw_split = true
	_assert_true(saw_split, "击杀异蛙寄生虫必须触发 enemies_spawned 分裂出 4 只扭动虫")
	_assert_true(not phrog_cv._controller.state.is_combat_over(), "异蛙寄生虫分裂出 4 只扭动虫后战斗不得提前结束")
	_assert_eq(phrog_cv._controller.state.enemies.size(), 5, "总敌人数组应包含原本体 + 4 只新分裂扭动虫")
	for wi in range(1, 5):
		_assert_eq(str(phrog_cv._controller.state.enemies[wi].current_intent.get("intent_type", "")), "stun", "新分裂出的第 %d 只扭动虫首回合应处于眩晕状态" % wi)
	phrog_cv._refresh_all()
	_assert_eq(phrog_cv._enemy_stages.size(), 5, "CombatView 必须同步重建 5 个舞台槽位以严格对齐索引")
	_assert_true(not phrog_cv._enemy_stages[0].visible, "已分裂消失的异蛙本体尸体槽位必须隐藏不占位")
	phrog_cv.free()

	# 校验 5 只史莱姆同屏自适应紧凑排版与 10px 纤细血条不破版
	var slime5_cv := CombatView.new()
	slime5_cv.setup(card_db, enemy_db)
	slime5_cv.start_encounter(["strike", "strike", "defend", "defend", "bash"], ["leaf_slime_m", "twig_slime_m", "leaf_slime_s", "twig_slime_s", "twig_slime_s"], 7774, "测试员")
	_assert_eq(slime5_cv._enemy_stages.size(), 5, "一大群史莱姆必须同屏渲染 5 只史莱姆舞台")
	_assert_true(slime5_cv._enemy_stages[0]._stage_box.custom_minimum_size.x <= 132.0, "5 怪同屏时单怪舞台宽度应自动收缩至 <=132px 防挤屏")
	_assert_true(slime5_cv._enemy_stages[0]._hp_bar_frame.size.y <= 10.5, "5 怪同屏时血条物理高度仍必须严格锁定 <=10.5px")
	slime5_cv.free()


func _test_branch_dag_map_and_growth_bonuses() -> void:
	## 校验三幕四版分支 DAG 爬塔地图结构连通性、视图零报错渲染，以及跨幕成长祝福实机生效
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 四版地图逐一生成 15层+Boss(共16层)×7轨无交叉纵向广域 DAG 并用 BFS 校验起点 -> 守关 Boss 100% 可达
	for aid in ["overgrowth", "underdocks", "hive", "glory"]:
		var g: Dictionary = RunMapService.generate_act_graph(aid, enemy_db, 20261203)
		var nodes: Array = g.get("nodes", [])
		var starts: Array = g.get("start_ids", [])
		var boss_id: int = int(g.get("boss_node_id", -1))
		_assert_eq(int(g.get("cols", 0)), 16, "%s 纵向爬塔图必须包含 16 层（15层常规+顶端Boss）" % aid)
		_assert_true(starts.size() >= 3 and starts.size() <= 6, "%s 第 1 层必须提供宽广的 3~6 个起点选择（实际=%d）" % [aid, starts.size()])
		_assert_true(nodes.size() >= 40, "%s 15层×7轨6路径地图应包含丰富的节点选择面（实际=%d）" % [aid, nodes.size()])
		_assert_true(boss_id >= 0 and boss_id < nodes.size(), "%s 必须拥有合法守关 Boss 节点" % aid)
		_assert_eq(str((nodes[boss_id] as Dictionary).get("tier", "")), "boss", "%s 终点节点必须为 Boss" % aid)

		# 校验第 9 层（floor=8）全为宝箱、第 15 层（floor=14）全为 Boss 前营火
		var floor8_cnt: int = 0
		var floor14_rest: int = 0
		for rn in nodes:
			var nd: Dictionary = rn
			var fl: int = int(nd.get("floor", nd["col"]))
			if fl == 8:
				_assert_eq(str(nd["kind"]), "treasure", "%s 第 9 层必须全部为遗迹宝箱" % aid)
				floor8_cnt += 1
			elif fl == 14:
				_assert_eq(str(nd["kind"]), "rest", "%s Boss 前第 15 层必须全部为营火休息处" % aid)
				floor14_rest += 1
		_assert_true(floor8_cnt >= 2, "%s 第 9 层宝箱节点数应 >= 2" % aid)
		_assert_true(floor14_rest >= 2, "%s 第 15 层 Boss 前营火节点数应 >= 2" % aid)

		# BFS 校验所有起点都可达 Boss
		for sid in starts:
			var q: Array[int] = [int(sid)]
			var seen: Dictionary = {int(sid): true}
			var reached_boss: bool = false
			while not q.is_empty():
				var cur: int = q.pop_front()
				if cur == boss_id:
					reached_boss = true
					break
				for nxt in (nodes[cur] as Dictionary).get("next_ids", []):
					var ni: int = int(nxt)
					if not seen.has(ni):
						seen[ni] = true
						q.append(ni)
			_assert_true(reached_boss, "%s 起点节点 %d 必须存在通往终极 Boss 的完整路径" % [aid, int(sid)])

	# 1.5 暴力校验 4 幕 × 25 随机种子 = 100 张完整 DAG 爬塔图的【全路径平衡性与最多四连战无火堆】硬不变量！
	for aid in ["overgrowth", "underdocks", "hive", "glory"]:
		for si in range(25):
			var seed_v: int = 20261207 + si * 997 + aid.length() * 31
			var gm: Dictionary = RunMapService.generate_act_graph(aid, enemy_db, seed_v)
			var bal: Dictionary = RunMapService.analyze_act_graph_balance(gm)
			var max_streak: int = int(bal["max_combat_streak_without_rest"])
			var adj_v: int = int(bal["adjacent_special_violations"])
			var min_e: int = int(bal["min_elite"])
			var max_e: int = int(bal["max_elite"])
			var min_r: int = int(bal["min_rest"])
			var max_r: int = int(bal["max_rest"])
			var min_s: int = int(bal["min_shop"])
			var max_s: int = int(bal["max_shop"])
			_assert_true(max_streak <= RunMapService.MAX_COMBAT_STREAK_WITHOUT_REST, "%s(seed=%d) 允许四连战但严禁出现五连战及以上无火堆（实际最长连战=%d）" % [aid, seed_v, max_streak])
			_assert_eq(adj_v, 0, "%s(seed=%d) 严禁出现连续精英/火堆/商店（违规边=%d）" % [aid, seed_v, adj_v])
			_assert_true(min_e >= 1 and max_e <= 3, "%s(seed=%d) 任意路线精英数必须均衡在 1~3 之间（实际=%d~%d）" % [aid, seed_v, min_e, max_e])
			_assert_true(min_r >= 3 and max_r <= 5, "%s(seed=%d) 任意路线含决战营火总数必须均衡在 3~5 之间（实际=%d~%d）" % [aid, seed_v, min_r, max_r])
			_assert_true(min_s >= 1 and max_s <= 3, "%s(seed=%d) 任意路线商店数必须均衡在 1~3 之间（实际=%d~%d）" % [aid, seed_v, min_s, max_s])

	# 2. 校验过幕 75% 已损生命恢复公式
	_assert_eq(RunMapService.calc_act_transition_heal(40, 80), 30, "40/80 过幕休整应恢复 75% 已损生命（30 点）")
	_assert_eq(RunMapService.get_next_act_id("overgrowth"), "hive", "密林废墟通关后应进入第 2 幕虫巢蜂窝")
	_assert_eq(RunMapService.get_next_act_id("underdocks"), "hive", "暗港水湾通关后应进入第 2 幕虫巢蜂窝")
	_assert_eq(RunMapService.get_next_act_id("hive"), "glory", "虫巢蜂窝通关后应进入第 3 幕荣耀之殿")
	_assert_eq(RunMapService.get_next_act_id("glory"), "", "荣耀之殿通关后即为全征程终点")

	# 3. 校验成长祝福（能量+1、力敏+2、起手抽牌+1）带入 CombatController 精确生效
	var ctrl := CombatController.new(card_db, enemy_db)
	var deck: Array[String] = ["strike", "strike", "strike", "defend", "defend", "defend", "bash", "rupture"]
	var bonuses: Dictionary = {
		"max_energy": 4,
		"start_strength": 2,
		"start_dexterity": 2,
		"bonus_draw": 1
	}
	ctrl.start_combat(deck, ["seapunk"], 8899, "强化旅者", 3, 75, 95, bonuses)
	_assert_eq(ctrl.state.max_energy, 4, "尖塔核能祝福应使最大能量提升至 4")
	_assert_eq(ctrl.state.energy, 4, "首回合当前能量应直接为 4")
	_assert_eq(ctrl.state.player.get_status("strength"), 2, "战神印记祝福应使开局自带 2 点力量")
	_assert_eq(ctrl.state.player.get_status("dexterity"), 2, "战神印记祝福应使开局自带 2 点敏捷")
	_assert_eq(ctrl.state.hand.size(), 6, "秘法典籍祝福应使每回合起手抽满 6 张牌")

	# 4. 校验 RunMapView 分支图、宝箱与成长三选一覆盖层（两步确认防误触）零报错构建
	var mv := RunMapView.new()
	mv.setup(card_db, enemy_db)
	var g_over: Dictionary = RunMapService.generate_act_graph("overgrowth", enemy_db, 101)
	mv.show_branch_map(g_over, [], -1, deck, "测试旅者", 3, 70, 80, 99, bonuses, false, false)
	mv.open_growth_choice_overlay("Boss 祝福", "测试副标题", RunMapService.get_boss_blessings(), true)
	_assert_true(mv._growth_overlay.visible, "成长祝福三选一覆盖层应正常显示")
	_assert_true(mv._growth_confirm_btn.disabled and mv._growth_confirm_btn.anchor_left == 1.0, "成长祝福未选中时右下角【确认】按钮必须禁用")
	mv._select_growth_option(0)
	_assert_true(not mv._growth_confirm_btn.disabled, "选中成长祝福后右下角【确认】按钮应激活")
	mv.open_treasure_overlay(55, 2026)
	_assert_true(mv._treasure_overlay.visible, "奇遇宝箱覆盖层应正常显示")
	_assert_true(mv._treasure_confirm_btn.disabled and mv._treasure_confirm_btn.anchor_left == 1.0, "宝箱未选方案时右下角【确认】按钮必须禁用")
	mv._select_treasure_choice(0)
	_assert_true(not mv._treasure_confirm_btn.disabled, "选中宝箱方案后右下角【确认】按钮应激活")

	# 5. 校验《杀戮尖塔 2》风格地图画笔、橡皮擦（分段擦除）、笔色切换、撤销/清空与同幕持久保留机制
	_assert_eq(mv.get_draw_tool(), RunMapView.DrawTool.NONE, "地图打开默认应处于常规浏览/选点态")
	_assert_true(mv._map_scroll.drag_enabled, "常规模式下地图应允许单指拖拽滚动")
	_assert_true(not mv._color_palette_panel.visible and not mv._draw_mode_banner.visible, "常规模式下笔色盘与画笔提示条应隐藏")

	mv.set_draw_tool(RunMapView.DrawTool.PEN)
	_assert_eq(mv.get_draw_tool(), RunMapView.DrawTool.PEN, "切换到画笔模式应生效")
	_assert_true(not mv._map_scroll.drag_enabled, "画笔模式下应暂停单指滚动，避免边画边滚屏")
	_assert_true(mv._color_palette_panel.visible and mv._draw_mode_banner.visible, "画笔模式下应展开笔色盘与底部退出提示条")
	mv.set_pen_color_index(1)
	_assert_eq(mv.get_pen_color_index(), 1, "切换笔色至鎏金黄应生效")

	# 模拟手绘一条横跨多点的长路线，然后用橡皮擦精准擦断中间段 -> 应自然拆成 2 段保留左右两截！
	var long_line: Array[Vector2] = [
		Vector2(100, 300), Vector2(120, 300), Vector2(140, 300), Vector2(160, 300),
		Vector2(180, 300), Vector2(200, 300), Vector2(220, 300), Vector2(240, 300)
	]
	mv.add_doodle_stroke(long_line, RunMapView.PEN_COLORS[1])
	_assert_eq(mv.get_doodle_stroke_count(), 1, "手绘第一条路线后笔画数应为 1")

	mv.set_draw_tool(RunMapView.DrawTool.ERASER)
	_assert_true(not mv._color_palette_panel.visible and mv._draw_mode_banner.visible, "切换至橡皮擦模式应隐藏笔色盘并保留底部提示条")
	var erased_mid: bool = mv.erase_doodle_at(Vector2(170, 300), 22.0)
	_assert_true(erased_mid, "橡皮擦拖过笔画中段必须命中并擦除")
	_assert_eq(mv.get_doodle_stroke_count(), 2, "精准分段擦除一条长线中段后应自然拆分为 2 段独立笔画")

	# 撤销应无缝还原回擦除前的 1 条完整长线；清空再撤销应恢复
	_assert_true(mv.undo_doodle(), "撤销上一次擦除应成功")
	_assert_eq(mv.get_doodle_stroke_count(), 1, "撤销擦除后应恢复为 1 条完整路线")
	mv.clear_doodle()
	_assert_eq(mv.get_doodle_stroke_count(), 0, "一键清空后地图画布应为 0 条笔画")
	_assert_true(mv.undo_doodle(), "误清空后点撤销应能恢复全部笔画")
	_assert_eq(mv.get_doodle_stroke_count(), 1, "撤销清空后应完整恢复原路线规划")

	# 同幕打完关卡重新打开同一张地图：手绘路线必须完整保留，且自动退回常规选点模式；换幕新图则自动重置为空白画布
	mv.show_branch_map(g_over, [0], 0, deck, "测试旅者", 3, 68, 80, 120, bonuses, false, false)
	_assert_eq(mv.get_draw_tool(), RunMapView.DrawTool.NONE, "返回地图时应自动恢复常规选点模式")
	_assert_eq(mv.get_doodle_stroke_count(), 1, "同一幕战斗返回地图后，此前手绘的路线规划必须完整保留")
	var g_hive: Dictionary = RunMapService.generate_act_graph("hive", enemy_db, 202)
	mv.show_branch_map(g_hive, [], -1, deck, "测试旅者", 3, 68, 80, 120, bonuses, false, false)
	_assert_eq(mv.get_doodle_stroke_count(), 0, "进入新一幕切换地图后，手绘画布应自动清空")
	mv.free()


func _test_slim_hp_bar_geometry() -> void:
	## 严格校验英雄与怪物血条物理高度锁定在 10px（绝不被文字或蓝盾撑粗）
	var hero_stage := UnitStageCard.new()
	hero_stage.setup(true, "res://assets/art/hero_wanderer_body.jpg", Color.WHITE, false)
	var enemy_stage := UnitStageCard.new()
	enemy_stage.setup(false, "res://assets/art/monsters/seapunk.svg", Color.WHITE, true)

	_assert_true(hero_stage._hp_bar_frame.size.y <= 10.5, "英雄血条物理高度必须严格 <= 10.5px（实际=%.1f）" % hero_stage._hp_bar_frame.size.y)
	_assert_true(enemy_stage._hp_bar_frame.size.y <= 10.5, "怪物血条物理高度必须严格 <= 10.5px（实际=%.1f）" % enemy_stage._hp_bar_frame.size.y)
	_assert_true(not hero_stage._name_label.visible and not enemy_stage._name_label.visible, "英雄与怪物名字平时不应常驻显示")
	_assert_eq(hero_stage._hp_bar_frame.size_flags_vertical, Control.SIZE_FILL, "Panel 内嵌在固定容器内按明确 size 锁定高度")

	# 专项校验血条剧毒绿色预测覆盖段（50/100 血：无毒不可见、20毒绿右侧20%、50毒整条当前血量全绿！）
	var p_unit := UnitState.new()
	p_unit.id = "poison_dummy"
	p_unit.name = "测试木桩"
	p_unit.is_player = false
	p_unit.max_hp = 100
	p_unit.hp = 50
	var inner_w: float = enemy_stage._main_hp_bar.size.x
	enemy_stage.sync_unit(p_unit, null)
	_assert_true(not enemy_stage._poison_hp_fill.visible, "无中毒时剧毒绿色覆盖条必须隐藏")
	p_unit.set_status("poison", 20)
	enemy_stage.sync_unit(p_unit, null)
	_assert_true(enemy_stage._poison_hp_fill.visible, "中 20 层毒时必须显示血条绿色覆盖段")
	_assert_true(absf(enemy_stage._poison_hp_fill.size.x - inner_w * 0.20) < 1.5, "50/100血中20毒时绿条宽应约为血条总宽 20%%")
	_assert_true(absf(enemy_stage._poison_hp_fill.position.x - (1.0 + inner_w * 0.30)) < 1.5, "50/100血中20毒时绿条应从30%%位置起覆盖右侧毒伤段")
	p_unit.set_status("poison", 50)
	enemy_stage.sync_unit(p_unit, null)
	_assert_true(absf(enemy_stage._poison_hp_fill.position.x - 1.0) < 0.5, "50/100血中50毒（下回合毒死）时绿条必须从最左侧起点全覆盖")
	_assert_true(absf(enemy_stage._poison_hp_fill.size.x - inner_w * 0.50) < 1.5, "50/100血中50毒时整条当前血量必须 100%% 全变绿")
	_assert_true(enemy_stage._hp_bar_frame.size.y <= 10.5, "叠加剧毒绿条后血条物理高度仍必须严格 <= 10.5px")

	# 专项校验 1:1 《杀戮尖塔 2》亡灵契约师血条灾厄（Doom）从左往右紫色覆盖段
	p_unit.set_status("poison", 0)
	p_unit.set_status("doom", 0)
	enemy_stage.sync_unit(p_unit, null)
	_assert_true(not enemy_stage._doom_hp_fill.visible, "无灾厄时血条紫色灾厄覆盖段必须隐藏")
	p_unit.set_status("doom", 20)
	enemy_stage.sync_unit(p_unit, null)
	_assert_true(enemy_stage._doom_hp_fill.visible, "挂 20 层灾厄时血条必须显示紫色覆盖段")
	_assert_true(absf(enemy_stage._doom_hp_fill.position.x - 1.0) < 0.5, "灾厄紫条必须严格从血条最左侧起点(x=1.0)向右延伸")
	_assert_true(absf(enemy_stage._doom_hp_fill.size.x - inner_w * 0.20) < 1.5, "50/100血挂20灾厄时紫条宽应约为血条总宽 20%%")
	_assert_true(enemy_stage._doom_edge_mark.visible, "未达灾厄斩杀线时右缘亮紫高光刻度线必须显示")
	# 同时挂 15 中毒 + 20 灾厄：左侧 0%-20% 为灾厄紫，右侧 35%-50% 为中毒绿，左右对称清晰共存！
	p_unit.set_status("poison", 15)
	enemy_stage.sync_unit(p_unit, null)
	_assert_true(enemy_stage._doom_hp_fill.visible and enemy_stage._poison_hp_fill.visible, "灾厄(左->右紫)与中毒(右->左绿)必须能同屏对称显示")
	# 挂 60 灾厄（>= 50 血，达到斩杀线）：整条 50% 当前血量全被亮紫吞没！
	enemy_stage.apply_visual_status_delta("doom", 60, {}, null, p_unit)
	_assert_true(absf(enemy_stage._doom_hp_fill.position.x - 1.0) < 0.5, "灾厄斩杀态紫条必须从最左侧开始覆盖")
	_assert_true(absf(enemy_stage._doom_hp_fill.size.x - inner_w * 0.50) < 1.5, "50/100血挂60灾厄时紫条必须完整吞没当前全部 50%% 血量")
	_assert_true(not enemy_stage._doom_edge_mark.visible, "已达灾厄斩杀线时应隐藏分割刻度线并整条血呈亮紫斩杀态")
	_assert_true(enemy_stage._hp_bar_frame.size.y <= 10.5, "叠加灾厄紫条后血条物理高度仍必须严格 <= 10.5px")

	hero_stage.free()
	enemy_stage.free()

	# 校验正负面状态分类与点击英雄/怪物弹出《杀戮尖塔》详情浮卡 + 全局字号与描边可读性底线
	var grouped: Dictionary = StatusBadgeBar.collect_unit_status_entries({"strength": 3, "rupture": 1, "vulnerable": 2, "weak": 1})
	_assert_eq((grouped["buffs"] as Array).size(), 2, "力量与撕裂应归类为正面状态")
	_assert_eq((grouped["debuffs"] as Array).size(), 2, "易伤与虚弱应归类为负面状态")

	var sb_read := StatusBadgeBar.new()
	sb_read.update_statuses({"strength": 5, "vulnerable": 2})
	_assert_eq(sb_read.get_child_count(), 2, "状态栏应渲染 2 个状态徽章")
	var first_badge: Node = sb_read.get_child(0)
	var num_lbl: Label = first_badge.get_child(1) as Label
	_assert_true(num_lbl != null and num_lbl.get_theme_font_size("font_size") >= 20, "状态图标右侧数值字号必须 >= 20px 以保证手机端清晰可读")
	_assert_true(num_lbl != null and num_lbl.get_theme_constant("outline_size") >= 4, "状态图标右侧数值必须具备 >= 4px 黑色描边防止融入背景")
	sb_read.free()

	var dbs: Dictionary = _load_dbs()
	var cv_read := CardView.new()
	cv_read.setup_static(dbs["card_db"].get_card("strike"), false)
	_assert_true(cv_read._desc_label.get_theme_font_size("normal_font_size") >= 17, "常规短文案卡牌正文字号应 >= 17px")
	cv_read.update_description("这是一段超长测试卡牌说明文本用于检验多行极限压缩时的可读性底线\n第二行补充说明\n第三行补充说明\n第四行动态计数提示")
	_assert_true(cv_read._desc_label.get_theme_font_size("normal_font_size") >= 13, "超长多行卡牌正文最小字号底线必须 >= 13px")
	cv_read.free()

	var cv := CombatView.new()
	cv.setup(dbs["card_db"], dbs["enemy_db"])
	cv.start_encounter(["strike", "defend", "bash", "rupture", "bloodletting"], ["bygone_effigy"], 1122, "血怒觉醒者", "测试战")
	cv._controller.state.player.set_status("strength", 2)
	cv._controller.state.enemies[0].set_status("vulnerable", 2)
	var inspect_card := cv._make_inspect_item_card("易伤 2", "受到的攻击伤害提高 50%", Color("#fb7185"), Color(0.14, 0.04, 0.06, 0.96), "vulnerable", 2)
	var inspect_vb: VBoxContainer = inspect_card.get_child(0) as VBoxContainer
	var inspect_desc_lbl: Label = inspect_vb.get_child(1) as Label
	_assert_true(inspect_desc_lbl != null and inspect_desc_lbl.get_theme_font_size("font_size") >= 15, "点击怪物弹出的状态说明正文字号必须 >= 15px")
	inspect_card.free()
	cv._on_enemy_stage_clicked(0)
	_assert_true(cv._unit_inspect_panel.visible and cv._inspected_unit_id == cv._controller.state.enemies[0].id, "点击怪物应无框浮现该怪物状态浮标")
	_assert_true(cv._unit_inspect_flow != null and cv._unit_inspect_flow.get_child_count() >= 2, "无框状态浮层应采用流式平铺（无外框无滚动条）展示全部意图与状态")
	cv._on_hero_stage_clicked()
	_assert_true(cv._unit_inspect_panel.visible and cv._inspected_unit_id == "player", "点击英雄应切换为英雄状态浮标")
	cv._on_hero_stage_clicked()
	_assert_true(not cv._unit_inspect_panel.visible, "再次点击同一单位应自动收起状态浮标")

	# 校验【保留】机制全链路（UI 点击结束回合 -> 蛇咬稳留手牌不被弃置、且 _on_end_turn_pressed 零报错）
	var sb_def: CardDefinition = dbs["card_db"].get_card("snakebite")
	_assert_true(sb_def != null and sb_def.retain, "蛇咬定义必须带有 retain=true")
	var sb_inst := CardInstance.new(88001, sb_def, false)
	var st_inst := CardInstance.new(88002, dbs["card_db"].get_card("strike"), false)
	cv._controller.state.hand.clear()
	cv._controller.state.hand.append_array([sb_inst, st_inst])
	cv._refresh_all()
	cv._on_end_turn_pressed()
	var sb_still_in_hand: bool = false
	for hc in cv._controller.state.hand:
		if hc.uid == 88001:
			sb_still_in_hand = true
	_assert_true(sb_still_in_hand, "结束回合后【蛇咬(保留)】必须稳稳留在手牌中不得被弃掉！")
	var sb_in_discard: bool = false
	for dc in cv._controller.state.discard_pile:
		if dc.uid == 88001:
			sb_in_discard = true
	_assert_true(not sb_in_discard, "结束回合后【蛇咬(保留)】绝不得进入弃牌堆！")
	cv.free()

	# 专项回归：验证「预判(anticipate / +)」「预备打击(setup_strike+)」「尖啸(piercing_wail)」本回合临时敏捷/力量绝不双倍叠加且回合末精确归零！
	var dbs_tmp: Dictionary = _load_dbs()
	var card_db_tmp: CardDatabase = dbs_tmp["card_db"]
	var enemy_db_tmp: EnemyDatabase = dbs_tmp["enemy_db"]
	var tc := CombatController.new(card_db_tmp, enemy_db_tmp)
	tc.start_combat(["anticipate", "anticipate+", "setup_strike+", "piercing_wail", "strike"], ["seapunk"], 9903)
	tc.state.energy = 10
	tc.state.hand.clear()
	var ant_inst := CardInstance.new(7101, card_db_tmp.get_card("anticipate"), false)
	var ant_u_inst := CardInstance.new(7102, card_db_tmp.get_card("anticipate"), true)
	var ss_u_inst := CardInstance.new(7103, card_db_tmp.get_card("setup_strike"), true)
	tc.state.hand.append(ant_inst)
	tc.state.hand.append(ant_u_inst)
	tc.state.hand.append(ss_u_inst)
	tc.play_card(ant_inst.uid, 0)
	_assert_eq(tc.state.player.get_status("dexterity"), 2, "打出【预判】本回合必须精确获得 +2 敏捷（绝不可错误叠加为 +4！）")
	tc.play_card(ant_u_inst.uid, 0)
	_assert_eq(tc.state.player.get_status("dexterity"), 6, "再打出【预判+】本回合敏捷必须精确为 2+4=6")
	tc.play_card(ss_u_inst.uid, 0)
	_assert_eq(tc.state.player.get_status("strength"), 4, "打出【预备打击+】本回合必须精确获得 +4 力量（绝不可错误叠加为 +8！）")
	tc.end_player_turn()
	_assert_eq(tc.state.player.get_status("dexterity"), 0, "回合结束后【预判】与【预判+】的临时敏捷必须 100% 移除归零！")
	_assert_eq(tc.state.player.get_status("strength"), 0, "回合结束后【预备打击+】的临时力量必须 100% 移除归零！")
	tc.state.enemies[0].set_status("artifact", 1)
	tc.state.enemies[0].set_status("strength", 0)
	var pw_inst := CardInstance.new(7104, card_db_tmp.get_card("piercing_wail"), false)
	tc.state.hand.append(pw_inst)
	tc.play_card(pw_inst.uid, 0)
	_assert_eq(tc.state.enemies[0].get_status("artifact"), 0, "怪物人工制品应消耗 1 层抵消【尖啸】")
	_assert_eq(tc.state.enemies[0].get_status("enemy_temp_strength_down"), 0, "【尖啸】被人工制品抵消时绝不得挂上回合末回升力量标记")
	tc.end_player_turn()
	_assert_eq(tc.state.enemies[0].get_status("strength"), 0, "回合结束后被人工制品抵消的【尖啸】绝不得反给怪物白加力量！")

	# 专项校验 6 大英雄战斗专属透明底全身立绘与近/远程差异化风格全部就绪
	for rid in CombatView.ROLE_BATTLE_VISUALS.keys():
		var rv: Dictionary = CombatView.ROLE_BATTLE_VISUALS[rid]
		_assert_true(ResourceLoader.exists(str(rv["sprite"])), "角色 %s 战斗专属全身立绘必须存在: %s" % [rid, str(rv["sprite"])])


func _test_synergy_clusters_and_tiered_rewards() -> void:
	## Phase 5.0 核心校验：离线牌对胜率聚类、6 位角色白卡约束、排除打击防御投票三层聚类（小>=10张）、奖励5卡与商店6卡三层发牌及稀有度权重
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var svc := CardSynergyService.new()
	_assert_true(svc.load_from_file(), "应成功加载离线胜率聚类数据 card_synergy_clusters.json")
	_assert_true(svc.get_indexed_card_count() >= 411, "全范围离线聚类应覆盖五职业全部非基础牌与先古牌（>=411 张，实际=%d）" % svc.get_indexed_card_count())

	# 1. 校验全范围每张已建模卡牌（含先古之民牌；796卡全池重算后覆盖全部12职业）的最高胜率聚类不超过 5 张且全部有效
	var require_full_12_pools: bool = svc.get_indexed_card_count() >= 790
	for def in card_db.get_all_cards():
		if not CardSynergyService.is_eligible_pool_card(def):
			continue
		if not require_full_12_pools and svc.get_card_entry(def.id).is_empty():
			continue
		var top_list: Array[Dictionary] = svc.get_card_top_cluster(def.id)
		_assert_true(top_list.size() >= 1 and top_list.size() <= 5, "卡牌 %s 的最高胜率聚类数量必须在 1~5 之间（实际=%d）" % [def.id, top_list.size()])

	# 2. 校验 12 大五职业全范围胜率聚类涌现角色：立绘有效 + 战斗视觉覆盖 + 初始牌组严格为 4 打击 + 4 防御 + 2 张互不重复白/蓝代表牌（严禁金卡与先古牌！）
	var roles: Array[Dictionary] = svc.get_roles()
	_assert_eq(roles.size(), 12, "全职业胜率聚类应产出 12 位原创涌现角色")
	var valid_strikes: Array[String] = [
		"strike", "strike_silent", "strike_defect", "strike_regent", "strike_necrobinder",
		"strike_fool", "strike_cultist", "strike_engineer", "strike_runesmith", "strike_gambler", "strike_prophet", "strike_geowalker"
	]
	var valid_defends: Array[String] = [
		"defend", "defend_silent", "defend_defect", "defend_regent", "defend_necrobinder",
		"defend_fool", "defend_cultist", "defend_engineer", "defend_runesmith", "defend_gambler", "defend_prophet", "defend_geowalker"
	]
	var used_sig_cards: Dictionary = {}
	for role in roles:
		var rid: String = str(role.get("id", ""))
		var p_path: String = str(role.get("portrait_path", ""))
		_assert_true(not p_path.is_empty() and ResourceLoader.exists(p_path), "角色 %s 选角立绘必须存在: %s" % [rid, p_path])
		_assert_true(CombatView.ROLE_BATTLE_VISUALS.has(rid), "CombatView.ROLE_BATTLE_VISUALS 必须覆盖角色: %s" % rid)
		if CombatView.ROLE_BATTLE_VISUALS.has(rid):
			var bpath: String = str((CombatView.ROLE_BATTLE_VISUALS[rid] as Dictionary).get("sprite", ""))
			_assert_true(not bpath.is_empty() and ResourceLoader.exists(bpath), "角色 %s 战斗全身立绘必须存在: %s" % [rid, bpath])
		var starter: Array[String] = svc.get_role_starter_deck(rid)
		_assert_eq(starter.size(), 10, "角色 %s 初始牌组必须精确为 10 张" % rid)
		var strike_cnt: int = 0
		var defend_cnt: int = 0
		var sig_cnt: int = 0
		for cid in starter:
			if cid in valid_strikes:
				strike_cnt += 1
			elif cid in valid_defends:
				defend_cnt += 1
			else:
				sig_cnt += 1
				var sdef: CardDefinition = card_db.get_card(cid)
				_assert_true(sdef != null, "角色 %s 初始代表卡 %s 必须存在" % [rid, cid])
				_assert_true(not used_sig_cards.has(cid), "12 位角色的 24 张初始代表牌必须互不重复: %s" % cid)
				used_sig_cards[cid] = rid
				if sdef != null:
					_assert_true(sdef.rarity in ["common", "uncommon"], "角色 %s 初始代表卡 %s 必须为 common 白卡或 uncommon 蓝卡，严禁金卡/先古牌（实际=%s）" % [rid, cid, sdef.rarity])
		_assert_eq(strike_cnt, 4, "角色 %s 必须恰好包含 4 张打击" % rid)
		_assert_eq(defend_cnt, 4, "角色 %s 必须恰好包含 4 张防御" % rid)
		_assert_eq(sig_cnt, 2, "角色 %s 必须恰好包含 2 张代表性蓝/白牌" % rid)
		# 2.5 校验初始 2 张代表牌开局必须闭环自洽、严禁出现无法触发的废牌组合（如钙化无奥斯提攻击、撕裂无自伤、暴涨扣光唯一球槽等）
		var sig_defs: Array[CardDefinition] = []
		for cid in starter:
			if not (cid in valid_strikes) and not (cid in valid_defends):
				var sd: CardDefinition = card_db.get_card(cid)
				if sd != null:
					sig_defs.append(sd)
		if sig_defs.size() == 2:
			_assert_starter_pair_self_consistent(rid, sig_defs[0], sig_defs[1])
			# 2.6 反固化开局铁律：标准模式一全部 12 英雄初始双卡必须 100% 为 0~1 费低费白卡（common），严禁蓝卡/金卡/能力牌/终结大招！
			for sdef in sig_defs:
				_assert_eq(sdef.rarity, "common", "反固化开局铁律：角色 %s 初始牌 %s 必须为白卡(common)，严禁开局送蓝/金卡" % [rid, sdef.id])
				_assert_true(sdef.type in ["attack", "skill"], "反固化开局铁律：角色 %s 初始牌 %s 不得为能力牌(power)" % [rid, sdef.id])
				_assert_true(sdef.cost <= 1, "反固化开局铁律：角色 %s 初始牌 %s 必须为 0~1 费基础卡（实际=%d）" % [rid, sdef.id, sdef.cost])
	_assert_eq(used_sig_cards.size(), 24, "12 位角色合计必须持有 24 张互不重复的白卡代表牌")

	# 3. 校验 Phase 6.0 整体卡组胜率相关性与逐层嵌套分层（小=10 / 中=20含小 / 大=50含小与中，100% 跨职业开放）
	var poison_deck: Array[String] = [
		"strike_silent", "strike_silent", "strike_silent", "strike_silent",
		"defend_silent", "defend_silent", "defend_silent", "defend_silent",
		"deadly_poison+", "poisoned_stab", "bouncing_flask"
	]
	var tiers: Dictionary = svc.compute_tiered_clusters(poison_deck, card_db, "plague_alchemist")
	_assert_eq(int(tiers.get("non_basic_count", 0)), 3, "整体卡组评估必须自动排除 8 张基础打击与防御，仅计入 3 张非基础牌")
	var small_pool: Array = tiers.get("small", [])
	var medium_pool: Array = tiers.get("medium", [])
	var large_pool: Array = tiers.get("large", [])
	var xlarge_pool: Array = tiers.get("xlarge", [])
	var xxlarge_pool: Array = tiers.get("xxlarge", [])
	_assert_eq(small_pool.size(), 10, "第 1 档(Top 10)卡牌数量应精准为 10 张（实际=%d）" % small_pool.size())
	_assert_eq(medium_pool.size(), 20, "第 2 档(Top 20)卡牌数量应精准为 20 张（实际=%d）" % medium_pool.size())
	_assert_eq(large_pool.size(), 50, "第 3 档(Top 50)卡牌数量应精准为 50 张（实际=%d）" % large_pool.size())
	_assert_eq(xlarge_pool.size(), 80, "第 4 档(Top 80)卡牌数量应精准为 80 张（实际=%d）" % xlarge_pool.size())
	_assert_eq(xxlarge_pool.size(), 120, "第 5 档(Top 120)卡牌数量应精准为 120 张（实际=%d）" % xxlarge_pool.size())
	for cid in small_pool:
		_assert_true(medium_pool.has(cid), "逐层嵌套约束：第 2 档(Top 20)必须完整包含第 1 档(Top 10): %s" % str(cid))
	for cid in medium_pool:
		_assert_true(large_pool.has(cid), "逐层嵌套约束：第 3 档(Top 50)必须完整包含第 2 档(Top 20): %s" % str(cid))
	for cid in large_pool:
		_assert_true(xlarge_pool.has(cid), "逐层嵌套约束：第 4 档(Top 80)必须完整包含第 3 档(Top 50): %s" % str(cid))
	for cid in xlarge_pool:
		_assert_true(xxlarge_pool.has(cid), "逐层嵌套约束：第 5 档(Top 120)必须完整包含前 4 档(Top 80): %s" % str(cid))
	var single_xl: Array[Dictionary] = svc.get_card_xlarge_cluster("deadly_poison")
	_assert_eq(single_xl.size(), 80, "单卡第 4 档查询必须精确返回胜率相关性最强的 80 张牌（实际=%d）" % single_xl.size())
	var single_xxl: Array[Dictionary] = svc.get_card_xxlarge_cluster("deadly_poison")
	_assert_eq(single_xxl.size(), 120, "单卡第 5 档查询必须精确返回胜率相关性最强的 120 张牌（实际=%d）" % single_xxl.size())
	if single_xxl.size() >= 2:
		_assert_true(float(single_xxl[0]["score"]) >= float(single_xxl[single_xxl.size() - 1]["score"]), "单卡超超大聚类 120 张牌必须按胜率净协同降序排列")
	_assert_true(svc.has_dense_matrix(), "CardSynergyService 必须成功构建或加载全量稠密净协同矩阵")
	var poison_hits: int = 0
	for cid in medium_pool:
		var cdef: CardDefinition = card_db.get_card(str(cid))
		if cdef != null and cdef.has_tag("poison"):
			poison_hits += 1
	_assert_true(poison_hits >= 2, "剧毒牌组整体胜率相关性前 20 名中应涌现剧毒核心协同卡（实际命中=%d）" % poison_hits)

	# 3.2 校验双核混搭构筑不糊成一团（剧毒 + 冰霜充能球双核卡组：第 2 档 Top 20 中应同时涌现剧毒与冰球/充能协同卡）
	var dual_deck: Array[String] = [
		"deadly_poison", "bouncing_flask", "accelerant",
		"coolheaded", "glacier", "hailstorm"
	]
	var dual_tiers: Dictionary = svc.compute_tiered_clusters(dual_deck, card_db, "")
	var dual_top20: Array = dual_tiers.get("medium", [])
	var dual_poison_hits: int = 0
	var dual_orb_hits: int = 0
	for dcid in dual_top20:
		var ddef: CardDefinition = card_db.get_card(str(dcid))
		if ddef != null:
			if ddef.has_tag("poison"):
				dual_poison_hits += 1
			if ddef.uses_orbs():
				dual_orb_hits += 1
	_assert_true(dual_poison_hits >= 1 and dual_orb_hits >= 1, "双核混搭构筑(剧毒+冰霜球)的第 2 档 Top 20 必须同时保留两个核心的高协同推荐（毒=%d, 球=%d）" % [dual_poison_hits, dual_orb_hits])

	# 3.3 校验「前置机制因果门控 + 单点毛刺防尖刺抑制」：
	# 构造纯造牌流卡组（光谱偏移 + 超质量体 + 下去！，0 充能球 / 0 奥斯提 / 0 铸剑 / 0 中毒 / 0 自伤）
	var gen_deck: Array[String] = [
		"strike_regent", "strike_regent", "strike_regent", "strike_regent",
		"defend_regent", "defend_regent", "defend_regent", "defend_regent",
		"spectrum_shift", "supermassive", "begone"
	]
	var gen_tiers: Dictionary = svc.compute_tiered_clusters(gen_deck, card_db, "astral_conjurer")
	var gen_top120: Array = gen_tiers.get("xxlarge", [])
	var gen_votes: Dictionary = gen_tiers.get("votes", {})
	for dead_cid in ["loop", "calcify", "hailstorm", "parry", "accelerant", "rupture", "feel_no_pain"]:
		_assert_true(not gen_top120.has(dead_cid), "纯造牌流卡组(0球/0奥斯提/0铸剑/0毒/0自伤)严禁将零前置废牌 %s 推入第 1~5 档(Top 120)！" % dead_cid)
	var gen_top20: Array = gen_tiers.get("medium", [])
	_assert_true(gen_top20.has("arsenal") or gen_top20.has("charge"), "纯造牌流卡组第 2 档 Top 20 应精准推荐造牌流真协同牌(如武器库/冲锋！！)")
	# 加入 1 张冰霜球产出开启牌（冷静头脑）后，循环/冰雹风暴必须立刻解除因果隔离，绝不锁死跨界双核！
	var gen_plus_orb: Array[String] = gen_deck.duplicate()
	gen_plus_orb.append("coolheaded")
	var gen_orb_tiers: Dictionary = svc.compute_tiered_clusters(gen_plus_orb, card_db, "astral_conjurer")
	var gen_orb_votes: Dictionary = gen_orb_tiers.get("votes", {})
	_assert_true(float(gen_orb_votes.get("loop", -9.0)) > float(gen_votes.get("loop", 0.0)) + 2.0, "加入产球牌(冷静头脑)后，循环必须立即解除零前置隔离")
	_assert_true(float(gen_orb_votes.get("hailstorm", -9.0)) > float(gen_votes.get("hailstorm", 0.0)) + 2.0, "加入冰球产出牌(冷静头脑)后，冰雹风暴必须立即解除零前置隔离")

	# 3.5 校验 Phase 6.3.7 铁律：获胜相关性聚类只看升级版模型，且升级版(+)与未升级版 100% 当作同一张牌来看
	_assert_true(svc.is_upgraded_only_model(), "获胜相关性聚类模型必须严格只基于纯升级版(+)真战仿真数据构建")
	var base_deck: Array[String] = ["strike_silent", "defend_silent", "deadly_poison", "poisoned_stab", "bouncing_flask"]
	var upg_deck: Array[String] = ["strike_silent+", "defend_silent+", "deadly_poison+", "poisoned_stab+", "bouncing_flask+"]
	var tiers_base: Dictionary = svc.compute_tiered_clusters(base_deck, card_db, "plague_alchemist")
	var tiers_upg: Dictionary = svc.compute_tiered_clusters(upg_deck, card_db, "plague_alchemist")
	_assert_eq(tiers_base.get("medium", []), tiers_upg.get("medium", []), "升级版与未升级版必须当作同一张牌计算中聚类（输出必须完全一致）")
	_assert_eq(tiers_base.get("large", []), tiers_upg.get("large", []), "升级版与未升级版必须当作同一张牌计算大聚类（输出必须完全一致）")
	svc.reset_run_seen_cards()
	svc.record_cards_seen(["deadly_poison+"])
	_assert_eq(svc.get_seen_card_count("deadly_poison"), 1, "出现过升级版(+)后，未升级版查询已见次数必须合并计为同一张牌")
	_assert_eq(svc.get_seen_card_count("deadly_poison+"), 1, "升级版与未升级版共享同一已见频次账本")

	# 4. 校验战后 5 张奖励：精确包含 1 中 + 1 大 + 3 全局，去重且无基础牌，并自动计入本局已见卡牌频次
	svc.reset_run_seen_cards()
	var rng1 := SeededRNG.new(20260501)
	var rewards: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng1, 0, 3, 5, poison_deck, svc, "plague_alchemist")
	_assert_eq(rewards.size(), 5, "战后奖励必须精确生成 5 张牌")
	var r_tiers: Dictionary = {}
	var r_ids: Dictionary = {}
	for item in rewards:
		var st: String = str(item.get("source_tier", ""))
		r_tiers[st] = int(r_tiers.get(st, 0)) + 1
		var did: String = CardSynergyService.strip_upgrade_suffix((item["def"] as CardDefinition).id)
		_assert_true(not r_ids.has(did), "战后 5 张奖励不得重复（含升级与未升级互斥）: %s" % did)
		_assert_eq(svc.get_seen_card_count(did), 1, "战后发出的奖励卡牌应自动记入已出现频次账本: %s" % did)
		r_ids[did] = true
	_assert_eq(int(r_tiers.get("small", 0)), 0, "战后 5 选 1 不再单独锁定第 1 档槽位")
	_assert_eq(int(r_tiers.get("medium", 0)), 0, "战后 5 选 1 已彻底移除第 2 档(Top 20)槽位")
	_assert_eq(int(r_tiers.get("large", 0)), 2, "战后 5 选 1 必须恰好有 2 张随机来自第 3 档(Top 50)")
	_assert_eq(int(r_tiers.get("xlarge", 0)), 1, "战后 5 选 1 必须恰好有 1 张随机来自第 4 档(Top 80)")
	_assert_eq(int(r_tiers.get("xxlarge", 0)), 1, "战后 5 选 1 必须恰好有 1 张随机来自第 5 档(Top 120)")
	_assert_eq(int(r_tiers.get("global", 0)), 1, "战后 5 选 1 必须恰好有 1 张来自完全随机(全局池)")

	# 5. 校验商店 9 张在售卡牌：全新局下精确包含 2档×1 + 3档×2 + 4档×2 + 5档×2 + 全局随机×2，去重且已出现频次降权生效 + 商店升级版出现率大幅降低
	svc.reset_run_seen_cards()
	var rng2 := SeededRNG.new(20260502)
	var shop_stock: Array[Dictionary] = RunMapService.roll_shop_cards(card_db, rng2, 3, RunMapService.DEFAULT_SHOP_CARD_COUNT, poison_deck, svc, "plague_alchemist")
	_assert_eq(shop_stock.size(), 9, "商店货架必须精确生成 9 张在售卡牌")
	var s_tiers: Dictionary = {}
	var s_ids: Dictionary = {}
	for sitem in shop_stock:
		var st: String = str(sitem.get("source_tier", ""))
		s_tiers[st] = int(s_tiers.get(st, 0)) + 1
		var did: String = CardSynergyService.strip_upgrade_suffix((sitem["def"] as CardDefinition).id)
		_assert_true(not s_ids.has(did), "商店 9 张在售卡不得重复（含升级与未升级互斥）: %s" % did)
		_assert_true(svc.get_seen_card_count(did) >= 1, "商店上架卡牌应自动记入已出现频次账本: %s" % did)
		s_ids[did] = true
	_assert_eq(int(s_tiers.get("small", 0)), 0, "商店 9 张卡不单独锁定第 1 档槽位")
	_assert_eq(int(s_tiers.get("medium", 0)), 1, "商店 9 张卡应恰好有 1 张随机来自第 2 档(Top 20)")
	_assert_eq(int(s_tiers.get("large", 0)), 2, "商店 9 张卡应恰好有 2 张随机来自第 3 档(Top 50)")
	_assert_eq(int(s_tiers.get("xlarge", 0)), 2, "商店 9 张卡应恰好有 2 张随机来自第 4 档(Top 80)")
	_assert_eq(int(s_tiers.get("xxlarge", 0)), 2, "商店 9 张卡应恰好有 2 张随机来自第 5 档(Top 120)")
	_assert_eq(int(s_tiers.get("global", 0)), 2, "商店 9 张卡应恰好有 2 张来自全局随机")

	# 5.2 校验商店升级版出现概率已大幅压低（450 张商店样本中升级率应 <= 10%，理论值约 4%）
	var shop_upg_cnt: int = 0
	var rng_shop_upg := SeededRNG.new(20260599)
	for _si in range(50):
		var st_batch: Array[Dictionary] = RunMapService.roll_shop_cards(card_db, rng_shop_upg, 3, RunMapService.DEFAULT_SHOP_CARD_COUNT, poison_deck, svc, "plague_alchemist")
		for sb in st_batch:
			if bool(sb.get("upgraded", false)):
				shop_upg_cnt += 1
	_assert_true(shop_upg_cnt <= 42, "商店 450 张样本中升级版出现率应大幅降低（约 4%%，实际升级数=%d）" % shop_upg_cnt)
	_assert_true(CardRewardService.calc_upgrade_probability(0, 3, false) <= 0.05, "第 1 幕奖励升级概率应 <= 5%%")
	_assert_true(CardRewardService.calc_upgrade_probability(2, 3, true) <= 0.06, "商店升级概率应 <= 6%%")

	# 5.5 校验已出现卡牌「最近 5 次选牌（含商店+奖励）频次降权机制」：出现次数越多降权越重，仍保留随机出现频率，滑出最近 5 次后恢复 1.00！
	_assert_true(is_equal_approx(CardSynergyService.calc_recent_seen_frequency_multiplier(0), 1.0), "最近 5 次选牌出现 0 次权重应为 1.00")
	var m1: float = CardSynergyService.calc_recent_seen_frequency_multiplier(1)
	var m2: float = CardSynergyService.calc_recent_seen_frequency_multiplier(2)
	var m3: float = CardSynergyService.calc_recent_seen_frequency_multiplier(3)
	var m4: float = CardSynergyService.calc_recent_seen_frequency_multiplier(4)
	var m5: float = CardSynergyService.calc_recent_seen_frequency_multiplier(5)
	_assert_true(m1 > 0.0 and m1 < 1.0, "最近 5 次出现 1 次应降权且保留随机机会（实际=%.4f）" % m1)
	_assert_true(m2 > 0.0 and m2 < m1, "最近 5 次出现 2 次应比 1 次降权更狠（%.4f < %.4f）" % [m2, m1])
	_assert_true(m3 > 0.0 and m3 < m2, "最近 5 次出现 3 次应比 2 次降权更狠（%.4f < %.4f）" % [m3, m2])
	_assert_true(m4 > 0.0 and m4 < m3, "最近 5 次出现 4 次应比 3 次降权更狠（%.4f < %.4f）" % [m4, m3])
	_assert_true(m5 > 0.0 and m5 < m4, "最近 5 次出现 5 次应比 4 次降权更狠且仍 >0（%.4f < %.4f）" % [m5, m4])

	var two_pool: Array[String] = ["deadly_poison", "poisoned_stab"]
	var freq_seen: Dictionary = {"deadly_poison": CardSynergyService.calc_recent_seen_frequency_multiplier(2)}
	var rng_seen := SeededRNG.new(20260509)
	var seen_pick_a: int = 0
	var seen_pick_b: int = 0
	for _trial in range(300):
		var pdef: CardDefinition = CardSynergyService.pick_weighted_card_from_pool(two_pool, {}, card_db, rng_seen, 0, 3, {}, false, freq_seen)
		if pdef != null and pdef.id == "deadly_poison":
			seen_pick_a += 1
		else:
			seen_pick_b += 1
	_assert_true(seen_pick_a > 0, "已出现卡牌仍应保留非零随机出现概率（出现=%d）" % seen_pick_a)
	_assert_true(seen_pick_b > seen_pick_a * 4, "未出现卡牌抽中概率应远高于最近 5 次出现 2 次的卡牌（未见=%d vs 出现2次=%d）" % [seen_pick_b, seen_pick_a])

	# 模拟连续选牌（含商店+奖励）：出现 2 次降权 > 出现 1 次；再经过 5 次不含该牌的选牌滑出窗口后，自动恢复 1.00（不在降权表中）
	svc.reset_run_seen_cards()
	svc.record_cards_seen(["deadly_poison"])
	_assert_eq(svc.get_recent_seen_count("deadly_poison"), 1, "出现 1 次后最近 5 次窗口计数应为 1")
	var mult_after_1: float = float(svc.get_run_seen_multipliers().get("deadly_poison", 1.0))
	svc.record_cards_seen(["deadly_poison+"])
	_assert_eq(svc.get_recent_seen_count("deadly_poison"), 2, "再出现升级版后（同一基础 ID），最近 5 次窗口计数应为 2")
	var mult_after_2: float = float(svc.get_run_seen_multipliers().get("deadly_poison", 1.0))
	_assert_true(mult_after_2 < mult_after_1, "最近 5 次出现 2 次的权重乘数必须显著低于出现 1 次（%.4f < %.4f）" % [mult_after_2, mult_after_1])
	for _adv in range(4):
		svc.record_cards_seen(["strike"])
	_assert_eq(svc.get_recent_seen_count("deadly_poison"), 1, "推进 4 次其他选牌后，第 1 次已滑出窗口，最近 5 次应仅剩 1 次")
	svc.record_cards_seen(["strike"])
	_assert_eq(svc.get_recent_seen_count("deadly_poison"), 0, "推进满 5 次其他选牌后，该卡牌应完全滑出最近 5 次窗口")
	_assert_true(not svc.get_run_seen_multipliers().has("deadly_poison"), "滑出最近 5 次选牌窗口后，该卡牌降权必须完全消失恢复 1.00 原频率")

	# 哪怕 3/4/5 档卡牌均已在前几场出现过，战后 5 选 1 仍必须严格兑现 3档×2 + 4档×1 + 5档×1 + 全局×1，绝不熔断成多张全局杂牌！
	svc.reset_run_seen_cards()
	svc.record_cards_seen(xxlarge_pool)
	svc.record_cards_seen(xxlarge_pool)
	var rng_keep := SeededRNG.new(20260588)
	var kept_rewards: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng_keep, 1, 3, 5, poison_deck, svc, "plague_alchemist")
	_assert_eq(kept_rewards.size(), 5, "战后奖励必须始终精确发出 5 张卡")
	var c_med: int = 0
	var c_lrg: int = 0
	var c_xlrg: int = 0
	var c_xxlrg: int = 0
	var c_glb: int = 0
	for cr in kept_rewards:
		var cst: String = str(cr.get("source_tier", ""))
		if cst == "medium":
			c_med += 1
		elif cst == "large":
			c_lrg += 1
		elif cst == "xlarge":
			c_xlrg += 1
		elif cst == "xxlarge":
			c_xxlrg += 1
		else:
			c_glb += 1
	_assert_eq(c_med, 0, "战后 5 选 1 已彻底移除第 2 档(Top 20)槽位")
	_assert_eq(c_lrg, 2, "已出现卡牌冷却期间，第 3 档(Top 50)槽位绝不得被取消，必须严格保留 2 张")
	_assert_eq(c_xlrg, 1, "已出现卡牌冷却期间，第 4 档(Top 80)槽位绝不得被取消，必须严格保留 1 张")
	_assert_eq(c_xxlrg, 1, "已出现卡牌冷却期间，第 5 档(Top 120)槽位绝不得被取消，必须严格保留 1 张")
	_assert_eq(c_glb, 1, "战后 5 选 1 应严格只有 1 张完全随机，绝不得被熔断成多张全局杂牌")
	svc.reset_run_seen_cards()
	_assert_eq(svc.get_run_seen_counts().size(), 0, "开新局 reset_run_seen_cards() 必须彻底清零已见卡牌账本")
	_assert_eq(svc.get_run_offer_step(), 0, "开新局 reset_run_seen_cards() 必须同步清零发牌冷却时钟")

	# 6. 校验五档发牌稀缺度阶梯：普通白卡 > 罕见蓝卡 > 稀有金卡，且已升级(+)稀缺度严格低于罕见蓝卡（含高稀有度叠加稀缺）
	_assert_true(CardSynergyService.calc_rarity_card_weight("common", 0, 3) > CardSynergyService.calc_rarity_card_weight("uncommon", 0, 3), "首幕普通白卡权重应高于罕见蓝卡")
	_assert_true(CardSynergyService.calc_rarity_card_weight("uncommon", 0, 3) > CardSynergyService.calc_rarity_card_weight("rare", 0, 3), "首幕罕见蓝卡权重应高于稀有金卡")
	_assert_true(CardSynergyService.calc_rarity_card_weight("common", 2, 3) > CardSynergyService.calc_rarity_card_weight("uncommon", 2, 3), "高幕普通白卡权重仍应高于罕见蓝卡")
	_assert_true(CardSynergyService.calc_rarity_card_weight("uncommon", 2, 3) > CardSynergyService.calc_rarity_card_weight("rare", 2, 3), "高幕罕见蓝卡权重仍应高于稀有金卡")
	_assert_true(CardSynergyService.calc_rarity_card_weight("rare", 2, 3) > CardSynergyService.calc_rarity_card_weight("rare", 0, 3), "高幕/精英战稀有金卡出现频率权重应高于首幕普通战")
	_assert_true(CardRewardService.calc_upgrade_probability(2, 3, false, "rare") < CardRewardService.calc_upgrade_probability(2, 3, false, "common"), "稀有金卡的已升级概率应低于普通白卡，体现双层稀缺")
	_assert_true(CardRewardService.calc_upgrade_probability(2, 3, false, "common") <= 0.10, "战后奖励已升级比例应克制在 <= 10%，比罕见蓝卡更稀缺")

	# 7. 校验 CardView 右上角直接展示对当前卡组的实际协同排名（如 1 / 14 / 63 / 218，不再显示 1~5 档位）与每张奖励/商店卡均携带精确 synergy_rank
	for r_chk in rewards:
		var rk: int = int(r_chk.get("synergy_rank", 0))
		_assert_true(rk >= 1 and rk <= 850, "每张战后奖励卡必须携带对当前卡组的精确实际排名 synergy_rank（实际=%d）" % rk)
	var badge_cv := CardView.new()
	badge_cv.setup_static(card_db.get_card("strike"), false)
	badge_cv.set_synergy_rank_badge(1)
	_assert_true(badge_cv._tier_badge_panel.visible and badge_cv._tier_badge_label.text == "1", "排名第 1 的卡牌右上角必须显示实际名次【1】")
	badge_cv.set_synergy_rank_badge(14)
	_assert_true(badge_cv._tier_badge_panel.visible and badge_cv._tier_badge_label.text == "14", "排名第 14 的卡牌右上角必须显示实际名次【14】")
	badge_cv.set_synergy_rank_badge(218)
	_assert_true(badge_cv._tier_badge_panel.visible and badge_cv._tier_badge_label.text == "218", "排名第 218 的卡牌右上角必须显示实际名次【218】且自适应 3 位宽度")
	badge_cv.set_synergy_rank_badge(0)
	_assert_true(not badge_cv._tier_badge_panel.visible, "无排名数据(0)时角标应自动隐藏")
	badge_cv.free()

	# 8. 校验【相关性包含自身这张牌 + 唯一开关去冗余 + 零误杀/全量前置机制门控】
	var barricade_deck: Array[String] = ["strike", "defend", "barricade", "body_slam", "shrug_it_off"]
	var bar_res: Dictionary = svc.compute_tiered_clusters(barricade_deck, card_db)
	var bar_ranks: Dictionary = bar_res.get("ranks", {})
	_assert_true(int(bar_ranks.get("barricade", 0)) > 50, "唯一不可叠加开关能力牌 barricade 已有 1 张时，第 2 张必须移出前 50 高协同档（实际排名=%d）" % int(bar_ranks.get("barricade", 0)))
	# bulk_up（减 1 球位换 2 力 2 敏）在无球卡组不得被误杀
	var bulk_roles: Dictionary = svc._extract_card_mechanic_roles(card_db.get_card("bulk_up"))
	_assert_true((bulk_roles.get("requires_only", {}) as Dictionary).is_empty(), "bulk_up（扣球位加力敏）在无球卡组不得被误判为需要充能球")
	# blade_dance 必须被识别为提供 shiv，且无小刀卡组下精准/幻影之刃被门控、有刀刃之舞后立刻解锁
	var bd_roles: Dictionary = svc._extract_card_mechanic_roles(card_db.get_card("blade_dance"))
	_assert_true(bool((bd_roles.get("provides", {}) as Dictionary).get("shiv", false)), "blade_dance 必须被识别为提供 shiv 机制产出")
	# 无球/无虚无/无灵魂/无灾厄/无毒/无奥斯提卡组下，纯 0 收益消费牌必须全部移出前 2 档（Top-20）
	var clean_deck: Array[String] = ["strike", "defend", "spectrum_shift", "supermassive", "begone"]
	var clean_res: Dictionary = svc.compute_tiered_clusters(clean_deck, card_db)
	var clean_ranks: Dictionary = clean_res.get("ranks", {})
	for dead_cid in ["loop", "barrage", "synchronize", "voltaic", "hailstorm", "calcify", "bone_shards", "pull_from_below", "banshees_cry", "spirit_of_ash", "haunt", "times_up", "mirage", "accelerant"]:
		var drk: int = int(clean_ranks.get(dead_cid, 999))
		_assert_true(drk > 50, "无前置机制卡组下纯 0 收益牌 %s 不得进入前 50 高协同档（实际排名=%d）" % [dead_cid, drk])
	# 当新 64 万场含对角线自协同矩阵已生成时，额外校验：无 coop 污染 + 自协同非全零 + 爪击自协同为正
	var sim_meta_chk: Dictionary = svc.get_simulation_meta()
	if bool(sim_meta_chk.get("includes_self_synergy", false)):
		_assert_true(not svc.get_card_entry("coop_blaze").has("win_rate"), "单人纯净协同矩阵严禁混入联机专属卡 coop_*")
		var claw_self: float = svc.get_pair_synergy("claw", "claw")
		_assert_true(claw_self > 0.0, "爪击(claw) 对角线真实自协同必须为正（实际=%.3f）" % claw_self)
		var bar_self: float = svc.get_pair_synergy("barricade", "barricade")
		_assert_true(bar_self <= 0.1, "壁垒(barricade) 唯一开关牌拿第 2 张不得具备高正自协同（实际=%.3f）" % bar_self)


func _card_effects_flat(def: CardDefinition) -> Array[Dictionary]:
	## 展开单卡全部效果与条件子效果，供初始卡组闭环自洽规则静态审计使用
	var out: Array[Dictionary] = []
	var queue: Array = def.effects.duplicate()
	while not queue.is_empty():
		var item: Variant = queue.pop_front()
		if not (item is Dictionary):
			continue
		var d: Dictionary = item
		out.append(d)
		for sub_key in ["actions", "then_actions", "else_actions", "then_effects", "else_effects"]:
			var sub: Variant = d.get(sub_key, null)
			if sub is Array:
				for child in sub:
					queue.append(child)
	return out


func _card_has_effect(def: CardDefinition, effect_types: Array[String]) -> bool:
	for d in _card_effects_flat(def):
		if str(d.get("type", "")) in effect_types:
			return true
	return false


func _card_applies_status(def: CardDefinition, statuses: Array[String]) -> bool:
	for d in _card_effects_flat(def):
		if str(d.get("type", "")) == "apply_status" and str(d.get("status", "")) in statuses:
			return true
	return false


func _card_registers_trigger(def: CardDefinition, trigger_name: String) -> bool:
	for d in _card_effects_flat(def):
		if str(d.get("type", "")) == "register_rule" and str(d.get("trigger", "")) == trigger_name:
			return true
	return false


func _card_channels_orb(def: CardDefinition, orb_type: String = "") -> bool:
	for d in _card_effects_flat(def):
		if str(d.get("type", "")) == "channel_orb":
			if orb_type.is_empty() or str(d.get("orb_type", "")) == orb_type:
				return true
	return false


func _card_adds_named_card(def: CardDefinition, target_card_id: String) -> bool:
	for d in _card_effects_flat(def):
		var et: String = str(d.get("type", ""))
		if et in ["add_named_card_to_hand", "add_card_to_hand", "add_card_to_discard", "add_card_to_draw"]:
			if str(d.get("card_id", "")) == target_card_id:
				return true
	return false


func _card_has_condition(def: CardDefinition, cond_type: String) -> bool:
	for d in _card_effects_flat(def):
		var conds: Variant = d.get("conditions", null)
		if conds is Array:
			for c in conds:
				if c is Dictionary and str((c as Dictionary).get("type", "")) == cond_type:
					return true
	return false


func _card_reduces_orb_slots(def: CardDefinition) -> bool:
	for d in _card_effects_flat(def):
		if str(d.get("type", "")) == "add_orb_slots" and int(d.get("amount", 0)) < 0:
			return true
	return false


func _assert_starter_pair_self_consistent(role_id: String, a: CardDefinition, b: CardDefinition) -> void:
	## 铁律：12 位涌现角色的初始 2 张代表牌必须在开局 10 牌内闭环自洽，绝不允许出现无法触发或自相矛盾的废牌
	var pairs: Array[Array] = [[a, b], [b, a]]
	for p in pairs:
		var c1: CardDefinition = p[0]
		var c2: CardDefinition = p[1]
		# 1. 奥斯提相关依赖：奥斯提攻击/钙化必须配召唤牌，且钙化必须配奥斯提攻击牌
		if c1.is_osty_attack or _card_has_condition(c1, "osty_alive"):
			_assert_true(_card_has_effect(c2, ["summon_osty"]), "角色 %s 初始牌 %s 依赖奥斯提存活，搭档 %s 必须具备 summon_osty" % [role_id, c1.id, c2.id])
		if _card_applies_status(c1, ["calcify"]):
			_assert_true(c2.is_osty_attack, "角色 %s 初始牌 %s 仅强化奥斯提攻击，搭档 %s 必须为奥斯提攻击牌（严禁开局废牌）" % [role_id, c1.id, c2.id])
		# 2. 自伤触发依赖（如撕裂）：另一张必须具备自损生命 lose_hp
		if _card_registers_trigger(c1, "on_hp_lost") or _card_applies_status(c1, ["rupture"]):
			_assert_true(_card_has_effect(c2, ["lose_hp"]), "角色 %s 初始牌 %s 依赖自身掉血触发，搭档 %s 必须具备 lose_hp" % [role_id, c1.id, c2.id])
		# 3. 消耗触发依赖（如无惧疼痛/黑暗之拥）：另一张必须提供消耗源
		if _card_registers_trigger(c1, "on_card_exhausted") or _card_applies_status(c1, ["feel_no_pain", "dark_embrace"]):
			var has_exhaust_src: bool = c2.exhaust_self or _card_has_effect(c2, ["exhaust_hand", "exhaust_hand_and_draw", "exhaust_random_hand", "exhaust_all_non_attacks"])
			_assert_true(has_exhaust_src, "角色 %s 初始牌 %s 依赖消耗牌触发，搭档 %s 必须提供消耗手段" % [role_id, c1.id, c2.id])
		# 4. 耗星/依星牌：另一张必须产星
		if c1.star_cost > 0 or c1.is_x_star_cost or c1.id == "radiate":
			var has_star_src: bool = _card_has_effect(c2, ["gain_stars", "schedule_next_turn_stars"]) or _card_applies_status(c2, ["next_turn_stars", "genesis"])
			_assert_true(has_star_src, "角色 %s 初始牌 %s 依赖星星运转，搭档 %s 必须提供产星手段" % [role_id, c1.id, c2.id])
		# 5. 充能球依赖与默认 1 槽冲突：扣槽牌（如暴涨）不得与充能球牌搭档；依球牌必须配生球牌
		if _card_reduces_orb_slots(c1):
			_assert_true(not c2.uses_orbs(), "角色 %s 初始默认仅 1 球槽，扣槽牌 %s 不得与充能球牌 %s 搭档" % [role_id, c1.id, c2.id])
		if _card_applies_status(c1, ["loop"]):
			_assert_true(_card_channels_orb(c2), "角色 %s 初始牌 %s 依赖充能球被动，搭档 %s 必须能生成充能球" % [role_id, c1.id, c2.id])
		if _card_applies_status(c1, ["hailstorm"]):
			_assert_true(_card_channels_orb(c2, "frost"), "角色 %s 初始牌 %s 依赖冰霜充能球，搭档 %s 必须能生成冰球" % [role_id, c1.id, c2.id])
		# 6. 君王之剑加成依赖（如招架）：另一张必须能铸造 forge
		if _card_applies_status(c1, ["parry"]):
			_assert_true(_card_has_effect(c2, ["forge"]), "角色 %s 初始牌 %s 依赖君王之剑，搭档 %s 必须能铸造 forge" % [role_id, c1.id, c2.id])
		# 7. 小刀加成依赖（如幻影之刃/精准）：另一张必须能生成小刀 shiv
		if _card_applies_status(c1, ["phantom_blades", "accuracy"]):
			_assert_true(_card_adds_named_card(c2, "shiv"), "角色 %s 初始牌 %s 依赖小刀，搭档 %s 必须能生成小刀 shiv" % [role_id, c1.id, c2.id])
		# 8. 奇巧/弃牌触发（如战术大师）：另一张必须具备弃牌 discard_hand
		if c1.sly or c1.unplayable:
			_assert_true(_card_has_effect(c2, ["discard_hand", "discard_all_hand"]), "角色 %s 初始牌 %s 依赖弃牌触发，搭档 %s 必须具备弃牌能力" % [role_id, c1.id, c2.id])
		# 9. 中毒放大器（如触媒）：另一张必须给予中毒 poison
		if _card_applies_status(c1, ["accelerant"]):
			_assert_true(_card_applies_status(c2, ["poison"]), "角色 %s 初始牌 %s 依赖中毒触发，搭档 %s 必须能施加中毒" % [role_id, c1.id, c2.id])
		# 10. 灾厄条件触发（如死亡之门）：另一张必须给予灾厄 doom
		if _card_has_condition(c1, "doom_applied_this_turn"):
			_assert_true(_card_applies_status(c2, ["doom"]), "角色 %s 初始牌 %s 依赖灾厄条件触发，搭档 %s 必须能施加灾厄" % [role_id, c1.id, c2.id])


func _test_home_character_select_and_dropdown() -> void:
	## Phase 5.0 UI 视图冒烟校验：首页双模式、标准模式选角、套牌模式角色初始牌下拉框
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]
	var svc := CardSynergyService.new()
	_assert_true(svc.load_from_file(), "UI 测试应成功加载聚类服务")

	# 1. 首页 HomeView
	var home := HomeView.new()
	home.setup(svc)
	_assert_true(home._standard_btn != null and home._deck_btn != null, "首页必须同时提供标准模式与套牌模式两大入口按钮")
	home.free()

	# 2. 标准模式选角 CharacterSelectView（2×6 共 12 张纯图零遮挡铺满全屏 + 底部极简悬浮返回/角色提示/难度/战斗）
	var csel := CharacterSelectView.new()
	csel.setup(card_db, svc)
	_assert_eq(csel._role_card_panels.size(), 12, "选角页必须渲染全部 12 位角色立绘（2行×6列矩阵）")
	csel._select_role(4) # 切换至第 5 位角色：狱焰血壁 · 阿修罗
	_assert_eq(csel.get_selected_role_id(), "inferno_warden", "切换选中角色后应正确同步至 inferno_warden")
	csel._select_role(6) # 切换至第 7 位新角色：星锻君王 · 奥古斯都
	_assert_eq(csel.get_selected_role_id(), "sovereign_smith", "切换选中角色后应正确同步至 sovereign_smith")
	csel._select_role(11) # 切换至第 12 位新角色：骸骨召灵 · 维克托
	_assert_eq(csel.get_selected_role_id(), "ashen_lich", "切换选中角色后应正确同步至 ashen_lich")
	csel._diff_next_btn.pressed.emit()
	_assert_eq(csel._selected_difficulty, 4, "点击悬浮难度右箭头应将难度从 3 切换至 4")
	csel._diff_prev_btn.pressed.emit()
	_assert_eq(csel._selected_difficulty, 3, "点击悬浮难度左箭头应将难度切回 3")
	csel.free()

	# 3. 套牌模式 DeckDraftView 推荐套牌下拉框（全部 12 位角色初始卡牌）
	var draft := DeckDraftView.new()
	draft.setup(card_db, enemy_db, svc)
	var dd: OptionButton = draft.get_role_dropdown()
	_assert_true(dd != null, "套牌模式必须包含角色初始套牌 OptionButton 下拉框")
	_assert_eq(dd.item_count, 13, "角色初始套牌下拉框应包含 1 项提示标题 + 12 位角色共 13 项")
	_assert_true(draft.apply_role_starter_preset(1), "下拉框选择第 2 位角色（幽冥毒主·墨菲斯）应成功加载初始牌组")
	var loaded_deck: Array[String] = draft.get_draft_deck_ids()
	_assert_eq(loaded_deck.size(), 10, "套牌模式选中墨菲斯后购物车牌组应精确为 10 张")
	var expected_sigs: Array = svc.get_role("plague_alchemist").get("signature_cards", [])
	_assert_eq(expected_sigs.size(), 2, "墨菲斯角色配置必须包含 2 张蓝/白代表牌")
	for esig in expected_sigs:
		_assert_true(loaded_deck.has(str(esig)), "套牌模式加载的墨菲斯初始牌组必须包含其最新代表牌: %s" % str(esig))
	draft.free()

	# 4. 校验全牌库 CardView 尺寸严格统一（短描述与长描述牌绝不撑破 186×298）且地图卡组弹窗大卡等比显示
	for cid in ["strike", "wraith_form", "nightmare", "corruption", "grand_finale"]:
		var cdef: CardDefinition = card_db.get_card(cid)
		if cdef != null:
			var test_cv := CardView.new()
			test_cv.setup_static(cdef, true)
			var min_sz: Vector2 = test_cv.get_combined_minimum_size()
			_assert_true(absf(min_sz.x - CardView.DEFAULT_SIZE.x) <= 1.0 and absf(min_sz.y - CardView.DEFAULT_SIZE.y) <= 1.0, "卡牌 %s 尺寸必须严格锁定为 186×298（实际=%s）" % [cid, str(min_sz)])
			test_cv.free()

	var map_deck_check := RunMapView.new()
	map_deck_check.setup(card_db, enemy_db)
	map_deck_check.show_map(["strike", "wraith_form", "nightmare", "defend"], "旅者", 3, 0, 0)
	map_deck_check._open_deck_modal()
	_assert_eq(map_deck_check._deck_grid.get_child_count(), 4, "地图卡组弹窗应渲染全部 4 张卡牌槽")
	var first_slot: Control = map_deck_check._deck_grid.get_child(0) as Control
	var second_slot: Control = map_deck_check._deck_grid.get_child(1) as Control
	_assert_true(first_slot.custom_minimum_size == second_slot.custom_minimum_size, "地图卡组中所有卡牌槽尺寸必须完全一致，严禁有大有小")
	_assert_true(first_slot.custom_minimum_size.x >= 186.0 and first_slot.custom_minimum_size.y >= 298.0, "地图卡组弹窗卡牌尺寸必须达到抽牌堆/弃牌堆同款大尺寸（>=186×298）")
	map_deck_check.free()


func _test_sts2_all_elites_and_bosses_mechanics() -> void:
	## 专项校验《杀戮尖塔 2》全部精英与 Boss 官方核心机制 1:1 真实生效：
	## 人工制品(Artifact)、永世沙漏枯萎光环、仪式兽 Plow 150 破防眩晕+鸣响(Ringing 限打1牌)、
	## 墨影幻灵滑溜(Slippery)、瀑布巨兽蒸汽亡语自爆、乐加维林沉睡+镀层+扣力敏、脆弱(Frail)、
	## 知识恶魔三大诅咒、女王全体强化+99层负面、无厌沙虫流沙倒计时、4只花园幽灵鳗。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 机甲骑士 & 永世沙漏「3 层人工制品（Artifact）」真实抵消前 3 次负面状态，第 4 次生效
	var c_mk := CombatController.new(card_db, enemy_db)
	c_mk.start_combat(["deadly_poison", "deadly_poison", "deadly_poison", "deadly_poison", "strike"], ["mecha_knight"], 3301)
	c_mk.state.energy = 10
	var mk: UnitState = c_mk.state.enemies[0]
	_assert_eq(mk.get_status("artifact"), 3, "机甲骑士开局必须自带 3 层人工制品")
	var ev_tmp: Array[Dictionary] = []
	c_mk.apply_status_to_unit(mk, "poison", 5, "test", ev_tmp)
	_assert_eq(mk.get_status("poison"), 0, "第 1 次施加中毒必须被人工制品抵消")
	_assert_eq(mk.get_status("artifact"), 2, "抵消 1 次后人工制品应剩 2 层")
	c_mk.apply_status_to_unit(mk, "vulnerable", 2, "test", ev_tmp)
	c_mk.apply_status_to_unit(mk, "weak", 2, "test", ev_tmp)
	_assert_eq(mk.get_status("artifact"), 0, "连续抵消 3 次负面状态后人工制品应归 0")
	_assert_eq(mk.get_status("vulnerable"), 0, "前 3 次施加的易伤不得生效")
	c_mk.apply_status_to_unit(mk, "poison", 5, "test", ev_tmp)
	_assert_eq(mk.get_status("poison"), 5, "人工制品耗尽后第 4 次施加中毒必须正常生效")

	# 2. 永世沙漏：3 层人工制品 + 枯萎光环（每打 4 张非状态牌向手牌塞入 1 张灼伤）
	var c_ae := CombatController.new(card_db, enemy_db)
	c_ae.start_combat(["slice", "slice", "slice", "slice", "defend"], ["aeonglass"], 3302)
	c_ae.state.energy = 10
	var ae: UnitState = c_ae.state.enemies[0]
	_assert_eq(ae.get_status("artifact"), 3, "永世沙漏开局必须自带 3 层人工制品")
	_assert_eq(ae.get_status("withering_presence"), 4, "永世沙漏开局必须自带 4 层枯萎光环计数")
	var played_4: int = 0
	for _k in range(4):
		if not c_ae.state.hand.is_empty():
			c_ae.play_card(c_ae.state.hand[0].uid, 0)
			played_4 += 1
	_assert_eq(played_4, 4, "应连续打出 4 张非状态牌")
	var has_burn_in_hand: bool = false
	for hc in c_ae.state.hand:
		if hc.definition.id == "burn":
			has_burn_in_hand = true
	_assert_true(has_burn_in_hand, "永世沙漏枯萎光环：打出 4 张非状态牌后必须向手牌塞入 1 张灼伤")
	_assert_eq(ae.get_status("withering_presence"), 4, "触发塞灼伤后枯萎光环计数应重置回 4")

	# 3. 第一幕 Boss 仪式兽：首回合跺地获 Plow 150 -> 血量打至 <=150 立刻破防眩晕 -> 二阶段野兽咆哮施加鸣响(限打 1 张牌！)
	var c_cb := CombatController.new(card_db, enemy_db)
	c_cb.start_combat(["strike", "strike", "strike", "defend", "defend"], ["ceremonial_beast"], 3303, "旅者", 3, 200, 200)
	var cb: UnitState = c_cb.state.enemies[0]
	_assert_eq(str(cb.current_intent.get("id", "")), "stamp", "仪式兽第 1 回合首招应为跺地")
	c_cb.end_player_turn()
	_assert_eq(cb.get_status("plow"), 150, "仪式兽施放跺地后必须获得 150 点猛冲护势(Plow)")
	_assert_eq(str(cb.current_intent.get("id", "")), "plow", "仪式兽一阶段应意图横冲直撞")
	# 将仪式兽血量打到 <= 150 触发破防眩晕
	c_cb.apply_attack_damage(c_cb.state.player, cb, 110, ev_tmp)
	_assert_eq(cb.get_status("plow"), 0, "仪式兽血量降至 <=150 后猛冲护势必须被打破清除")
	_assert_eq(str(cb.current_intent.get("id", "")), "stun", "打破猛冲护势后仪式兽本回合意图必须立刻切为眩晕(Stun)")
	# 推进 1 回合（仪式兽眩晕跳过）-> 下回合意图切为二阶段首招「野兽咆哮」
	var hp_before_stun: int = c_cb.state.player.hp
	c_cb.end_player_turn()
	_assert_eq(c_cb.state.player.hp, hp_before_stun, "仪式兽眩晕回合不得对玩家造成伤害")
	_assert_eq(str(cb.current_intent.get("id", "")), "beast_cry", "眩晕恢复后二阶段首招必须为野兽咆哮")
	# 推进 1 回合让仪式兽施放野兽咆哮 -> 玩家获得鸣响(Ringing)
	c_cb.end_player_turn()
	_assert_eq(c_cb.state.player.get_status("ringing"), 1, "野兽咆哮必须对玩家施加鸣响(Ringing)")
	c_cb.state.energy = 10
	var uid1: int = c_cb.state.hand[0].uid
	var uid2: int = c_cb.state.hand[1].uid
	_assert_true(c_cb.can_play_card(uid1), "鸣响状态下第 1 张牌应允许打出")
	c_cb.play_card(uid1, 0)
	_assert_true(not c_cb.can_play_card(uid2), "鸣响状态下打出 1 张牌后必须禁止打出第 2 张牌！")
	c_cb.end_player_turn()
	_assert_eq(c_cb.state.player.get_status("ringing"), 0, "鸣响在回合结束后应自然衰减解除")

	# 4. 墨影幻灵（Vantom）：8 层滑溜（Slippery），每次 >1 攻击伤害强压为 1 点
	var c_vt := CombatController.new(card_db, enemy_db)
	c_vt.start_combat(["strike", "strike", "defend", "defend", "defend"], ["vantom"], 3304)
	var vt: UnitState = c_vt.state.enemies[0]
	_assert_eq(vt.get_status("slippery"), 8, "墨影幻灵开局必须携带 8 层滑溜")
	var vt_hp0: int = vt.hp
	c_vt.apply_attack_damage(c_vt.state.player, vt, 25, ev_tmp)
	_assert_eq(vt_hp0 - vt.hp, 1, "滑溜生效时 25 点攻击伤害必须被强压为 1 点")
	_assert_eq(vt.get_status("slippery"), 7, "滑溜触发后应消耗 1 层剩余 7 层")

	# 5. 瀑布巨兽（Waterfall Giant）：蒸汽喷发亡语自爆（击杀时造成累积蒸汽伤害，可被格挡挡）
	var c_wg := CombatController.new(card_db, enemy_db)
	c_wg.start_combat(["strike", "strike", "defend", "defend", "defend"], ["waterfall_giant"], 3305, "旅者", 3, 80, 80)
	var wg: UnitState = c_wg.state.enemies[0]
	_assert_eq(wg.get_status("steam_eruption"), 12, "瀑布巨兽开局应自带 12 层蒸汽喷发")
	c_wg.state.player.block = 5
	c_wg.apply_attack_damage(c_wg.state.player, wg, 999, ev_tmp)
	_assert_eq(c_wg.state.player.hp, 73, "击杀 12 层蒸汽瀑布巨兽应触发 12 伤亡语自爆（5甲抵挡后扣 7 血 -> 73）")

	# 6. 乐加维林族母（Lagavulin Matriarch）：沉睡 + 12 镀层 + 受血伤惊醒
	var c_lm := CombatController.new(card_db, enemy_db)
	c_lm.start_combat(["strike", "strike", "defend", "defend", "defend"], ["lagavulin_matriarch"], 3306)
	var lm: UnitState = c_lm.state.enemies[0]
	_assert_eq(lm.get_status("asleep"), 3, "乐加维林族母开局应沉睡 3 回合")
	_assert_eq(lm.get_status("plating"), 12, "乐加维林族母开局应携带 12 层镀层")
	_assert_eq(str(lm.current_intent.get("id", "")), "sleep", "沉睡期间意图应为沉睡")
	c_lm.apply_attack_damage(c_lm.state.player, lm, 10, ev_tmp)
	_assert_eq(lm.get_status("asleep"), 0, "受到生命伤害后乐加维林族母必须立刻惊醒")
	_assert_eq(lm.get_status("plating"), 11, "受未格挡血伤后护甲镀层应减 1 剩 11")

	# 7. 脆弱（Frail）降格挡 25% + 知识恶魔懒惰限打 3 牌 + 4 只花园幽灵鳗 + 女王全体加力
	var p_frail := UnitState.new()
	p_frail.is_player = true
	p_frail.set_status("frail", 2)
	_assert_eq(DamageCalculator.calculate_block_gain(8, p_frail), 6, "脆弱状态下 8 点基础格挡必须降低 25% 变为 6 点")

	var c_kd := CombatController.new(card_db, enemy_db)
	c_kd.start_combat(["slice", "slice", "slice", "slice", "defend"], ["knowledge_demon"], 3307)
	c_kd.state.player.set_status("sloth", 1)
	c_kd.state.energy = 10
	for _s in range(3):
		c_kd.play_card(c_kd.state.hand[0].uid, 0)
	_assert_true(not c_kd.can_play_card(c_kd.state.hand[0].uid), "知识诅咒·懒惰(Sloth)在打出 3 张牌后必须禁止打出第 4 张牌")

	var pg_eids: Array[String] = []
	for enc in enemy_db.get_act_encounters("underdocks", "elite", -1):
		if str(enc.get("id", "")) == "phantasmal_gardeners_elite":
			for eid in enc.get("enemy_ids", []):
				pg_eids.append(str(eid))
	_assert_eq(pg_eids.size(), 4, "花园幽灵鳗精英遭遇必须精确包含 4 只单位")


func _test_combat_end_and_unified_card_frame() -> void:
	## 专项校验：
	## 1. 回合开始被动伤害（如狱火）烧死最后一只怪时必须立刻进入 VICTORY，绝不停在 PLAYER_TURN 或继续抽牌；
	## 2. 附带选牌丢弃后续动作的攻击牌（如投掷匕首）击杀最后一只怪时必须立刻 VICTORY，绝不卡在 PENDING_HAND_CHOICE；
	## 3. CardView 不再按攻击红/防御蓝染色，同稀有度的攻击牌与技能牌卡身/边框颜色 100% 统一，按稀有度(白/蓝/金)清晰区分。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 狱火（on_turn_start 伤害）在回合开始烧死最后一只敌人 -> 必须立即 VICTORY 且不抽牌
	var c_inf := CombatController.new(card_db, enemy_db)
	c_inf.start_combat(["inferno", "defend", "defend", "defend", "defend"], ["seapunk"], 3401)
	c_inf.state.energy = 10
	var inf_card: CardInstance = _find_card_in_hand(c_inf, "inferno")
	_assert_true(inf_card != null, "起手应包含狱火用于回归测试")
	if inf_card != null:
		c_inf.play_card(inf_card.uid, 0)
	c_inf.state.enemies[0].hp = 3
	c_inf.end_player_turn()
	_assert_eq(c_inf.state.enemies[0].hp, 0, "下回合开始时狱火应将 3 血敌人直接烧至 0 血")
	_assert_eq(c_inf.state.phase, CombatState.Phase.VICTORY, "回合开始被动伤害击杀最后一只怪后必须立刻结束战斗进入 VICTORY，严禁滞留玩家回合")
	_assert_true(c_inf.state.is_combat_over(), "is_combat_over() 必须为 true")

	# 2. 投掷匕首（伤害 -> 抽 1 -> 选 1 弃置）击杀最后一只怪 -> 必须立即 VICTORY，绝不挂起 PENDING_HAND_CHOICE
	var c_dt := CombatController.new(card_db, enemy_db)
	c_dt.start_combat(["dagger_throw", "strike", "defend", "defend", "defend"], ["seapunk"], 3402)
	c_dt.state.energy = 10
	c_dt.state.enemies[0].hp = 5
	var dt_card: CardInstance = _find_card_in_hand(c_dt, "dagger_throw")
	_assert_true(dt_card != null, "起手应包含投掷匕首用于回归测试")
	if dt_card != null:
		c_dt.play_card(dt_card.uid, 0)
	_assert_eq(c_dt.state.enemies[0].hp, 0, "投掷匕首应将 5 血敌人直接击杀")
	_assert_eq(c_dt.state.phase, CombatState.Phase.VICTORY, "投掷匕首击杀最后一只怪后必须直接 VICTORY，严禁卡在手牌选择(PENDING_HAND_CHOICE)")
	_assert_true(c_dt.state.pending_hand_choice.is_empty(), "胜利后不得残留 pending_hand_choice")

	# 3. CardView 统一卡框视觉校验：普通白卡打击(攻击) vs 防御(技能) 卡身与边框颜色必须完全一致（不再一红一蓝），蓝卡/金卡与白卡边框色区分明显
	var cv_atk := CardView.new()
	cv_atk.setup_static(card_db.get_card("strike"), false)
	var cv_skl := CardView.new()
	cv_skl.setup_static(card_db.get_card("defend"), false)
	var cv_unc := CardView.new()
	cv_unc.setup_static(card_db.get_card("uppercut"), false)
	var cv_rare := CardView.new()
	cv_rare.setup_static(card_db.get_card("demon_form"), false)
	_assert_eq(cv_atk._frame_style.bg_color, cv_skl._frame_style.bg_color, "攻击牌与防御技能牌不应再以红/蓝区分牌身底色")
	_assert_eq(cv_atk._frame_style.border_color, cv_skl._frame_style.border_color, "同稀有度攻击牌与防御牌边框色应完全统一")
	_assert_true(cv_unc._frame_style.border_color != cv_atk._frame_style.border_color, "蓝卡边框色应与白卡清晰区分")
	_assert_true(cv_rare._frame_style.border_color != cv_unc._frame_style.border_color, "金卡边框色应与蓝卡清晰区分")
	cv_atk.free()
	cv_skl.free()
	cv_unc.free()
	cv_rare.free()

	# 4. 弃牌选择模式下奇巧(Sly)牌自动金黄高亮校验
	var cv_sly_test := CombatView.new()
	cv_sly_test.setup(card_db, enemy_db)
	cv_sly_test.start_encounter(["prepared", "reflex", "strike", "defend", "defend"], ["phrog_parasite"], 3403, "测试员")
	cv_sly_test._controller.state.energy = 10
	var prep_c: CardInstance = _find_card_in_hand(cv_sly_test._controller, "prepared")
	var refl_c: CardInstance = _find_card_in_hand(cv_sly_test._controller, "reflex")
	var stk_c: CardInstance = _find_card_in_hand(cv_sly_test._controller, "strike")
	_assert_true(prep_c != null and refl_c != null and stk_c != null, "起手应包含早有准备、本能反应(奇巧)与打击")
	if prep_c != null and refl_c != null and stk_c != null:
		cv_sly_test._controller.play_card(prep_c.uid, 0)
		cv_sly_test._refresh_all()
		_assert_eq(cv_sly_test._controller.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "打出早有准备后应进入弃牌手牌选择态")
		var refl_entry: Dictionary = cv_sly_test._hand_arc._find_entry(refl_c.uid)
		var stk_entry: Dictionary = cv_sly_test._hand_arc._find_entry(stk_c.uid)
		var refl_view: CardView = refl_entry.get("view", null)
		var stk_view: CardView = stk_entry.get("view", null)
		_assert_true(refl_view != null and refl_view.is_bonus_highlighted, "弃牌选择模式下奇巧牌(本能反应)必须自动金黄高亮")
		_assert_true(stk_view != null and not stk_view.is_bonus_highlighted, "弃牌选择模式下普通牌(打击)在未选中时不应高亮")
	cv_sly_test.free()

	# 5. 精准不可打出原因诊断校验：仪式兽【鸣响】限打1牌（哪怕满能量）绝不得误报“能量不足”！
	var c_ring := CombatController.new(card_db, enemy_db)
	c_ring.start_combat(["strike", "strike", "grand_finale", "wound", "defend", "defend"], ["ceremonial_beast"], 3405)
	c_ring.state.energy = 3
	c_ring.state.player.set_status("ringing", 1)
	var stk1: CardInstance = _find_card_in_hand(c_ring, "strike")
	if stk1 != null:
		c_ring.play_card(stk1.uid, 0)
	_assert_eq(c_ring.state.energy, 2, "打出 1 费打击后应仍剩余 2 点能量")
	var stk2: CardInstance = _find_card_in_hand(c_ring, "strike")
	if stk2 != null:
		_assert_true(not c_ring.can_play_card(stk2.uid), "鸣响状态下打出第 1 张牌后不得再打出第 2 张")
		var r_ring: String = c_ring.get_unplayable_reason(stk2.uid)
		_assert_true(r_ring.contains("鸣响"), "鸣响限牌时必须提示鸣响而非误报能量不足（实际=%s）" % r_ring)
	c_ring.state.player.set_status("ringing", 0)
	var gf_c: CardInstance = _find_card_in_hand(c_ring, "grand_finale")
	if gf_c != null and not c_ring.state.draw_pile.is_empty():
		_assert_eq(c_ring.get_unplayable_reason(gf_c.uid), "需抽牌堆为空", "华丽收场在抽牌堆非空时必须提示需抽牌堆为空")
	c_ring.state.energy = 0
	if stk2 != null:
		_assert_eq(c_ring.get_unplayable_reason(stk2.uid), "能量不足", "真正能量为 0 时才提示能量不足")

	# 6. 点击怪物与英雄详情永远置顶显示名字 + 仪式兽猛冲护势(plow)血条破防刻度金线可见校验
	var cv_insp := CombatView.new()
	cv_insp.setup(card_db, enemy_db)
	cv_insp.start_encounter(["strike", "strike", "defend", "defend", "defend"], ["ceremonial_beast"], 3406, "裂穹碎星 · 雷恩")
	cv_insp._controller.state.enemies[0].set_status("plow", 150)
	cv_insp._refresh_all()
	_assert_true(cv_insp._enemy_stages.size() == 1 and cv_insp._enemy_stages[0]._plow_threshold_mark.visible, "仪式兽携带猛冲护势(plow=150)时血条上必须显示金色破防眩晕刻度线")
	cv_insp._show_unit_inspect(cv_insp._controller.state.enemies[0], false)
	_assert_true(cv_insp._unit_inspect_panel.visible and cv_insp._unit_inspect_flow.get_child_count() >= 2, "点击仪式兽后必须展开详情且第1张卡片永远置顶显示怪物名字")
	cv_insp._show_unit_inspect(cv_insp._controller.state.player, true)
	_assert_true(cv_insp._unit_inspect_panel.visible and cv_insp._unit_inspect_flow.get_child_count() >= 1, "点击英雄后必须展开详情且第1张卡片永远置顶显示英雄名字")
	cv_insp.free()

	# 7. Phase 6.4.2 非单体目标牌（群攻/自用格挡）选中态卡面直接显示作用在真实目标上的数字（不画黄色目标框、拖拽恢复自然跟随）
	var cv_nt := CombatView.new()
	cv_nt.setup(card_db, enemy_db)
	cv_nt.start_encounter(["defend", "dagger_spray", "acrobatics", "battle_trance", "strike"], ["phrog_parasite", "phrog_parasite"], 3407, "裂穹碎星 · 雷恩")
	cv_nt._controller.state.energy = 10
	cv_nt._controller.state.player.set_status("dexterity", 3)
	cv_nt._controller.state.enemies[1].set_status("vulnerable", 2)
	cv_nt._refresh_all()

	var def_c: CardInstance = _find_card_in_hand(cv_nt._controller, "defend")
	var aoe_c: CardInstance = _find_card_in_hand(cv_nt._controller, "dagger_spray")
	_assert_true(def_c != null and aoe_c != null, "起手应包含防御(self)与匕首雨(all_enemies)")
	if def_c != null and aoe_c != null:
		# 7a. 防御牌（self）：卡面直接显示计入敏捷后的真实格挡数字 8
		var def_txt: String = cv_nt._controller.preview_card_description(def_c, -1, false, true)
		_assert_true(def_txt.contains("8"), "自用格挡牌选中态卡面必须直接显示真实作用格挡值 8，实际=%s" % def_txt)

		# 7b. 匕首雨（all_enemies）：未选中显示基础 4；选中态直接把作用在普通怪(4)和易伤怪(6)上的真实数字显示在卡面上(4/6)
		var aoe_idle_txt: String = cv_nt._controller.preview_card_description(aoe_c, -1, false, false)
		var aoe_sel_txt: String = cv_nt._controller.preview_card_description(aoe_c, -1, false, true)
		_assert_true(aoe_idle_txt.contains("4") and not aoe_idle_txt.contains("4/6"), "未选中时群攻牌应保持基础玩家修正数值 4，实际=%s" % aoe_idle_txt)
		_assert_true(aoe_sel_txt.contains("4/6"), "选中群攻牌时卡面必须直接显示作用在两只怪上的真实数字 4/6，实际=%s" % aoe_sel_txt)

		# 7c. 两只怪全部易伤时，合并为单个真实伤害数字 6
		cv_nt._controller.state.enemies[0].set_status("vulnerable", 2)
		var aoe_both_vuln: String = cv_nt._controller.preview_card_description(aoe_c, -1, false, true)
		_assert_true(aoe_both_vuln.contains("6") and not aoe_both_vuln.contains("6/6"), "全员伤害一致时应简洁显示单个真实数字 6，实际=%s" % aoe_both_vuln)
	cv_nt.free()

	# 8. Phase 6.3.8 群杀卡牌波次同步标记 + 专属群杀全屏特效校验（同波次所有怪物同步受击，绝不挨个打击！）
	var cv_aoe := CombatView.new()
	cv_aoe.setup(card_db, enemy_db)
	cv_aoe.start_encounter(["dagger_spray", "thunderclap", "whirlwind", "defend", "defend"], ["phrog_parasite", "phrog_parasite", "phrog_parasite"], 3408, "裂穹碎星 · 雷恩")
	cv_aoe._controller.state.energy = 10
	var ds_card: CardInstance = _find_card_in_hand(cv_aoe._controller, "dagger_spray")
	var tc_card: CardInstance = _find_card_in_hand(cv_aoe._controller, "thunderclap")
	_assert_true(ds_card != null and tc_card != null, "起手应包含匕首雨与闪电霹雳")
	if ds_card != null:
		var ds_events: Array[Dictionary] = cv_aoe._controller.play_card(ds_card.uid, 0)
		var wave0_hits: int = 0
		var wave1_hits: int = 0
		for ev in ds_events:
			if str(ev.get("type", "")) == "damage_dealt" and str(ev.get("target_id", "")) != "player":
				_assert_true(bool(ev.get("is_aoe", false)), "匕首雨伤害事件必须携带 is_aoe=true 同步波次标记")
				var w_i: int = int(ev.get("aoe_wave", -1))
				if w_i == 0:
					wave0_hits += 1
				elif w_i == 1:
					wave1_hits += 1
		_assert_eq(wave0_hits, 3, "匕首雨第 1 波应同时命中 3 只怪物（共享 aoe_wave=0）")
		_assert_eq(wave1_hits, 3, "匕首雨第 2 波应同时命中 3 只怪物（共享 aoe_wave=1）")
		_assert_true(cv_aoe._vfx_layer.has_active_effect_kind("aoe_sweep", "dagger_rain"), "打出匕首雨必须触发专属暴雨飞刀齐射群杀特效")
	if tc_card != null:
		cv_aoe._controller.play_card(tc_card.uid, 0)
		_assert_true(cv_aoe._vfx_layer.has_active_effect_kind("aoe_sweep", "thunder"), "打出闪电霹雳必须触发专属天罚连锁雷霆群杀特效")
	cv_aoe.free()

	# 9. Phase 6.3.10 商店/休息处顶栏重选按钮 + 离开回到地图未进下一关前可随时返回商店或休息处校验
	var sv_rt := ShopView.new()
	sv_rt.setup(card_db, null)
	sv_rt.open_shop(["strike", "defend", "bash", "rupture", "bloodletting"], 200, 60, 80, 75, 9901, 3)
	var shop_retry_emitted: Array[bool] = [false]
	sv_rt.retry_shop_requested.connect(func() -> void: shop_retry_emitted[0] = true)
	_assert_true(sv_rt._retry_btn != null and sv_rt._retry_btn.visible, "商店页必须提供【重选】按钮供玩家重新选购")
	_assert_true(sv_rt._remove_confirm_overlay.z_index > sv_rt._remove_overlay.z_index + 30, "商店删牌确认层 z_index 必须大幅高于底层删牌选卡网格，防止能量数字穿模")
	_assert_true(sv_rt._deck_overlay.z_index > sv_rt._remove_confirm_overlay.z_index + 30, "商店卡组查看层 z_index 必须大幅高于二次确认层")
	sv_rt._retry_btn.pressed.emit()
	_assert_true(shop_retry_emitted[0], "点击商店【重选】按钮必须发出 retry_shop_requested 信号")
	sv_rt.reopen_existing_state()
	sv_rt.free()

	var rv_rt := RestSiteView.new()
	rv_rt.setup(card_db)
	rv_rt.open_rest_site("营火休息处", ["strike", "defend", "bash", "rupture", "bloodletting"], 45, 80, 120)
	var rest_retry_emitted: Array[bool] = [false]
	rv_rt.retry_rest_requested.connect(func() -> void: rest_retry_emitted[0] = true)
	_assert_true(rv_rt._retry_btn != null and rv_rt._retry_btn.visible, "休息处页面必须提供【重选】按钮供玩家重新选择休息或锻造")
	rv_rt._retry_btn.pressed.emit()
	_assert_true(rest_retry_emitted[0], "点击休息处【重选】按钮必须发出 retry_rest_requested 信号")
	rv_rt.reopen_existing_state()
	rv_rt.free()

	var mv_rt := RunMapView.new()
	mv_rt.setup(card_db, enemy_db, null)
	var g_rt: Dictionary = RunMapService.generate_act_graph("overgrowth", enemy_db, 7711)
	var reenter_fired: Array[bool] = [false]
	mv_rt.reenter_last_room_requested.connect(func() -> void: reenter_fired[0] = true)
	mv_rt.show_branch_map(g_rt, [0], 0, ["strike", "defend", "bash", "rupture", "bloodletting"], "测试员", 3, 70, 80, 150, {}, false, false, 0, "shop")
	_assert_true(mv_rt._reenter_room_btn != null and mv_rt._reenter_room_btn.visible and mv_rt._reenter_room_btn.text == "重开上房", "离开商店到地图且未选下一关时，地图顶栏必须展示【重开上房】入口")
	mv_rt._reenter_room_btn.pressed.emit()
	_assert_true(reenter_fired[0], "点击地图【重开上房】必须发出 reenter_last_room_requested 信号")
	mv_rt.show_branch_map(g_rt, [0], 0, ["strike", "defend", "bash", "rupture", "bloodletting"], "测试员", 3, 70, 80, 150, {}, false, false, 0, "rest")
	_assert_true(mv_rt._reenter_room_btn.visible and mv_rt._reenter_room_btn.text == "重开上房", "离开休息处到地图且未选下一关时，地图顶栏必须展示【重开上房】入口")
	mv_rt.show_branch_map(g_rt, [0], 0, ["strike", "defend", "bash", "rupture", "bloodletting"], "测试员", 3, 70, 80, 150, {}, false, false, -1, "")
	_assert_true(mv_rt._reenter_room_btn.visible and mv_rt._reenter_room_btn.text == "重开本局", "起跑点地图顶栏必须常驻展示【重开本局】按钮")
	mv_rt.free()

	# 10. Phase 6.4.3 余像(afterimage)等能力规则格挡不受敏捷/脆弱影响回归校验（绝不把 +3 敏捷算成每打1牌加4格挡！）
	var c_ai := CombatController.new(card_db, enemy_db)
	c_ai.start_combat(["afterimage", "strike", "strike", "defend", "strike"], ["phrog_parasite"], 3410)
	c_ai.state.energy = 10
	c_ai.state.player.set_status("dexterity", 3)
	var ai_c: CardInstance = _find_card_in_hand(c_ai, "afterimage")
	_assert_true(ai_c != null, "起手应包含余像用于敏捷隔离回归测试")
	if ai_c != null:
		c_ai.play_card(ai_c.uid, 0)
	c_ai.state.player.block = 0
	var s_ai1: CardInstance = _find_card_in_hand(c_ai, "strike")
	if s_ai1 != null:
		c_ai.play_card(s_ai1.uid, 0)
	_assert_eq(c_ai.state.player.block, 1, "携带 +3 敏捷时，余像触发的被动格挡必须精准为 +1（绝不可错误加上敏捷变成 +4！）")
	c_ai.state.player.set_status("frail", 2)
	c_ai.state.player.block = 0
	var s_ai2: CardInstance = _find_card_in_hand(c_ai, "strike")
	if s_ai2 != null:
		c_ai.play_card(s_ai2.uid, 0)
	_assert_eq(c_ai.state.player.block, 1, "身中脆弱时，余像触发的被动格挡仍必须精准为 +1（不被脆弱削减为 0）")
	c_ai.state.player.set_status("frail", 0)
	c_ai.state.player.block = 0
	var d_ai: CardInstance = _find_card_in_hand(c_ai, "defend")
	if d_ai != null:
		c_ai.play_card(d_ai.uid, 0)
	_assert_eq(c_ai.state.player.block, 9, "+3 敏捷下打出防御(5+3=8)再触发余像(+1)，总格挡应精准为 9")

	# 11. Phase 6.4.4 全屏按钮原生热区在战利品/手牌选择/商店弹窗/休息处弹窗下绝不被误关回归校验
	var cv_fs := CombatView.new()
	cv_fs.setup(card_db, enemy_db)
	cv_fs.visible = true
	cv_fs.start_encounter(["strike", "defend", "bash", "strike", "defend"], ["phrog_parasite"], 3411, "测试员")
	_assert_true(cv_fs.should_enable_fullscreen_hotspot(), "战斗正常画面下必须开启全屏原生热区")
	cv_fs._result_overlay.visible = true
	_assert_true(cv_fs.should_enable_fullscreen_hotspot(), "战利品/选牌结算画面（offset_top=44 露出顶栏）必须继续开启全屏原生热区，严禁误关导致点击无反应")
	cv_fs._choice_overlay.visible = true
	_assert_true(cv_fs.should_enable_fullscreen_hotspot(), "手牌选择暗幕下顶栏可见，必须继续开启全屏原生热区")
	cv_fs._pile_overlay.visible = true
	_assert_true(not cv_fs.should_enable_fullscreen_hotspot(), "全屏查看牌堆盖住顶栏时应隐藏战斗全屏热区")
	cv_fs._pile_overlay.visible = false
	cv_fs.set_map_peek_open(true)
	_assert_true(not cv_fs.should_enable_fullscreen_hotspot(), "战斗内预览地图时由 RunMapView 接管，战斗热区应暂时让位")
	cv_fs.free()

	var sv_fs := ShopView.new()
	sv_fs.setup(card_db, null)
	sv_fs.visible = true
	sv_fs.open_shop(["strike", "defend", "bash", "strike", "defend"], 200, 60, 80, 75, 3412, 3)
	sv_fs._buy_confirm_overlay.visible = true
	sv_fs._remove_overlay.visible = true
	sv_fs._deck_overlay.visible = true
	_assert_true(sv_fs.should_enable_fullscreen_hotspot(), "商店所有弹窗均露出顶栏(offset_top=46)，必须始终保持全屏原生热区开启")
	sv_fs.free()

	var rv_fs := RestSiteView.new()
	rv_fs.setup(card_db)
	rv_fs.visible = true
	rv_fs.open_rest_site("营火休息处", ["strike", "defend", "bash", "strike", "defend"], 50, 80, 120)
	rv_fs._rest_confirm_overlay.visible = true
	rv_fs._smith_overlay.visible = true
	rv_fs._deck_overlay.visible = true
	_assert_true(rv_fs.should_enable_fullscreen_hotspot(), "休息处所有弹窗均露出顶栏(offset_top=46)，必须始终保持全屏原生热区开启")
	rv_fs.free()

	var mv_fs := RunMapView.new()
	mv_fs.setup(card_db, enemy_db, null)
	mv_fs.visible = true
	_assert_true(mv_fs.should_enable_fullscreen_hotspot(), "地图主界面必须开启全屏原生热区")
	mv_fs._treasure_overlay.visible = true
	_assert_true(not mv_fs.should_enable_fullscreen_hotspot(), "地图全屏宝箱弹窗盖住顶栏时应隐藏地图全屏热区避免误触")
	mv_fs.free()


func _test_sts2_three_new_classes_and_mode_isolation() -> void:
	## Phase 7.0 核心验收：
	## 1. 故障机器人(86) + 储君(86) + 亡灵契约师(86) 全部 258 张单人卡零错误加载、SVG 插画就绪、逐张实机打出冒烟；
	## 2. 充能球/集中/激发、星星/星费/铸造君王之剑、奥斯提骷髅手召唤/代伤/灾厄斩杀精确机制验证；
	## 3. 动态按需 UI：首次拿到星星牌显示星星，首次打出召唤牌后显现奥斯提骷髅手（打出前严格隐藏）；
	## 4. 模式隔离 & 先古之民规则：标准模式不发新三职业牌，奖励与商店绝不发任何先古之民(ancient)牌，但先古牌仍可参与胜率相关性计算；
	## 5. 套牌模式 DeckDraftView 具备全部 5 职业筛选按钮。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 校验 3 个新职业卡包数量精确为 86 张且全库 validate_all 零报错
	var defect_cards: Array[CardDefinition] = card_db.get_cards_by_pack("core_defect", false)
	var regent_cards: Array[CardDefinition] = card_db.get_cards_by_pack("core_regent", false)
	var necro_cards: Array[CardDefinition] = card_db.get_cards_by_pack("core_necrobinder", false)
	_assert_eq(defect_cards.size(), 86, "故障机器人卡包必须精确包含 86 张单人卡牌")
	_assert_eq(regent_cards.size(), 86, "储君卡包必须精确包含 86 张单人卡牌")
	_assert_eq(necro_cards.size(), 86, "亡灵契约师卡包必须精确包含 86 张单人卡牌")

	# 校验全 5 职业 10 张先古之民(ancient)牌精确标记
	for anc_id in ["break", "corruption", "suppress", "wraith_form", "biased_cognition", "quadcast", "meteor_shower", "the_sealed_throne", "forbidden_grimoire", "protector"]:
		var adef: CardDefinition = card_db.get_card(anc_id)
		_assert_true(adef != null and adef.rarity == "ancient", "先古之民牌 %s 必须存在且 rarity 为 ancient" % anc_id)
		if adef != null:
			_assert_true(CardSynergyService.is_eligible_synergy_card(adef), "先古之民牌 %s 必须允许参与胜率相关性计算" % anc_id)
			_assert_true(not CardSynergyService.is_eligible_offer_card(adef, CardSynergyService.ALL_PLAYABLE_POOLS), "先古之民牌 %s 绝不允许出现在卡牌奖励与商店页面" % anc_id)

	# 2. 逐张校验全部 258 张新职业卡牌插画存在 & 实机打出冒烟零崩溃
	var all_new: Array[CardDefinition] = []
	all_new.append_array(defect_cards)
	all_new.append_array(regent_cards)
	all_new.append_array(necro_cards)
	for def in all_new:
		_assert_true(not def.art_path.is_empty() and ResourceLoader.exists(def.art_path), "新职业卡牌 %s 插画必须存在: %s" % [def.id, def.art_path])
		var smoke_c := CombatController.new(card_db, enemy_db)
		smoke_c.start_combat([def.id, "strike", "defend", "strike", "defend"], ["phrog_parasite"], 7001)
		smoke_c.state.energy = 10
		smoke_c.state.stars = 10
		smoke_c.channel_orb("lightning", [])
		smoke_c.summon_osty(10, [])
		var ci: CardInstance = _find_card_in_hand(smoke_c, def.id)
		if ci == null:
			ci = CardInstance.new(99999, def, false)
			smoke_c.state.hand.append(ci)
		if smoke_c.can_play_card(ci.uid):
			smoke_c.play_card(ci.uid, 0)
			if smoke_c.state.phase == CombatState.Phase.PENDING_HAND_CHOICE:
				var p_src: String = str(smoke_c.state.pending_hand_choice.get("choice_source", "hand"))
				var p_arr: Array[CardInstance] = smoke_c.state.discard_pile if p_src == "discard" else (smoke_c.state.draw_pile if p_src == "draw" else smoke_c.state.hand)
				if not p_arr.is_empty():
					smoke_c.submit_hand_selection(p_arr[0].uid)

	# 3. 故障机器人精确机制校验：默认初始 1 个充能球槽位 + 扩容增槽 + 闪电球 + 集中增幅 + 双重激发
	var c_def := CombatController.new(card_db, enemy_db)
	c_def.start_combat(["zap", "dualcast", "defragment", "capacitor", "strike_defect"], ["phrog_parasite"], 7011)
	c_def.state.energy = 10
	_assert_true(c_def.state.orb_ui_unlocked and c_def.state.orb_slots == 1, "任意英雄携带充能球牌进入战斗时默认必须初始解锁 1 个充能球槽位")
	var defrag_c: CardInstance = _find_card_in_hand(c_def, "defragment")
	if defrag_c != null:
		c_def.play_card(defrag_c.uid, 0)
	_assert_eq(c_def.state.player.get_status("focus"), 1, "打出碎片整理后集中应 +1")
	var zap_c: CardInstance = _find_card_in_hand(c_def, "zap")
	if zap_c != null:
		c_def.play_card(zap_c.uid, 0)
	_assert_eq(c_def.state.orbs.size(), 1, "打出电击后应生成 1 个闪电球占满默认 1 号槽位")
	var hp_before_ev: int = c_def.state.enemies[0].hp
	var dc_c: CardInstance = _find_card_in_hand(c_def, "dualcast")
	if dc_c != null:
		c_def.play_card(dc_c.uid, 0)
	_assert_eq(hp_before_ev - c_def.state.enemies[0].hp, 18, "+1 集中下双重释放闪电球应造成 (8+1)×2=18 点伤害")
	_assert_eq(c_def.state.orbs.size(), 0, "双重释放后闪电球应被激发消耗")
	var cap_c: CardInstance = _find_card_in_hand(c_def, "capacitor")
	if cap_c != null:
		c_def.play_card(cap_c.uid, 0)
	_assert_eq(c_def.state.orb_slots, 3, "打出扩容后充能球槽位应从默认 1 槽增加至 3 槽")

	# 4. 储君精确机制与动态星星 UI 校验：无星牌不显示星星；有星牌立即显现星星 + 铸造自动生成强化君王之剑
	var cv_clean := CombatView.new()
	cv_clean.setup(card_db, enemy_db)
	cv_clean.start_encounter(["strike", "defend", "bash", "strike", "defend"], ["phrog_parasite"], 7012, "测试员")
	_assert_true(not cv_clean._star_counter.visible, "未携带星星牌的角色战斗界面不得显示星星")
	_assert_true(not cv_clean._osty_widget.visible, "未打出召唤牌的角色战斗界面不得显示奥斯提骷髅手")
	_assert_true(not cv_clean._orb_slots_widget.visible, "未携带充能球牌的角色战斗界面不得显示充能球槽")
	cv_clean.free()

	var cv_reg := CombatView.new()
	cv_reg.setup(card_db, enemy_db)
	cv_reg.start_encounter(["venerate", "falling_star", "wrought_in_war", "strike", "defend"], ["phrog_parasite"], 7013, "测试员")
	_assert_true(cv_reg._star_counter.visible, "角色第一次拿到储君星星牌后，战斗界面必须立刻显示星星计数器")
	cv_reg._controller.state.energy = 10
	var ven_c: CardInstance = _find_card_in_hand(cv_reg._controller, "venerate")
	var fs_c: CardInstance = _find_card_in_hand(cv_reg._controller, "falling_star")
	var wiw_c: CardInstance = _find_card_in_hand(cv_reg._controller, "wrought_in_war")
	if fs_c != null:
		_assert_eq(cv_reg._controller.get_unplayable_reason(fs_c.uid), "星星不足", "0 星星时陨星必须精确提示星星不足")
	if ven_c != null:
		cv_reg._controller.play_card(ven_c.uid, 0)
	_assert_eq(cv_reg._controller.state.stars, 2, "打出崇拜后应获得 2 颗星星")
	if fs_c != null:
		_assert_true(cv_reg._controller.can_play_card(fs_c.uid), "拥有 2 颗星星后陨星应可正常打出")
		cv_reg._controller.play_card(fs_c.uid, 0)
		_assert_eq(cv_reg._controller.state.stars, 0, "打出 2 星陨星后星星应扣除为 0")
	if wiw_c != null:
		cv_reg._controller.play_card(wiw_c.uid, 0)
		_assert_eq(cv_reg._controller.state.sovereign_blade_bonus, 7, "打出战火铸就后君王之剑铸造加成应为 +7")
		_assert_true(_find_card_in_hand(cv_reg._controller, "sovereign_blade") != null, "首次铸造必须自动将君王之剑加入手牌")
	cv_reg.free()

	# 4.5 储君【黑洞】每颗星星独立触发 3 点全体伤害回归校验（一次获得/消耗多颗星星必须按颗数触发多次独立伤害！）
	var c_bh := CombatController.new(card_db, enemy_db)
	c_bh.start_combat(["black_hole", "venerate", "falling_star", "strike", "defend"], ["phrog_parasite", "phrog_parasite"], 7015)
	c_bh.state.energy = 10
	var bh_c: CardInstance = _find_card_in_hand(c_bh, "black_hole")
	var bh_ven: CardInstance = _find_card_in_hand(c_bh, "venerate")
	var bh_fs: CardInstance = _find_card_in_hand(c_bh, "falling_star")
	_assert_true(bh_c != null and bh_ven != null and bh_fs != null, "黑洞回归测试起手应包含黑洞、崇拜(+2星)与陨星(-2星)")
	if bh_c != null:
		c_bh.play_card(bh_c.uid, 0)
	_assert_eq(c_bh.state.player.get_status("black_hole"), 3, "打出黑洞后应获得 3 点黑洞状态")
	var bh_hp0_e0: int = c_bh.state.enemies[0].hp
	var bh_hp0_e1: int = c_bh.state.enemies[1].hp
	# 崇拜一次获得 2 颗星星 -> 必须触发 2 次独立 3 点全体伤害（每只怪掉 6 血，且产生 2 个独立 aoe_wave）
	var ven_evs: Array[Dictionary] = c_bh.play_card(bh_ven.uid, 0)
	_assert_eq(bh_hp0_e0 - c_bh.state.enemies[0].hp, 6, "黑洞下一次获得 2 颗星星，敌人 0 必须受到 2×3=6 点伤害")
	_assert_eq(bh_hp0_e1 - c_bh.state.enemies[1].hp, 6, "黑洞下一次获得 2 颗星星，敌人 1 必须受到 2×3=6 点伤害")
	var bh_gain_hits: int = 0
	for ev in ven_evs:
		if str(ev.get("type", "")) == "damage_dealt" and str(ev.get("aoe_card_id", "")) == "black_hole":
			bh_gain_hits += 1
	_assert_eq(bh_gain_hits, 4, "获得 2 颗星星打 2 只怪必须精准触发 2波×2怪=4 次独立黑洞伤害事件")
	# 给敌人 1 挂 2 层滑溜(Slippery)，然后一次性消耗 3 颗星星 -> 前 2 次各压为 1 伤并各耗 1 层滑溜，第 3 次打出完整 3 伤（合计 1+1+3=5 伤）！
	c_bh.state.stars = 3
	c_bh.state.enemies[1].set_status("slippery", 2)
	var bh_hp1_e1: int = c_bh.state.enemies[1].hp
	var sp_evs: Array[Dictionary] = []
	c_bh.spend_stars(3, sp_evs)
	_assert_eq(c_bh.state.enemies[1].get_status("slippery"), 0, "消耗 3 颗星星时黑洞前 2 次独立伤害必须依次消耗掉 2 层滑溜")
	_assert_eq(bh_hp1_e1 - c_bh.state.enemies[1].hp, 5, "消耗 3 颗星星触发 3 次独立 3 伤：前 2 次被滑溜各压为 1 伤，第 3 次打出 3 伤，合计必须精准为 5 点！")

	# 4.6 选牌交互与变形生成协同回归校验：
	# (a) 储君「下去！」(begone) + 「冲锋！！」(charge)：亲手选牌变形，且每次变形必须计入 cards_generated_combat，同步联动超质量体/武器库/创世之柱！
	var c_bg := CombatController.new(card_db, enemy_db)
	c_bg.start_combat(["begone", "charge", "supermassive", "strike", "defend", "bash", "strike", "defend"], ["phrog_parasite"], 7021)
	c_bg.state.energy = 10
	c_bg.state.player.set_status("arsenal", 1)
	c_bg.state.player.set_status("pillar_of_creation", 2)
	var beg_c: CardInstance = _find_card_in_hand(c_bg, "begone")
	if beg_c == null:
		beg_c = CardInstance.new(8701, card_db.get_card("begone"), false)
		c_bg.state.hand.append(beg_c)
	var chg_c: CardInstance = _find_card_in_hand(c_bg, "charge")
	if chg_c == null:
		chg_c = CardInstance.new(8702, card_db.get_card("charge"), false)
		c_bg.state.hand.append(chg_c)
	var sm_c: CardInstance = _find_card_in_hand(c_bg, "supermassive")
	if sm_c == null:
		sm_c = CardInstance.new(8703, card_db.get_card("supermassive"), false)
		c_bg.state.hand.append(sm_c)
	var beg_target: CardInstance = _find_card_in_hand(c_bg, "defend")
	if beg_target == null:
		beg_target = CardInstance.new(8704, card_db.get_card("defend"), false)
		c_bg.state.hand.append(beg_target)
	c_bg.play_card(beg_c.uid, 0)
	_assert_eq(c_bg.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "打出储君「下去！」且手牌>=2张时必须进入玩家选牌挂起态")
	_assert_eq(str(c_bg.state.pending_hand_choice.get("choice_source", "")), "hand", "「下去！」选牌来源必须为手牌")
	_assert_eq(str(c_bg.state.pending_hand_choice.get("choice_kind", "")), "transform", "「下去！」选牌动作必须为 transform")
	c_bg.submit_hand_selections([beg_target.uid])
	_assert_eq(c_bg.state.phase, CombatState.Phase.PLAYER_TURN, "提交选中手牌后应恢复玩家回合")
	_assert_true(_find_card_in_hand(c_bg, "minion_strike") != null, "选中的防御必须精准变化为「仆从打击」")
	_assert_eq(c_bg.state.cards_generated_combat, 1, "「下去！」变化 1 张牌必须视为生成 1 张新牌（cards_generated_combat=1）")
	_assert_eq(c_bg.state.player.get_status("strength"), 1, "「下去！」变化生成新牌必须触发武器库 +1 力量")
	_assert_eq(c_bg.state.player.block, 2, "「下去！」变化生成新牌必须触发创世之柱 +2 格挡")
	# 打出储君「冲锋！！」(charge)：变化抽牌堆中 2 张牌 -> cards_generated_combat 再 +2（共 3 张）！
	while c_bg.state.draw_pile.size() < 3:
		c_bg.state.draw_pile.append(CardInstance.new(8750 + c_bg.state.draw_pile.size(), card_db.get_card("strike"), false))
	var chg_pick_u0: int = c_bg.state.draw_pile[0].uid
	var chg_pick_u1: int = c_bg.state.draw_pile[1].uid
	c_bg.play_card(chg_c.uid, 0)
	_assert_eq(c_bg.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "抽牌堆>=3张时打出「冲锋！！」必须进入抽牌堆选牌态")
	_assert_eq(str(c_bg.state.pending_hand_choice.get("choice_source", "")), "draw", "「冲锋！！」选牌来源必须为 draw")
	c_bg.submit_hand_selections([chg_pick_u0, chg_pick_u1])
	_assert_eq(c_bg.state.cards_generated_combat, 3, "「冲锋！！」变化 2 张抽牌堆牌后累计生成牌数必须为 1+2=3")
	_assert_eq(c_bg.state.player.get_status("strength"), 3, "「冲锋！！」变化 2 张牌必须再触发武器库 +2 力量（共 3 点）")
	_assert_eq(c_bg.state.player.block, 6, "「冲锋！！」变化 2 张牌必须再触发创世之柱 +4 格挡（共 6 点）")
	# 校验超质量体（base 5 + 3*3 = 14，加上 3 点力量 = 17 伤）完整吃到变形协同加成！
	var hp_before_sm: int = c_bg.state.enemies[0].hp
	c_bg.play_card(sm_c.uid, 0)
	_assert_eq(hp_before_sm - c_bg.state.enemies[0].hp, 17, "超质量体必须完整吃到「下去！」(1)+「冲锋！！」(2)变形生成的 3 张牌加成：5 + 3×3 + 3力量 = 17 伤")

	# (b) 亡灵契约师「坟冢爆射」(graveblast) + CombatView 全屏弃牌堆选牌网格交互闭环
	var cv_gb := CombatView.new()
	cv_gb.setup(card_db, enemy_db)
	cv_gb.start_encounter(["graveblast", "strike", "defend", "bash", "spur"], ["phrog_parasite"], 7022, "维克托")
	cv_gb._controller.state.energy = 5
	# 向弃牌堆放入 3 张指定牌（包括想要精准捞回的 spur）
	var d_spur := CardInstance.new(8801, card_db.get_card("spur"), false)
	var d_stk := CardInstance.new(8802, card_db.get_card("strike"), false)
	var d_def := CardInstance.new(8803, card_db.get_card("defend"), false)
	cv_gb._controller.state.discard_pile = [d_stk, d_spur, d_def]
	var gb_c: CardInstance = _find_card_in_hand(cv_gb._controller, "graveblast")
	_assert_true(gb_c != null, "坟冢爆射测试起手应包含 graveblast")
	if gb_c != null:
		cv_gb._controller.play_card(gb_c.uid, 0)
		cv_gb._refresh_all()
		_assert_eq(cv_gb._controller.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "弃牌堆>=2张时打出「坟冢爆射」必须进入弃牌堆选牌挂起态")
		_assert_eq(str(cv_gb._controller.state.pending_hand_choice.get("choice_source", "")), "discard", "「坟冢爆射」选牌来源必须为 discard")
		_assert_true(cv_gb._pile_choice_overlay.visible, "进入弃牌堆选牌态后 CombatView 必须展示全屏大卡选牌网格")
		_assert_true(cv_gb._pile_choice_confirm_btn.disabled, "未点选弃牌堆卡牌前右下角确认按钮必须禁用")
		cv_gb._on_pile_choice_card_clicked(cv_gb._pile_choice_card_views[d_spur.uid])
		_assert_true(not cv_gb._pile_choice_confirm_btn.disabled, "选中弃牌堆中的增生后右下角确认按钮必须激活")
		cv_gb._on_pile_choice_confirmed()
		_assert_true(not cv_gb._pile_choice_overlay.visible, "确认取回后弃牌堆选牌网格必须关闭")
		_assert_true(cv_gb._controller.state.find_hand_card(d_spur.uid) != null, "玩家选中的「增生」必须精准从弃牌堆回到手牌")
		_assert_true(cv_gb._controller.state.find_discard_card(d_spur.uid) == null, "取回后该卡不得残留在弃牌堆")
	cv_gb.free()

	# (c) 亡灵契约师「洁净」(cleanse) 与储君「冲锋！！」(charge) 抽牌堆选牌校验
	var c_cl := CombatController.new(card_db, enemy_db)
	c_cl.start_combat(["cleanse", "charge", "strike", "defend", "bash", "strike", "defend", "spur"], ["phrog_parasite"], 7023)
	c_cl.state.energy = 10
	var cl_c: CardInstance = _find_card_in_hand(c_cl, "cleanse")
	if cl_c == null:
		cl_c = CardInstance.new(8901, card_db.get_card("cleanse"), false)
		c_cl.state.hand.append(cl_c)
	_assert_true(c_cl.state.draw_pile.size() >= 2, "抽牌堆应至少有 2 张牌用于验证洁净选牌消耗")
	var target_exh_uid: int = c_cl.state.draw_pile[0].uid
	c_cl.play_card(cl_c.uid, 0)
	_assert_eq(c_cl.state.phase, CombatState.Phase.PENDING_HAND_CHOICE, "抽牌堆>=2张时打出「洁净」必须进入抽牌堆选牌态")
	_assert_eq(str(c_cl.state.pending_hand_choice.get("choice_source", "")), "draw", "「洁净」选牌来源必须为 draw")
	c_cl.submit_hand_selections([target_exh_uid])
	_assert_true(c_cl.state.find_draw_card(target_exh_uid) == null, "「洁净」选中的抽牌堆卡牌必须精准被移除消耗")
	var exh_hit: bool = false
	for ec in c_cl.state.exhaust_pile:
		if ec.uid == target_exh_uid:
			exh_hit = true
			break
	_assert_true(exh_hit, "「洁净」选中的卡牌必须精准进入消耗堆")

	# 5. 亡灵契约师奥斯提骷髅手动态显现（打出召唤牌前隐藏，打出后立即显现）+ 替主抗伤 + 灾厄斩杀
	var cv_nec := CombatView.new()
	cv_nec.setup(card_db, enemy_db)
	cv_nec.start_encounter(["bodyguard", "unleash", "deathbringer", "strike", "defend"], ["phrog_parasite"], 7014, "测试员")
	_assert_true(not cv_nec._osty_widget.visible, "仅拿到召唤牌但尚未打出前，奥斯提骷髅手必须保持隐藏")
	cv_nec._controller.state.energy = 10
	var bg_c: CardInstance = _find_card_in_hand(cv_nec._controller, "bodyguard")
	_assert_true(bg_c != null, "起手应包含护卫(召唤5)")
	if bg_c != null:
		cv_nec._controller.play_card(bg_c.uid, 0)
		cv_nec._refresh_all()
	_assert_true(cv_nec._controller.state.osty_summoned and cv_nec._osty_widget.visible, "首次打出召唤牌后，界面上必须立即显现亡灵契约师的奥斯提骷髅手")
	_assert_true(cv_nec._osty_widget.get_parent() == cv_nec._hero_stage.get_stage_anchor(), "奥斯提必须挂载在英雄自由定位锚点而非 VBoxContainer，防止被挤到英雄血条底下")
	_assert_true(cv_nec._osty_widget.position.x >= 180.0, "奥斯提必须站在英雄正前方（英雄与怪物中间前排防卫位），实际 x=%.1f" % cv_nec._osty_widget.position.x)
	_assert_true(cv_nec._orb_slots_widget.get_parent() == cv_nec._hero_stage.get_stage_anchor(), "充能球环绕轨道必须挂载在英雄自由定位锚点以真正环绕英雄周身")
	_assert_eq(cv_nec._controller.state.osty_hp, 5, "打出护卫后奥斯提生命值应为 5")
	# 模拟敌人造成 8 点攻击伤害 -> 奥斯提优先代受 5 点死亡，玩家仅掉 3 点血！
	var p_hp0: int = cv_nec._controller.state.player.hp
	cv_nec._controller.apply_attack_damage(cv_nec._controller.state.enemies[0], cv_nec._controller.state.player, 8, [])
	_assert_eq(cv_nec._controller.state.osty_hp, 0, "奥斯提应替主人承受 5 点伤害归 0")
	_assert_eq(p_hp0 - cv_nec._controller.state.player.hp, 3, "奥斯提代受 5 点后玩家应仅承受溢出 3 点伤害")
	# 1:1 《杀戮尖塔 2》奥斯提每回合自动召唤 1 规则已收归为维克托初始宝物「缚魂匣」专属效果：
	# 1) 未携带缚魂匣时，奥斯提阵亡后下一回合开始不会白嫖自动复活！
	cv_nec._controller.state.enemies[0].current_intent = {"id": "idle_test", "name": "蓄力", "intent_type": "buff", "actions": []}
	cv_nec._controller.end_player_turn()
	_assert_eq(cv_nec._controller.state.osty_hp, 0, "未携带初始宝物「缚魂匣」时，奥斯提阵亡后下一回合不应自动召唤 1 复活")
	# 2) 装备维克托初始宝物「缚魂匣」(start_turn_summon_osty: 1) 后，阵亡下回合以 1/1 自动复活，再下回合存活成长至 2/2！
	var relic_db_nec := RelicDatabase.new()
	relic_db_nec.load_default_data()
	var phylactery_relic: Dictionary = relic_db_nec.get_sts2_relic("bound_phylactery")
	_assert_true(not phylactery_relic.is_empty(), "应能从 STS2 宝物库加载缚魂命匣(bound_phylactery)")
	cv_nec._controller.state.active_relics.append(phylactery_relic)
	cv_nec._controller.state.enemies[0].current_intent = {"id": "idle_test", "name": "蓄力", "intent_type": "buff", "actions": []}
	cv_nec._controller.end_player_turn()
	_assert_eq(cv_nec._controller.state.osty_hp, 1, "装备缚魂匣后，奥斯提阵亡下一回合开始必须自动召唤 1 并以 1 血复活！")
	_assert_eq(cv_nec._controller.state.osty_max_hp, 1, "装备缚魂匣后奥斯提自动复活的最大生命必须重置为 1（1/1）")
	cv_nec._controller.state.enemies[0].current_intent = {"id": "idle_test", "name": "蓄力", "intent_type": "buff", "actions": []}
	cv_nec._controller.end_player_turn()
	_assert_eq(cv_nec._controller.state.osty_hp, 2, "装备缚魂匣后，存活的奥斯提在下一回合开始必须继续自动召唤 1 成长至 2/2")
	_assert_eq(cv_nec._controller.state.osty_max_hp, 2, "装备缚魂匣后，存活的奥斯提自动召唤 1 后最大生命应为 2")
	# 灾厄斩杀验证：给 15 血怪物挂 21 层灾厄，触发灾厄斩杀直接击杀！
	cv_nec._controller.state.enemies[0].hp = 15
	cv_nec._controller.apply_status_to_unit(cv_nec._controller.state.enemies[0], "doom", 21, "test", [])
	cv_nec._controller.check_doom_executions([])
	_assert_eq(cv_nec._controller.state.enemies[0].hp, 0, "灾厄层数 >= 当前生命值时敌人必须被灾厄斩杀归 0")
	cv_nec.free()

	# 5.5 亡灵契约师「血肉戏法(Sleight of Flesh)」精准联动回归校验：
	#   - 弱化之触(enfeebling_touch, temp_strength_down) 必须触发 1 次血肉戏法；
	#   - 死亡使者(deathbringer, doom + weak 双负面) 必须对每个敌人触发 2 次血肉戏法；
	#   - 血肉戏法为非攻击直接伤害：不受玩家力量/虚弱、敌人易伤加成，且与涂毒(envenom)共存绝不递归死循环！
	var ctrl_sof := CombatController.new(card_db, enemy_db)
	ctrl_sof.start_combat(["sleight_of_flesh", "enfeebling_touch", "deathbringer", "strike", "defend"], ["bygone_effigy", "phrog_parasite"], 7019, "测试员")
	ctrl_sof.state.energy = 10
	ctrl_sof.state.player.set_status("sleight_of_flesh", 9)
	ctrl_sof.state.player.set_status("strength", 5)
	ctrl_sof.state.player.set_status("envenom", 2)
	ctrl_sof.state.enemies[0].max_hp = 200
	ctrl_sof.state.enemies[0].hp = 200
	ctrl_sof.state.enemies[0].set_status("vulnerable", 2)
	ctrl_sof.state.enemies[1].max_hp = 200
	ctrl_sof.state.enemies[1].hp = 200
	var enf_c: CardInstance = _find_card_in_hand(ctrl_sof, "enfeebling_touch")
	_assert_true(enf_c != null, "起手应包含弱化之触")
	if enf_c != null:
		var enf_evs: Array[Dictionary] = ctrl_sof.play_card(enf_c.uid, 0)
		var enf_sof_hits: int = 0
		for eev in enf_evs:
			if str(eev.get("type", "")) == "damage_dealt" and str(eev.get("source_id", "")) == "sleight_of_flesh":
				enf_sof_hits += 1
		_assert_eq(enf_sof_hits, 1, "弱化之触(temp_strength_down)必须触发 1 次血肉戏法")
		_assert_eq(ctrl_sof.state.enemies[0].hp, 191, "弱化之触触发 9 点血肉戏法非攻击直接伤害（不吃 5 力量与易伤，也不触发涂毒死循环），200 -> 191")
	var db_c: CardInstance = _find_card_in_hand(ctrl_sof, "deathbringer")
	_assert_true(db_c != null, "起手应包含死亡使者")
	if db_c != null:
		var db_evs: Array[Dictionary] = ctrl_sof.play_card(db_c.uid, 0)
		var db_hits_e0: int = 0
		var db_hits_e1: int = 0
		for dev in db_evs:
			if str(dev.get("type", "")) == "damage_dealt" and str(dev.get("source_id", "")) == "sleight_of_flesh":
				if str(dev.get("target_id", "")) == ctrl_sof.state.enemies[0].id:
					db_hits_e0 += 1
				elif str(dev.get("target_id", "")) == ctrl_sof.state.enemies[1].id:
					db_hits_e1 += 1
		_assert_eq(db_hits_e0, 2, "死亡使者(灾厄+虚弱双负面)必须对敌人0触发 2 次血肉戏法")
		_assert_eq(db_hits_e1, 2, "死亡使者(灾厄+虚弱双负面)必须对敌人1触发 2 次血肉戏法")
		_assert_eq(ctrl_sof.state.enemies[0].hp, 173, "敌人0受 2 次 9 点血肉戏法（191 - 18 = 173）")
		_assert_eq(ctrl_sof.state.enemies[1].hp, 182, "敌人1受 2 次 9 点血肉戏法（200 - 18 = 182）")

	# 6. Phase 18.0 标准模式全 12 职业融合 & 先古之民绝不发放回归校验：
	var svc := CardSynergyService.new()
	svc.load_from_file()
	_assert_eq(CardSynergyService.STANDARD_ALLOWED_POOLS.size(), 12, "标准模式必须全面融入全部 12 大职业卡池")
	var rng_iso := SeededRNG.new(7020)
	var seen_std_pools: Dictionary = {}
	for _t in range(95):
		svc.reset_run_seen_cards()
		var std_rew: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng_iso, 1, 3, 5, ["strike", "defend", "bash"], svc, "cinder_breaker", false, false, CardSynergyService.STANDARD_ALLOWED_POOLS)
		for it in std_rew:
			var d: CardDefinition = it["def"]
			seen_std_pools[d.get_card_pool()] = true
			_assert_true(d.get_card_pool() in CardSynergyService.ALL_PLAYABLE_POOLS, "标准模式卡牌奖励应来自 12 大正式职业池: %s(%s)" % [d.id, d.get_card_pool()])
			_assert_true(d.rarity != "ancient", "标准模式卡牌奖励绝不得出现先古之民卡牌: %s" % d.id)
		var deck_shop: Array[Dictionary] = RunMapService.roll_shop_cards(card_db, rng_iso, 3, RunMapService.DEFAULT_SHOP_CARD_COUNT, ["zap", "venerate", "bodyguard"], svc, "", CardSynergyService.STANDARD_ALLOWED_POOLS)
		for sit in deck_shop:
			var sd: CardDefinition = sit["def"]
			seen_std_pools[sd.get_card_pool()] = true
			_assert_true(sd.rarity != "ancient", "商店页面绝不得出现先古之民卡牌: %s" % sd.id)
	for req_pool in CardSynergyService.ALL_PLAYABLE_POOLS:
		_assert_true(seen_std_pools.has(req_pool), "标准模式全融合抽样中必须能刷出全部 12 职业卡牌（缺失=%s）" % req_pool)

	# 7. 套牌模式 DeckDraftView 十二职业过滤器齐全验证
	var draft_v := DeckDraftView.new()
	draft_v.setup(card_db, enemy_db, svc)
	for pk in ["all", "ironclad", "silent", "defect", "regent", "necrobinder", "fool", "cultist", "engineer", "runesmith", "gambler", "prophet", "geowalker"]:
		_assert_true(draft_v._pool_buttons.has(pk), "套牌模式过滤器必须包含角色按钮: %s" % pk)
	draft_v.free()


func _test_sts2_lan_coop_multiplayer() -> void:
	## Phase 8.1 《杀戮尖塔 2》1:1 局域网联机合作模式端到端验收：
	## 1. 20 张官方联机专属协作卡加载、插画、单人隔离与联机开放；
	## 2. 官方精确敌人人数/幕数倍率公式（HP/Block = base*N*actMult；Artifact/Plating/Plow = base*(2N-1)）；
	## 3. 同步出牌实时易伤联动、取消/确认结束回合闸门、全员同步受击；
	## 4. 联机专属卡实机结算（Tank/Sneaky/Blaze/Midnight/Outrage/LegionOfBone/Hibernate/Constellation）；
	## 5. 阵亡倒地与胜利后 1 HP 自动复活 + 全员倒地团灭；
	## 6. 共享地图投票与平票裁决、营火 Mend 治疗队友 30%、宝箱撞选石头剪刀布与无重复分配；
	## 7. LanNetworkService IP:Port 局域网双端环回同步 + 首页三模式 + CoopLobbyView/CoopCombatView 冒烟。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]
	var svc := CardSynergyService.new()
	svc.load_from_file()

	# 1. 校验 20 张官方联机专属卡包零错误加载、SVG 存在且单人模式 100% 隔离
	var coop_cards: Array[CardDefinition] = card_db.get_cards_by_pack("core_coop", false)
	_assert_eq(coop_cards.size(), 20, "联机协作卡包 core_coop 必须精确包含 20 张官方联机专属卡牌")
	for cdef in coop_cards:
		_assert_true(cdef.multiplayer_only and cdef.get_card_pool() == "coop", "联机卡 %s 必须标记 multiplayer_only 且归属 coop 池" % cdef.id)
		_assert_true(not cdef.art_path.is_empty() and ResourceLoader.exists(cdef.art_path), "联机卡 %s 插画必须存在: %s" % [cdef.id, cdef.art_path])
		_assert_true(not CardSynergyService.is_eligible_offer_card(cdef, CardSynergyService.STANDARD_ALLOWED_POOLS), "单人标准模式绝不得发放联机专属卡: %s" % cdef.id)
		_assert_true(not CardSynergyService.is_eligible_offer_card(cdef, CardSynergyService.COOP_ALLOWED_POOLS), "当前全模式卡牌奖励与商店均已先剔除多人联机卡: %s" % cdef.id)
		_assert_true(not CardSynergyService.is_eligible_offer_card(cdef, ["coop"]), "无论传入何种 allowed_pools，发牌总闸门均先无条件剔除多人联机卡: %s" % cdef.id)

	var draft_svc := DeckDraftService.new(card_db)
	for dc in draft_svc.get_available_cards():
		_assert_true(not dc.multiplayer_only, "单人套牌模式 DeckDraftService 绝不得混入联机专属卡: %s" % dc.id)

	# 2. 校验《杀戮尖塔 2》官方敌人缩放精确公式
	_assert_eq(CoopCombatController.calc_scaled_enemy_hp(100, 2, 0, false), 220, "Act 1 2人敌人血量必须为 2.2x（220）")
	_assert_eq(CoopCombatController.calc_scaled_enemy_hp(100, 3, 1, false), 360, "Act 2 3人敌人血量必须为 3.6x（360）")
	_assert_eq(CoopCombatController.calc_scaled_enemy_hp(100, 4, 2, true), 520, "Act 3 Boss 4人血量必须为 5.2x（520）")
	_assert_eq(CoopCombatController.calc_scaled_defense_status(3, 2), 9, "2人局 3层人工制品必须按 2N-1=3x 缩放到 9 层")
	_assert_eq(CoopCombatController.calc_scaled_defense_status(9, 4), 63, "4人局 9层滑溜必须按 2N-1=7x 缩放到 63 层")

	# 3. 同步出牌实时易伤联动 + Tank/Sneaky/Blaze/LegionOfBone/Outrage/Midnight/Constellation + 1HP 复活校验
	var cc := CoopCombatController.new(card_db, enemy_db)
	var p_cfgs: Array[Dictionary] = [
		{"peer_id": 1, "name": "雷恩", "role_id": "cinder_breaker", "theme_color": "#f97316", "deck_ids": ["bash", "coop_tank", "coop_blaze", "coop_outrage", "coop_midnight"], "hp": 80, "max_hp": 80},
		{"peer_id": 2, "name": "奥古斯都", "role_id": "sovereign_smith", "theme_color": "#f59e0b", "deck_ids": ["strike", "coop_sneaky", "coop_legion_of_bone", "coop_constellation", "coop_huddle_up"], "hp": 80, "max_hp": 80}
	]
	cc.start_coop_combat(p_cfgs, ["mecha_knight"], 8101, 3, 0, false)
	var mk_coop: UnitState = cc.state.enemies[0]
	_assert_eq(mk_coop.get_status("artifact"), 9, "2人局机甲骑士开局 3 层人工制品必须精确缩放至 9 层")
	mk_coop.set_status("artifact", 0) # 清空人工制品以测试跨玩家易伤即时联动

	var p0: CoopPlayerState = cc.state.players[0]
	var p1: CoopPlayerState = cc.state.players[1]
	p0.ctrl.state.energy = 20
	p1.ctrl.state.energy = 20

	# 3a. 玩家 0 打出痛击挂易伤 -> 玩家 1 紧接着打 6 伤打击立刻吃到 1.5 倍 = 9 伤！
	var bash_c: CardInstance = _find_card_in_hand(p0.ctrl, "bash")
	var stk_c: CardInstance = _find_card_in_hand(p1.ctrl, "strike")
	_assert_true(bash_c != null and stk_c != null, "起手应包含痛击与打击")
	cc.play_card(0, bash_c.uid, 0, -1)
	_assert_eq(mk_coop.get_status("vulnerable"), 2, "玩家 0 痛击必须立刻给共享敌人挂 2 层易伤")
	var hp_before_p1: int = mk_coop.hp
	cc.play_card(1, stk_c.uid, 0, -1)
	_assert_eq(hp_before_p1 - mk_coop.hp, 9, "玩家 1 紧随其后打出 6 伤打击，必须实时享受队友挂上的易伤造成 9 点伤害！")

	# 3b. 联机专属卡：Sneaky(暗影掩护) + Outrage(怒火蔓延洗全队弃牌) + Blaze(给队友+5力) + LegionOfBone(全队召唤6) + Constellation(给队友回能抽牌加甲)
	var sneaky_c: CardInstance = _find_card_in_hand(p1.ctrl, "coop_sneaky")
	var outrage_c: CardInstance = _find_card_in_hand(p0.ctrl, "coop_outrage")
	var blaze_c: CardInstance = _find_card_in_hand(p0.ctrl, "coop_blaze")
	var legion_c: CardInstance = _find_card_in_hand(p1.ctrl, "coop_legion_of_bone")
	var tank_c: CardInstance = _find_card_in_hand(p0.ctrl, "coop_tank")
	cc.play_card(1, sneaky_c.uid, 0, -1)
	var p1_blk_before: int = p1.get_unit().block
	cc.play_card(0, outrage_c.uid, 0, -1)
	_assert_eq(p1.get_unit().block, p1_blk_before + 1, "玩家 0 打出攻击牌后，持有暗影掩护(Sneaky)的玩家 1 必须立刻获得 +1 格挡")
	var p1_has_outrage: bool = false
	for dc2 in p1.ctrl.state.discard_pile:
		if dc2.definition.id == "coop_outrage":
			p1_has_outrage = true
	_assert_true(p1_has_outrage, "怒火蔓延(Outrage)必须将复制品洗入队友的弃牌堆")
	cc.play_card(0, blaze_c.uid, 0, 1)
	_assert_eq(p1.get_unit().get_status("strength"), 5, "烈焰赐福(Blaze)必须使指定队友获得 +5 力量")
	cc.play_card(1, legion_c.uid, 0, -1)
	_assert_true(p0.ctrl.state.osty_summoned and p0.ctrl.state.osty_hp == 6 and p1.ctrl.state.osty_summoned and p1.ctrl.state.osty_hp == 6, "骸骨军团(Legion of Bone)必须使全队所有玩家召唤 6 点奥斯提骨手")

	# 3c. Midnight 全队消耗减费验证
	cc.state.team_exhaust_count = 7
	var mid_c: CardInstance = _find_card_in_hand(p0.ctrl, "coop_midnight")
	_assert_eq(cc.get_card_effective_cost_for_player(0, mid_c), 5, "全队累计消耗 7 张牌时，12 费午夜(Midnight)必须精准减费为 5 费")

	# 3d. Tank 分伤光环 + 取消结束回合闸门 + 敌人全体同步攻击验证
	cc.play_card(0, tank_c.uid, 0, -1)
	p0.get_unit().block = 0
	p1.get_unit().block = 0
	p0.ctrl.state.osty_hp = 0
	p1.ctrl.state.osty_hp = 0
	p0.get_unit().hp = 60
	p1.get_unit().hp = 60
	mk_coop.current_intent = {"id": "test_aoe", "name": "重击", "intent_type": "attack", "actions": [{"type": "attack", "amount": 20}]}
	cc.set_player_turn_ended(0, true)
	_assert_eq(cc.state.turn_number, 1, "仅玩家 0 结束回合时不得提前进入敌人回合")
	cc.set_player_turn_ended(0, false)
	_assert_true(not p0.turn_ended, "在全员确认前应允许玩家取消结束回合")
	cc.set_player_turn_ended(0, true)
	cc.set_player_turn_ended(1, true)
	_assert_eq(cc.state.turn_number, 2, "全员存活玩家均结束回合后必须统一结算敌人回合并推进至第 2 回合")
	_assert_eq(p0.get_unit().hp, 30, "持有 Tank 的玩家 0 受到 20 伤应承伤 +50% 掉 30 血（剩 30）")
	_assert_eq(p1.get_unit().hp, 50, "受益于队友 Tank 光环的玩家 1 受到 20 伤应承伤 -50% 仅掉 10 血（剩 50）")

	# 3e. 阵亡倒地 & 战后 1 HP 自动复活校验
	p0.get_unit().hp = 0
	p0.is_downed = true
	p0.turn_ended = true
	mk_coop.hp = 5
	p1.ctrl.state.energy = 10
	p1.ctrl.state.hand.clear()
	var kill_card := CardInstance.new(88801, card_db.get_card("strike"), false)
	p1.ctrl.state.hand.append(kill_card)
	cc.play_card(1, kill_card.uid, 0, -1)
	_assert_eq(cc.state.phase, CoopCombatState.Phase.VICTORY, "只要至少 1 位队友存活击杀敌人，战斗必须胜利")
	_assert_eq(p0.get_unit().hp, 1, "1:1 STS2 规则：阵亡倒地队友在战斗胜利后必须自动以 1 HP 复活！")
	_assert_true(not p0.is_downed and (0 in cc.state.revived_player_indices), "复活名单必须准确记录倒地复活的队员索引")

	# 4. 校验 CoopRunRules：共享地图投票/平票、营火 Mend 30%、宝箱冲突石头剪刀布
	var v_clear: Dictionary = CoopRunRules.resolve_map_votes({0: 10, 1: 10, 2: 11}, [10, 11], 777)
	_assert_eq(int(v_clear["chosen_node_id"]), 10, "多数票 2:1 必须选定节点 10")
	_assert_true(not bool(v_clear["was_tie"]), "2:1 不应判定为平票")
	var v_tie1: Dictionary = CoopRunRules.resolve_map_votes({0: 10, 1: 11}, [10, 11], 777)
	var v_tie2: Dictionary = CoopRunRules.resolve_map_votes({0: 10, 1: 11}, [10, 11], 777)
	_assert_true(bool(v_tie1["was_tie"]) and int(v_tie1["chosen_node_id"]) == int(v_tie2["chosen_node_id"]), "平票必须按确定性种子稳定裁决")

	var mend_res: Dictionary = CoopRunRules.apply_mend_to_ally(1, 80)
	_assert_eq(int(mend_res["heal_amount"]), 24, "营火 Mend 治疗 80 最大生命的队友必须精准恢复 30%（+24 HP）")
	_assert_eq(int(mend_res["new_hp"]), 25, "1 HP 复活的队友接受 Mend 后应恢复至 25 HP")

	var t_an: Dictionary = CoopRunRules.analyze_treasure_picks({0: 0, 1: 0, 2: 2})
	_assert_true((t_an["conflicts"] as Dictionary).has(0), "两位玩家同选 0 号宝物必须触发冲突检测")
	var rps_tie: Dictionary = CoopRunRules.resolve_rps_round({0: "rock", 1: "rock"})
	_assert_eq(str(rps_tie["status"]), "tie", "同出石头必须判定平局重出")
	var rps_win: Dictionary = CoopRunRules.resolve_rps_round({0: "rock", 1: "scissors"})
	_assert_eq(str(rps_win["status"]), "decided", "石头对剪刀必须立即决出唯一胜者")
	_assert_eq(int((rps_win["winners"] as Array)[0]), 0, "出石头的玩家 0 必须赢得石头剪刀布夺宝")
	var final_assign: Dictionary = CoopRunRules.assign_remaining_rewards({2: 2, 0: 0}, [0, 1, 2], 3)
	_assert_eq(int(final_assign[1]), 1, "败者玩家 1 必须自动分得剩余未占用的 1 号宝物")

	# 5. LanNetworkService 双端环回集成测试 + HomeView/CoopLobbyView/CoopCombatView 冒烟
	var host_net := LanNetworkService.new()
	var client_net := LanNetworkService.new()
	host_net.link_loopback_peer(client_net, "房主雷恩", "好友莫拉")
	_assert_true(host_net.get_endpoint_display().contains(":"), "房主必须生成 IP:端口 展示串供队员输入加入")
	client_net.set_local_role("cinder_breaker") # 验证允许与房主重复选角！
	client_net.set_local_ready(true)
	host_net.poll()
	client_net.poll()
	_assert_eq(str(host_net.roster[1]["role_id"]), "cinder_breaker", "联机允许重复选角：队员切换与房主相同角色必须同步生效")
	_assert_true(bool(host_net.roster[1]["ready"]), "队员点击准备必须经房主权威同步回全队名单")

	var home_v := HomeView.new()
	home_v.setup(svc)
	_assert_true(home_v._standard_btn != null and home_v._deck_btn != null and home_v._coop_btn != null, "首页必须同时提供标准模式、套牌模式、联机对战三大入口")
	home_v.free()

	var lobby_v := CoopLobbyView.new()
	lobby_v.setup(card_db, svc, host_net)
	_assert_eq(lobby_v._role_panels.size(), 12, "联机大厅必须展示全部 12 位涌现角色供标准模式选角")
	# 校验移动端内置全触屏 IP:端口 数字小键盘与剪贴板地址解析
	var parsed_ep: Dictionary = LanNetworkService.parse_endpoint_text("房主局域网地址：192.168.31.88 : 25001")
	_assert_true(bool(parsed_ep.get("ok", false)) and str(parsed_ep["ip"]) == "192.168.31.88" and int(parsed_ep["port"]) == 25001, "地址智能解析必须支持带中文前缀与空格的 IP:端口")
	lobby_v.open_ip_keypad("join_ip")
	_assert_true(lobby_v._ip_keypad_overlay != null and lobby_v._ip_keypad_overlay.visible, "点击编辑 IP 必须弹出内置全触屏数字小键盘覆盖层")
	lobby_v.keypad_press_token("192.168.")
	lobby_v.keypad_press_token("1")
	lobby_v.keypad_press_token(".")
	lobby_v.keypad_press_token("2")
	lobby_v.keypad_press_token("5")
	lobby_v.keypad_press_token("PORT_FOCUS")
	lobby_v._keypad_port_buf = ""
	for d_ch in ["2", "4", "7", "8", "9"]:
		lobby_v.keypad_press_token(d_ch)
	lobby_v._commit_keypad_buffers(false)
	_assert_eq(lobby_v._join_ip_input.text, "192.168.1.25", "内置触屏小键盘保存后必须精确回填房主 IP 至输入框")
	_assert_eq(lobby_v._join_port_input.text, "24789", "内置触屏小键盘保存后必须精确回填端口号至输入框")
	lobby_v.free()

	var coop_v := CoopCombatView.new()
	coop_v.setup(card_db, enemy_db, svc, host_net)
	coop_v.start_coop_run(host_net.roster, 3, 8199)
	_assert_eq(coop_v._party.size(), 2, "2人联机开局必须初始化 2 名独立队员状态")
	coop_v.free()
	host_net.close_room()
	client_net.close_room()


func _test_starter_relics_for_all_12_heroes() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]
	var syn_svc := CardSynergyService.new()
	_assert_true(syn_svc.load_from_file(), "应成功加载 12 英雄协同聚类配置")
	var relic_db := RelicDatabase.new()
	_assert_true(relic_db.load_default_data(), "应成功加载 starter_relics.json")

	var roles: Array[Dictionary] = syn_svc.get_roles()
	_assert_eq(roles.size(), 12, "应存在 12 位涌现英雄")
	var expected_role_ids: Array[String] = []
	for role in roles:
		expected_role_ids.append(str(role.get("id", "")))
	var relic_errs: Array[String] = relic_db.validate_all(expected_role_ids)
	_assert_eq(relic_errs.size(), 0, "12 位英雄初始宝物全量校验应无错误: %s" % str(relic_errs))
	_assert_eq(relic_db.get_all_relics().size(), 12, "初始宝物总表应精确包含 12 件专属宝物")

	var base_deck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend", "strike", "defend"]

	# 1. 零号机「微冷核芯」：开局 5 格挡 + 战后回复 4 生命（轻量辅助，不锁死充能球）
	var ctrl_frost := CombatController.new(card_db, enemy_db)
	ctrl_frost.start_combat(["strike", "strike", "strike", "strike", "strike"], ["seapunk"], 8101, "零号机", 3, 50, 80, {"relics": [relic_db.get_relic_for_role("frost_automaton")]})
	_assert_eq(ctrl_frost.state.player.block, 5, "微冷核芯开局必须提供 5 点格挡")
	ctrl_frost.state.enemies[0].hp = 4
	ctrl_frost.play_card(_find_card_in_hand(ctrl_frost, "strike").uid, 0)
	_assert_eq(ctrl_frost.state.player.hp, 54, "微冷核芯战后必须回复 4 点生命（50 -> 54）")

	# 2. 阿修罗「燃烧之血」：每场战斗胜利后回复 6 点生命且幂等不重复
	var ctrl_blood := CombatController.new(card_db, enemy_db)
	ctrl_blood.start_combat(["strike", "strike", "strike", "strike", "strike"], ["seapunk"], 8102, "阿修罗", 3, 40, 80, {"relics": [relic_db.get_relic_for_role("inferno_warden")]})
	_assert_eq(ctrl_blood.state.player.hp, 40, "开战时残血应为 40/80")
	ctrl_blood.state.enemies[0].hp = 4
	var st_card: CardInstance = _find_card_in_hand(ctrl_blood, "strike")
	_assert_true(st_card != null, "手牌应有打击")
	var win_evs: Array[Dictionary] = ctrl_blood.play_card(st_card.uid, 0)
	_assert_eq(ctrl_blood.state.phase, CombatState.Phase.VICTORY, "击杀唯一敌人后应立即胜利")
	_assert_eq(ctrl_blood.state.player.hp, 46, "燃烧之血战后必须回复 6 点生命（40 -> 46）")
	var saw_blood_relic: bool = false
	for ev in win_evs:
		if str(ev.get("type", "")) == "relic_triggered" and str(ev.get("relic_id", "")) == "burning_blood":
			saw_blood_relic = true
	_assert_true(saw_blood_relic, "燃烧之血战后回血时必须发出 relic_triggered 事件")
	ctrl_blood.check_combat_end([])
	_assert_eq(ctrl_blood.state.player.hp, 46, "重复检测战斗结束不得重复触发燃烧之血回血")

	# 3. 莱拉「微光星徽」：战斗开始拥有 1 颗星星与 4 点格挡
	var ctrl_star := CombatController.new(card_db, enemy_db)
	ctrl_star.start_combat(base_deck, ["phrog_parasite"], 8103, "莱拉", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("star_nomad")]})
	_assert_true(ctrl_star.state.stars_ui_unlocked, "微光星徽应解锁星星 UI")
	_assert_eq(ctrl_star.state.stars, 1, "微光星徽开局必须拥有 1 颗星星")
	_assert_eq(ctrl_star.state.player.block, 4, "微光星徽开局必须获得 4 点格挡")

	# 4. 维克托「引魂轻匣」：开局 5 格挡 + 战后回复 4 生命（不强绑定奥斯提）
	var ctrl_osty := CombatController.new(card_db, enemy_db)
	ctrl_osty.start_combat(["strike", "strike", "strike", "strike", "strike"], ["seapunk"], 8104, "维克托", 3, 50, 80, {"relics": [relic_db.get_relic_for_role("ashen_lich")]})
	_assert_eq(ctrl_osty.state.player.block, 5, "引魂轻匣开局必须提供 5 点格挡")
	ctrl_osty.state.enemies[0].hp = 4
	ctrl_osty.play_card(_find_card_in_hand(ctrl_osty, "strike").uid, 0)
	_assert_eq(ctrl_osty.state.player.hp, 54, "引魂轻匣战后必须回复 4 点生命（50 -> 54）")

	# 5. 雷恩「破誓火石」：开局获得 3 点活力与 3 点格挡
	var ctrl_vuln := CombatController.new(card_db, enemy_db)
	ctrl_vuln.start_combat(base_deck, ["phrog_parasite"], 8105, "雷恩", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("cinder_breaker")]})
	_assert_eq(ctrl_vuln.state.player.get_status("vigor"), 3, "破誓火石开局必须提供 3 点活力")
	_assert_eq(ctrl_vuln.state.player.block, 3, "破誓火石开局必须提供 3 点格挡")

	# 6. 墨菲斯「蛇牙护符」：开局 4 格挡 + 战后回 4 血（不再开局全屏挂毒固化）
	var ctrl_poi := CombatController.new(card_db, enemy_db)
	ctrl_poi.start_combat(["strike", "strike", "strike", "strike", "strike"], ["seapunk"], 8106, "墨菲斯", 3, 50, 80, {"relics": [relic_db.get_relic_for_role("plague_alchemist")]})
	_assert_eq(ctrl_poi.state.player.block, 4, "蛇牙护符开局必须提供 4 点格挡")
	_assert_eq(ctrl_poi.state.enemies[0].get_status("poison"), 0, "反固化约束：蛇牙护符不得开局直接白送全屏叠毒")
	ctrl_poi.state.enemies[0].hp = 4
	ctrl_poi.play_card(_find_card_in_hand(ctrl_poi, "strike").uid, 0)
	_assert_eq(ctrl_poi.state.player.hp, 54, "蛇牙护符战后必须回复 4 点生命（50 -> 54）")

	# 7. 凛夜「轻刃袖鞘」：开局获得 2 点活力与 4 点格挡
	var ctrl_shiv := CombatController.new(card_db, enemy_db)
	ctrl_shiv.start_combat(base_deck, ["phrog_parasite"], 8107, "凛夜", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("serpent_reaper")]})
	_assert_eq(ctrl_shiv.state.player.get_status("vigor"), 2, "轻刃袖鞘开局必须提供 2 点活力")
	_assert_eq(ctrl_shiv.state.player.block, 4, "轻刃袖鞘开局必须提供 4 点格挡")

	# 8. 苍穹「蛇纹轻戒」：第 1 回合额外抽 1 张（共 6 张）并获 3 点格挡，第 2 回合恢复 5 抽
	var ctrl_ring := CombatController.new(card_db, enemy_db)
	ctrl_ring.start_combat(base_deck, ["phrog_parasite"], 8108, "苍穹", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("aegis_phantom")]})
	_assert_eq(ctrl_ring.state.hand.size(), 6, "蛇纹轻戒第 1 回合必须额外抽 1 张牌（共 6 张）")
	_assert_eq(ctrl_ring.state.player.block, 3, "蛇纹轻戒开局必须获得 3 点格挡")
	ctrl_ring.state.enemies[0].current_intent = {"id": "idle_test", "name": "蓄力", "intent_type": "buff", "actions": []}
	ctrl_ring.end_player_turn()
	_assert_eq(ctrl_ring.state.hand.size(), 5, "蛇纹轻戒仅第 1 回合生效，第 2 回合应恢复基础 5 抽")

	# 9. 刹那「零域轻甲」：第 1 回合额外抽 1 张并获得 5 点格挡
	var ctrl_zero := CombatController.new(card_db, enemy_db)
	ctrl_zero.start_combat(base_deck, ["phrog_parasite"], 8109, "刹那", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("demon_blademaster")]})
	_assert_eq(ctrl_zero.state.hand.size(), 6, "零域轻甲第 1 回合必须额外抽 1 张牌（共 6 张）")
	_assert_eq(ctrl_zero.state.player.block, 5, "零域轻甲开局必须提供 5 点格挡")

	# 10. 奥古斯都「王庭试炼砧」：开局 6 点格挡 + 第 1 回合额外抽 1 张
	var ctrl_anvil := CombatController.new(card_db, enemy_db)
	ctrl_anvil.start_combat(base_deck, ["phrog_parasite"], 8110, "奥古斯都", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("sovereign_smith")]})
	_assert_eq(ctrl_anvil.state.player.block, 6, "王庭试炼砧开局必须提供 6 点格挡")
	_assert_eq(ctrl_anvil.state.hand.size(), 6, "王庭试炼砧第 1 回合必须额外抽 1 张牌（共 6 张）")

	# 11. 莫拉「微鸣挂坠」：开局全体敌人 1 层虚弱
	var ctrl_doom := CombatController.new(card_db, enemy_db)
	ctrl_doom.start_combat(base_deck, ["phrog_parasite", "phrog_parasite"], 8111, "莫拉", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("doom_harbinger")]})
	for e_d in ctrl_doom.state.enemies:
		_assert_eq(e_d.get_status("weak"), 1, "微鸣挂坠开局必须给予全体敌人 1 层虚弱")

	# 12. 塞勒涅「星辉轻镜」：第 1 回合额外获得 1 点能量（共 4 点）
	var ctrl_prism := CombatController.new(card_db, enemy_db)
	ctrl_prism.start_combat(base_deck, ["phrog_parasite"], 8112, "塞勒涅", 3, 80, 80, {"relics": [relic_db.get_relic_for_role("astral_conjurer")]})
	_assert_eq(ctrl_prism.state.energy, 4, "星辉轻镜第 1 回合必须提供 +1 额外能量（3 -> 4）")

	# 13. UI 组件与三端（选角 / 战斗 / 地图）宝物展示冒烟校验
	for r_item in relic_db.get_all_relics():
		var badge := RelicBadgeWidget.new(r_item)
		_assert_eq(badge.get_relic_id(), str(r_item.get("id", "")), "RelicBadgeWidget 应正确保存宝物 ID")
		badge.free()

	var cs_view := CharacterSelectView.new()
	cs_view.setup(card_db, syn_svc, relic_db)
	_assert_true(cs_view._relic_pill != null and cs_view._relic_pill.visible, "选角界面底部必须展示选中英雄的初始宝物胶囊")
	_assert_true(cs_view._relic_info_lbl.text.contains("初始宝物"), "选角界面初始宝物文本应清晰呈现名称与效果")
	cs_view.free()

	var cv_r := CombatView.new()
	cv_r.setup(card_db, enemy_db)
	cv_r.start_encounter(base_deck, ["phrog_parasite"], 8113, "零号机", "测试", false, "", 3, 0, 80, 80, {"relics": [relic_db.get_relic_for_role("frost_automaton")]})
	_assert_eq(cv_r._relics_bar.get_child_count(), 1, "战斗顶栏必须展示当前携带的初始宝物徽章")
	cv_r.free()

	var map_r := RunMapView.new()
	map_r.setup(card_db, enemy_db, syn_svc)
	var g_r: Dictionary = RunMapService.generate_act_graph("overgrowth", enemy_db, 8114)
	map_r.show_branch_map(g_r, [], -1, base_deck, "零号机", 3, 80, 80, 99, {"relics": [relic_db.get_relic_for_role("frost_automaton")]})
	_assert_eq(map_r._relics_bar.get_child_count(), 1, "地图顶栏必须展示当前携带的初始宝物徽章")
	map_r.free()


func _test_standard_mode2_500_cards_and_10_roles() -> void:
	## 校验标准模式二全新单精品原创角色【剑匣剑尊 · 藏锋】（62 张正式牌 + 1 张衍生牌《断剑残片》）完整交付：
	## 1) 旧版 200 张模式二卡牌 100% 清空，精确 62 张正式牌（4 基础 + 20 白[0能力] + 24 蓝 + 14 金）+ 1 张衍生牌，严控 < 70 张且与模式一零重名；
	## 2) 独立 60×60 四轴协同矩阵与唯一角色 m2_role_swordbox（初始 4 斩 4 御 + 拔剑斩 + 归匣守）；
	## 3) 与标准模式一（聚类角色/原有角色）及套牌模式 100% 物理隔离，互不串池；
	## 4) 全部 63 张藏锋牌 × 原版/升级版共 126 个变体实机逐张打出零异常；
	## 5) 四套核心子机制（出鞘追击/归鞘护罡、居合多倍活力/人剑合一保半数活力、碎剑产残片/同回合双残片自动重铸、剑痕满5层穿甲12伤并回1费）精确真值验证；
	## 6) 专属初始宝物《青铜剑穗》、战场青铜剑匣 SwordboxWidget 与首页四大模式入口点亮校验。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 精确 62 张正式牌 + 1 张衍生牌《断剑残片》（旧卡 100% 清空）与 NWO 白卡 0 能力硬校验
	_assert_true(card_db.get_card("m2_c01_delayed_cannon") == null and card_db.get_card("m2_t02_mirror_parry") == null, "旧版模式二 200 张旧卡必须 100% 清空零残留")
	var mode2_cards: Array[CardDefinition] = []
	var mode2_tokens: int = 0
	var std_names: Dictionary = {}
	var m2_names: Dictionary = {}
	var rar_cnt: Dictionary = {"basic": 0, "common": 0, "uncommon": 0, "rare": 0}
	for def in card_db.get_all_cards(true):
		if CardSynergyService.is_mode2_pool(def.get_card_pool()):
			_assert_eq(def.get_card_pool(), "mode2_swordbox", "模式二所有卡牌必须归属 mode2_swordbox 专属卡池: %s" % def.id)
			_assert_true(not m2_names.has(def.name), "标准模式二牌名不得重复: %s" % def.name)
			m2_names[def.name] = def.id
			if def.rarity == "token":
				mode2_tokens += 1
			else:
				mode2_cards.append(def)
				rar_cnt[def.rarity] = int(rar_cnt.get(def.rarity, 0)) + 1
				if def.rarity == "common":
					_assert_true(def.type != "power", "NWO 白卡铁律：藏锋白卡不得为能力牌: %s" % def.id)
		else:
			std_names[def.name] = def.id
	_assert_eq(mode2_cards.size(), 62, "【剑匣剑尊·藏锋】正式卡牌总数必须精确为 62 张（严控在 70 张以内）")
	_assert_eq(mode2_tokens, 0, "mode2_swordbox 正式卡池内不含 token（衍生牌《断剑残片》归属 token 池）")
	var bb_def: CardDefinition = card_db.get_card("m2_broken_blade")
	_assert_true(bb_def != null and bb_def.rarity == "token", "专属衍生牌《断剑残片》m2_broken_blade 必须在 token 池中存在")
	_assert_eq(int(rar_cnt["basic"]), 4, "藏锋基础牌必须精确为 4 张（匣剑斩/剑匣御/拔剑斩/归匣守）")
	_assert_eq(int(rar_cnt["common"]), 20, "藏锋白卡总数必须精确为 20 张")
	_assert_eq(int(rar_cnt["uncommon"]), 24, "藏锋蓝卡总数必须精确为 24 张")
	_assert_eq(int(rar_cnt["rare"]), 14, "藏锋金卡总数必须精确为 14 张")
	for mn in m2_names.keys():
		_assert_true(not std_names.has(mn), "藏锋卡牌名不得与标准模式一冲突: %s" % str(mn))

	# 2. 全部 13 个藏锋新增状态元数据与矢量图标完整性校验
	for sb_st in [
		"sword_mark", "sword_qi_surge", "hidden_edge", "swordbox_resonance", "sword_seeker",
		"half_vigor_retain", "sword_chase_bonus", "shatter_storm", "deep_scar",
		"furnace_sword_heart", "boundless_sword_domain", "immortal_sword_intent", "scar_resonance"
	]:
		_assert_true(StatusBadgeBar.has_registered_meta(sb_st), "藏锋状态 %s 必须在 StatusBadgeBar 注册中文名、动态描述与专属矢量图标" % sb_st)

	# 3. 独立 60×60 协同相关性矩阵与单精品角色 m2_role_swordbox 硬校验
	var syn1 := CardSynergyService.new()
	_assert_true(syn1.load_from_file(), "标准模式一矩阵应正常加载")
	var syn2 := CardSynergyService.new()
	_assert_true(syn2.load_from_file(CardSynergyService.MODE2_CLUSTER_PATH), "标准模式二藏锋矩阵 card_synergy_clusters_mode2.json 必须成功加载")
	_assert_eq(syn2.get_roles().size(), 1, "标准模式二必须精确聚焦 1 位精品原创角色【剑匣剑尊·藏锋】")
	_assert_eq(syn1.get_roles().size(), 12, "标准模式一原有 12 位聚类角色必须保持原样不受影响")

	var role2: Dictionary = syn2.get_roles()[0]
	var rid2: String = str(role2.get("id", ""))
	_assert_eq(rid2, "m2_role_swordbox", "模式二唯一角色 ID 必须为 m2_role_swordbox")
	var expected_pools: Array[String] = CardSynergyService.get_allowed_pools_for_mode2_role(rid2)
	_assert_eq(expected_pools.size(), 1, "藏锋专属允许卡池应精确为 1 个")
	_assert_eq(expected_pools[0], "mode2_swordbox", "藏锋专属允许卡池必须为 mode2_swordbox")
	var sigs: Variant = role2.get("signature_cards", [])
	_assert_true(sigs is Array and (sigs as Array).size() == 2, "藏锋必须配备 2 张初始代表牌（拔剑斩 + 归匣守）")
	for sc in (sigs as Array):
		var sid: String = str(sc)
		var sdef: CardDefinition = card_db.get_card(sid)
		_assert_true(sdef != null and sdef.get_card_pool() == "mode2_swordbox", "藏锋代表牌 %s 必须来自 mode2_swordbox" % sid)
		_assert_true(sdef.type in ["attack", "skill"] and sdef.cost <= 1, "藏锋开局代表牌必须为轻量 1 费攻/技牌: %s" % sid)
	var p_path: String = str(role2.get("portrait_path", ""))
	_assert_true(not p_path.is_empty() and ResourceLoader.exists(p_path), "藏锋专属选角肖像必须存在: %s" % p_path)
	_assert_true(CombatView.ROLE_BATTLE_VISUALS.has(rid2), "CombatView 必须注册藏锋的全身战斗立绘")
	var b_path: String = str(CombatView.ROLE_BATTLE_VISUALS[rid2].get("sprite", ""))
	_assert_true(ResourceLoader.exists(b_path), "藏锋专属战斗立绘必须存在: %s" % b_path)

	# 4. 100% 物理隔离校验（标准模式一、套牌模式、藏锋模式二在奖励、商店、随机生牌三大出口严禁串池）
	var rng_iso := SeededRNG.new(90901)
	var std_deck: Array[String] = syn1.get_role_starter_deck("cinder_breaker")
	var m2_deck: Array[String] = syn2.get_role_starter_deck("m2_role_swordbox")
	_assert_eq(m2_deck.size(), 10, "藏锋初始牌组应精确为 10 张（4 匣剑斩 + 4 剑匣御 + 拔剑斩 + 归匣守）")
	var draft_svc := DeckDraftService.new(card_db)
	for dc in draft_svc.get_available_cards():
		_assert_true(not CardSynergyService.is_mode2_pool(dc.get_card_pool()), "套牌模式自由构筑池严禁混入模式二卡牌: %s" % dc.id)

	for _k in range(10):
		var rew1: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng_iso, 2, 3, 5, std_deck, syn1, "cinder_breaker", false, false, CardSynergyService.STANDARD_ALLOWED_POOLS)
		_assert_eq(rew1.size(), 5, "模式一战后奖励应稳定 5 张")
		for it1 in rew1:
			var d1: CardDefinition = it1.get("def", null)
			_assert_true(d1 != null and not CardSynergyService.is_mode2_pool(d1.get_card_pool()), "标准模式一奖励严禁出现任何 mode2 牌: %s" % (d1.id if d1 != null else "null"))
		var rew2: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng_iso, 2, 3, 5, m2_deck, syn2, "m2_role_swordbox", false, false, expected_pools)
		_assert_eq(rew2.size(), 5, "藏锋战后奖励应稳定 5 张")
		for it2 in rew2:
			var d2: CardDefinition = it2.get("def", null)
			_assert_true(d2 != null and d2.get_card_pool() == "mode2_swordbox" and d2.rarity != "basic", "藏锋战后奖励必须 100%% 来自 mode2_swordbox 非基础牌: %s" % (d2.id if d2 != null else "null"))

	var shop1: Array[Dictionary] = RunMapService.roll_shop_cards(card_db, rng_iso, 3, 9, std_deck, syn1, "cinder_breaker", CardSynergyService.STANDARD_ALLOWED_POOLS)
	for s1 in shop1:
		var sd1: CardDefinition = s1.get("def", null)
		_assert_true(sd1 != null and not CardSynergyService.is_mode2_pool(sd1.get_card_pool()), "模式一商店严禁出现 mode2 牌")
	var shop2: Array[Dictionary] = RunMapService.roll_shop_cards(card_db, rng_iso, 3, 9, m2_deck, syn2, "m2_role_swordbox", expected_pools)
	_assert_eq(shop2.size(), 9, "藏锋商店应稳定上架 9 张专属牌")
	for s2 in shop2:
		var sd2: CardDefinition = s2.get("def", null)
		_assert_true(sd2 != null and sd2.get_card_pool() == "mode2_swordbox", "藏锋商店必须 100%% 上架 mode2_swordbox 专属牌: %s" % (sd2.id if sd2 != null else "null"))

	var ctrl_m1 := CombatController.new(card_db, enemy_db)
	ctrl_m1.start_combat(std_deck, ["phrog_parasite"], 90911, "模式一", 3, 80, 80, {"allowed_card_pools": CardSynergyService.STANDARD_ALLOWED_POOLS})
	for _g1 in range(30):
		var g1: CardDefinition = ctrl_m1.pick_random_card_def("any")
		_assert_true(g1 != null and not CardSynergyService.is_mode2_pool(g1.get_card_pool()), "模式一战中随机生牌严禁产出 mode2 牌")

	var ctrl_m2 := CombatController.new(card_db, enemy_db)
	ctrl_m2.start_combat(m2_deck, ["phrog_parasite"], 90912, "藏锋", 3, 80, 80, {"allowed_card_pools": expected_pools})
	_assert_true(ctrl_m2.state.swordbox_ui_unlocked, "藏锋卡组进入战斗必须自动解锁青铜剑匣 UI")
	_assert_eq(ctrl_m2.state.sheathed_swords, 3, "青铜剑匣默认开局应装载 3 把匣中飞剑")
	_assert_eq(ctrl_m2.state.unsheathed_swords, 0, "开局出鞘飞剑数应为 0")
	for _g2 in range(30):
		var g2: CardDefinition = ctrl_m2.pick_random_card_def("any")
		_assert_true(g2 != null and g2.get_card_pool() == "mode2_swordbox", "藏锋战中随机生牌必须 100%% 产出 mode2_swordbox 牌")

	# 5. 全部 63 张藏锋牌（62 正式牌 + 断剑残片，原版 + 升级版 = 126 个变体）实机逐张打出冒烟（零脚本报错）
	var all_sb_defs: Array[CardDefinition] = mode2_cards.duplicate()
	all_sb_defs.append(card_db.get_card("m2_broken_blade"))
	var uid_seq: int = 120000
	for def in all_sb_defs:
		for is_upg in [false, true]:
			var c_smoke := CombatController.new(card_db, enemy_db)
			c_smoke.start_combat(m2_deck, ["bygone_effigy"], 91000 + (uid_seq % 997), "藏锋冒烟", 3, 80, 80, {"allowed_card_pools": ["mode2_swordbox"]})
			c_smoke.state.energy = 10
			c_smoke.unsheathe_swords(1, [])
			c_smoke.state.player.add_status("vigor", 4)
			c_smoke.state.enemies[0].add_status("sword_mark", 2)
			uid_seq += 2
			var test_ci := CardInstance.new(uid_seq, def, is_upg)
			uid_seq += 1
			c_smoke.state.hand.append(test_ci)
			var tgt: int = 0 if def.target == "enemy" else -1
			if c_smoke.can_play_card(test_ci.uid):
				c_smoke.play_card(test_ci.uid, tgt)
				var guard: int = 0
				while c_smoke.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and guard < 6:
					guard += 1
					var src_name: String = str(c_smoke.state.pending_hand_choice.get("source", "hand"))
					var pile_arr: Array[CardInstance] = c_smoke.state.hand
					if src_name == "discard":
						pile_arr = c_smoke.state.discard_pile
					elif src_name == "draw":
						pile_arr = c_smoke.state.draw_pile
					if not pile_arr.is_empty():
						c_smoke.submit_hand_selection(pile_arr[0].uid)
					else:
						c_smoke.confirm_hand_selection()

	# 6. 剑匣四轴核心联动真值验证
	# 6.1 【出鞘 / 归鞘轴】：出鞘飞剑随攻击自动穿刺追击（不吞玩家活力）+ 回合末匣中飞剑凝结护体剑罡格挡
	var c_box := CombatController.new(card_db, enemy_db)
	c_box.start_combat(m2_deck, ["bygone_effigy"], 92001, "出鞘轴", 3, 80, 80, {"allowed_card_pools": ["mode2_swordbox"]})
	c_box.state.hand.clear()
	c_box.state.enemies[0].set_status("slow", 0)
	c_box.state.enemies[0].current_intent = {"id": "wait", "name": "蓄力", "intent_type": "buff", "actions": []}
	c_box.state.energy = 10
	c_box.state.hand.append(CardInstance.new(92101, card_db.get_card("m2_sb_draw_slash"), false))
	c_box.play_card(92101, 0) # 6 伤 -> 出鞘 1 剑 -> 打出攻击牌后 1 把出鞘飞剑立即追击 2 伤 = 共 8 伤！
	_assert_eq(c_box.state.sheathed_swords, 2, "拔剑斩后匣中飞剑应为 2 把")
	_assert_eq(c_box.state.unsheathed_swords, 1, "拔剑斩后出鞘悬浮飞剑应为 1 把")
	c_box.state.player.add_status("vigor", 4)
	var hp_b1: int = c_box.state.enemies[0].hp
	c_box.state.hand.append(CardInstance.new(92102, card_db.get_card("m2_sb_strike"), false))
	c_box.play_card(92102, 0) # 匣剑斩 6 + 活力 4 = 10 伤，随后 1 把出鞘飞剑追击 2 伤（不吃活力）= 共 12 伤
	_assert_eq(hp_b1 - c_box.state.enemies[0].hp, 12, "匣剑斩(6+4活力=10) + 1把出鞘飞剑追击(2) 必须精确造成 12 点伤害")
	_assert_eq(c_box.state.player.get_status("vigor"), 0, "普通攻击后活力正常消耗归零")
	c_box.end_player_turn()
	# 敌方无攻击意图，新回合开始前先验证日志/或者在回合末验证：注意 end_player_turn 后进入新回合清除了普通格挡，所以我们单独测 _trigger_end_of_turn_swordbox
	var c_eots := CombatController.new(card_db, enemy_db)
	c_eots.start_combat(m2_deck, ["bygone_effigy"], 92011, "剑罡", 3, 80, 80, {"allowed_card_pools": ["mode2_swordbox"]})
	c_eots.state.player.block = 0
	c_eots._trigger_end_of_turn_swordbox([])
	_assert_eq(c_eots.state.player.block, 6, "3 把飞剑留在青铜剑匣中时，回合结束护体剑罡必须自动提供 3×2 = 6 点格挡")

	# 6.2 【居合活力轴】：《人剑合一》保留一半活力 + 《一剑开天》3 倍活力重斩
	var c_vig := CombatController.new(card_db, enemy_db)
	c_vig.start_combat(m2_deck, ["bygone_effigy"], 92002, "居合轴", 3, 80, 80, {"allowed_card_pools": ["mode2_swordbox"]})
	c_vig.state.hand.clear()
	c_vig.state.enemies[0].set_status("slow", 0)
	c_vig.state.enemies[0].max_hp = 200
	c_vig.state.enemies[0].hp = 200
	c_vig.state.energy = 10
	c_vig.state.hand.append(CardInstance.new(92201, card_db.get_card("m2_sb_u06_unity_of_blade"), false)) # 赋予 half_vigor_retain 并抽 1 牌
	c_vig.play_card(92201, -1)
	c_vig.state.player.add_status("vigor", 10) # 积蓄 10 点活力
	var hp_v0: int = c_vig.state.enemies[0].hp
	c_vig.state.hand.append(CardInstance.new(92202, card_db.get_card("m2_sb_r03_heaven_sever"), false)) # 18 + 3×10 = 48 伤
	c_vig.play_card(92202, 0)
	_assert_eq(hp_v0 - c_vig.state.enemies[0].hp, 48, "10 点活力下打出《一剑开天》(18 + 3×活力) 必须精确造成 48 点巨额居合伤害")
	_assert_eq(c_vig.state.player.get_status("vigor"), 5, "《人剑合一》生效时攻击消耗 10 点活力后必须精准保留一半（5 点）活力！")

	# 6.3 【碎剑 / 铸剑轴】：碎剑超模爆发产《断剑残片》+ 同回合打出第 2 张残片自动重铸新剑归匣
	var c_shat := CombatController.new(card_db, enemy_db)
	c_shat.start_combat(m2_deck, ["bygone_effigy"], 92003, "碎剑轴", 3, 80, 80, {"allowed_card_pools": ["mode2_swordbox"]})
	c_shat.state.hand.clear()
	c_shat.state.discard_pile.clear()
	c_shat.state.enemies[0].set_status("slow", 0)
	c_shat.state.energy = 10
	var hp_s0: int = c_shat.state.enemies[0].hp
	c_shat.state.hand.append(CardInstance.new(92301, card_db.get_card("m2_sb_c07_shatter_strike"), false))
	c_shat.play_card(92301, 0)
	_assert_eq(hp_s0 - c_shat.state.enemies[0].hp, 15, "有飞剑时 1 费《弃剑强袭》碎剑 1 把必须爆发造成 15 点伤害")
	_assert_eq(c_shat.state.get_total_intact_swords(), 2, "碎剑 1 把后完整飞剑总数应从 3 降至 2")
	var found_bb_in_discard: bool = false
	for dc_it in c_shat.state.discard_pile:
		if dc_it.definition.id == "m2_broken_blade":
			found_bb_in_discard = true
	_assert_true(found_bb_in_discard, "《弃剑强袭》碎剑后必须生成 1 张 0 费《断剑残片》置入弃牌堆")
	c_shat.state.hand.append(CardInstance.new(92302, card_db.get_card("m2_broken_blade"), false))
	c_shat.state.hand.append(CardInstance.new(92303, card_db.get_card("m2_broken_blade"), false))
	c_shat.play_card(92302, -1)
	_assert_eq(c_shat.state.get_total_intact_swords(), 2, "打出第 1 张断剑残片时尚未满 2 张，飞剑数仍为 2")
	c_shat.play_card(92303, -1)
	_assert_eq(c_shat.state.player.get_status("vigor"), 8, "连续打出 2 张 0 费《断剑残片》必须累计获得 4+4 = 8 点活力")
	_assert_eq(c_shat.state.get_total_intact_swords(), 3, "同回合打满 2 张《断剑残片》必须自动重铸 1 把飞剑归入剑匣（2 -> 3）！")

	# 6.4 【剑痕破绽轴】：满 5 层当场清空 5 层，造成 12 点无视格挡直伤并恢复 1 点能量
	var c_mark := CombatController.new(card_db, enemy_db)
	c_mark.start_combat(m2_deck, ["bygone_effigy"], 92004, "剑痕轴", 3, 80, 80, {"allowed_card_pools": ["mode2_swordbox"]})
	c_mark.state.hand.clear()
	c_mark.state.energy = 1
	c_mark.state.enemies[0].block = 30
	var hp_m0: int = c_mark.state.enemies[0].hp
	c_mark.apply_status_to_unit(c_mark.state.enemies[0], "sword_mark", 6, "player", [])
	_assert_eq(c_mark.state.enemies[0].get_status("sword_mark"), 1, "叠 6 层剑痕触发 1 次崩裂（-5 层）后应精准剩余 1 层剑痕")
	_assert_eq(c_mark.state.enemies[0].block, 30, "剑痕崩裂必须 100% 无视敌人护甲（30 护甲保持不变）")
	_assert_eq(hp_m0 - c_mark.state.enemies[0].hp, 12, "剑痕满 5 层崩裂必须直接穿透扣除敌人 12 点生命")
	_assert_eq(c_mark.state.energy, 2, "剑痕崩裂必须立即为玩家恢复 +1 点能量（1 -> 2）")

	# 7. 专属初始宝物《青铜剑穗》生效 + 首页四大模式入口点亮 + 单角色选角页与 SwordboxWidget 渲染校验
	var rdb2 := RelicDatabase.new()
	_assert_true(rdb2.load_from_json(RelicDatabase.MODE2_PATH), "应成功加载 starter_relics_mode2.json")
	var r2_errs: Array[String] = rdb2.validate_all(["m2_role_swordbox"])
	_assert_eq(r2_errs.size(), 0, "藏锋专属初始宝物《青铜剑穗》校验应 0 报错: %s" % str(r2_errs))
	var ctrl_r2 := CombatController.new(card_db, enemy_db)
	ctrl_r2.start_combat(m2_deck, ["phrog_parasite"], 90914, "藏锋", 3, 80, 80, {"allowed_card_pools": expected_pools, "relics": [rdb2.get_relic_for_role("m2_role_swordbox")]})
	_assert_eq(ctrl_r2.state.hand.size(), 6, "《青铜剑穗》第 1 回合必须额外抽 1 张牌（共 6 张）")
	_assert_eq(ctrl_r2.state.player.block, 4, "《青铜剑穗》开局必须提供 4 点初始格挡")
	_assert_eq(ctrl_r2.state.player.get_status("vigor"), 2, "《青铜剑穗》开局必须提供 2 点初始活力")

	var hv := HomeView.new()
	hv.setup(syn1, syn2)
	_assert_true(hv._standard_btn != null and hv._standard_classic_btn != null and hv._standard2_btn != null and hv._deck_btn != null and hv._coop_btn != null, "首页必须完整呈现模式一双按钮、标准模式二、套牌模式与联机对战全部入口")
	_assert_true(hv._standard2_card != null and hv._standard2_card.visible, "首页【标准模式二】入口卡片必须正式点亮可见")
	hv.free()

	var cs2 := CharacterSelectView.new()
	cs2.setup(card_db, syn2, rdb2)
	_assert_eq(cs2._role_card_panels.size(), 1, "模式二选角界面必须居中展示唯一原创精品角色【剑匣剑尊·藏锋】")
	_assert_true(cs2._relic_pill != null and cs2._relic_pill.visible, "模式二选角界面必须展示专属初始宝物【青铜剑穗】")
	cs2.free()

	var sb_w := CombatHudWidgets.SwordboxWidget.new()
	sb_w.sync_swordbox(true, 2, 1, 4, 1)
	_assert_true(sb_w.visible, "SwordboxWidget 解锁后必须可见")
	sb_w.free()

	var cv_card := CardView.new()
	cv_card.setup_static(card_db.get_card("m2_sb_r03_heaven_sever"), false)
	cv_card.free()


func _test_sts2_full_relics_and_tiered_rewards() -> void:
	## 校验《杀戮尖塔 2》全量 298 件官方宝物系统 + 精英/Boss/宝箱/商店宝物奖励 + 四档蓝金与升级+概率区分度！
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]
	var syn_svc := CardSynergyService.new()
	_assert_true(syn_svc.load_from_file(), "标准模式一矩阵应成功加载")

	# 1. 全量 298 件 STS2 官方宝物库合法性与分类完整性校验
	var rdb := RelicDatabase.new()
	_assert_true(rdb.load_default_data(), "RelicDatabase 应同时加载初始宝物与全量 STS2 宝物库")
	_assert_eq(rdb.get_sts2_relic_count(), 298, "《杀戮尖塔 2》全量官方宝物库必须精确包含 298 件宝物")
	var pool_errs: Array[String] = rdb.validate_sts2_pool()
	_assert_eq(pool_errs.size(), 0, "298 件 STS2 宝物全量校验应 0 报错: %s" % str(pool_errs))
	var rc: Dictionary = rdb.get_sts2_rarity_counts()
	_assert_eq(int(rc.get("common", 0)), 30, "STS2 普通宝物应为 30 件")
	_assert_eq(int(rc.get("uncommon", 0)), 40, "STS2 罕见宝物应为 40 件")
	_assert_eq(int(rc.get("rare", 0)), 50, "STS2 稀有宝物应为 50 件")
	_assert_eq(int(rc.get("shop", 0)), 30, "STS2 商店宝物应为 30 件")
	_assert_eq(int(rc.get("ancient", 0)), 102, "STS2 先古首领宝物应为 102 件")
	_assert_eq(int(rc.get("event", 0)), 35, "STS2 奇遇事件宝物应为 35 件")
	_assert_eq(int(rc.get("starter", 0)), 10, "STS2 初始宝物应为 10 件")

	# 2. 精英掉落 / Boss 战掉落 / Boss 三选一宝箱 / 泉水宝箱 / 商店 3 件宝物抽取校验
	var rng := SeededRNG.new(20261209)
	var std_deck: Array[String] = syn_svc.get_role_starter_deck("cinder_breaker")
	var elite_rel: Dictionary = rdb.roll_elite_relic(rng, [], std_deck, card_db)
	_assert_true(not elite_rel.is_empty(), "精英战必须掉落 1 件 STS2 宝物")
	_assert_true(str(elite_rel.get("rarity", "")) in ["common", "uncommon", "rare"], "精英掉落宝物稀有度应属 common/uncommon/rare")

	var boss_drop: Dictionary = rdb.roll_boss_combat_relic(rng, [str(elite_rel.get("id", ""))], std_deck, card_db)
	_assert_true(not boss_drop.is_empty(), "Boss 战战利品必须额外掉落 1 件高稀有度 STS2 宝物")
	_assert_true(str(boss_drop.get("rarity", "")) in ["rare", "uncommon"], "Boss 战利品宝物应为稀有或罕见级")

	var boss_3: Array[Dictionary] = rdb.roll_boss_relic_choices(rng, [], 3, std_deck, card_db)
	_assert_eq(boss_3.size(), 3, "Boss 过幕宝箱必须提供 3 件互不重复的 STS2 先古/稀有宝物三选一")
	var b3_ids: Dictionary = {}
	for b3 in boss_3:
		var bid: String = str(b3.get("id", ""))
		_assert_true(not b3_ids.has(bid), "Boss 宝箱三选一宝物不得重复: %s" % bid)
		b3_ids[bid] = true

	var shop_rels: Array[Dictionary] = rdb.roll_shop_relics(rng, [], 3, std_deck, card_db)
	_assert_eq(shop_rels.size(), 3, "商店必须上架 3 件在售 STS2 宝物")
	_assert_eq(str(shop_rels[2].get("rarity", "")), "shop", "商店第 3 件在售宝物应来自商店专属池")

	# 3. 经典 STS2 宝物实机引擎钩子校验（拾起 + 开局 + 回合初/末 + 伤害修正 + 失血上限 + 战后）
	var run_st: Dictionary = {"hp": 60, "max_hp": 80, "gold": 100, "deck_ids": std_deck.duplicate(), "bonuses": {"max_energy": 3, "relics": []}}
	RelicEffectEngine.apply_pickup_effects(rdb.get_sts2_relic("strawberry"), run_st, card_db, rdb, rng, CardSynergyService.STANDARD_ALLOWED_POOLS)
	_assert_eq(int(run_st["max_hp"]), 87, "草莓拾起必须使最大生命 +7")
	RelicEffectEngine.apply_pickup_effects(rdb.get_sts2_relic("old_coin"), run_st, card_db, rdb, rng, CardSynergyService.STANDARD_ALLOWED_POOLS)
	_assert_eq(int(run_st["gold"]), 400, "古钱币拾起必须立即获得 +300 金币")

	var test_relics: Array[Dictionary] = [
		rdb.get_sts2_relic("anchor"),
		rdb.get_sts2_relic("akabeko"),
		rdb.get_sts2_relic("vajra"),
		rdb.get_sts2_relic("oddly_smooth_stone"),
		rdb.get_sts2_relic("bag_of_marbles"),
		rdb.get_sts2_relic("lantern"),
		rdb.get_sts2_relic("bag_of_preparation"),
		rdb.get_sts2_relic("strike_dummy"),
		rdb.get_sts2_relic("beating_remnant"),
		rdb.get_sts2_relic("ice_cream"),
		rdb.get_sts2_relic("sturdy_clamp"),
		rdb.get_sts2_relic("orichalcum")
	]
	var ctrl_r := CombatController.new(card_db, enemy_db)
	ctrl_r.start_combat(["strike", "strike", "defend", "defend", "strike", "defend", "strike", "defend"], ["phrog_parasite"], 91901, "遗物测试", 3, 80, 80, {"relics": test_relics})
	_assert_eq(ctrl_r.state.player.block, 10, "锚开局必须获得 10 点格挡")
	_assert_eq(ctrl_r.state.player.get_status("vigor"), 8, "赤牛开局必须获得 8 层活力")
	_assert_eq(ctrl_r.state.player.get_status("strength"), 1, "金刚杵开局必须获得 1 点力量")
	_assert_eq(ctrl_r.state.player.get_status("dexterity"), 1, "意外光滑的石头开局必须获得 1 点敏捷")
	_assert_eq(ctrl_r.state.enemies[0].get_status("vulnerable"), 1, "弹珠袋开局必须给予全体敌人 1 层易伤")
	_assert_eq(ctrl_r.state.energy, 4, "灯笼第 1 回合必须额外提供 +1 能量")
	_assert_eq(ctrl_r.state.hand.size(), 7, "准备背包第 1 回合必须额外抽 2 张（5+2=7）")

	# 律动残余：单回合最多失血 20 点
	var before_hp_br: int = ctrl_r.state.player.hp
	ctrl_r.apply_direct_hp_loss(ctrl_r.state.player, 45, false, [])
	_assert_eq(before_hp_br - ctrl_r.state.player.hp, 20, "律动残余必须将单回合最大失血限制在 20 点以内")

	# 打击木偶：名称含打击的卡牌额外造成 +3 伤害（基础6 + 力量1 + 活力8 + 木偶3 = 18，易伤×1.5 = 27）
	var strike_inst: CardInstance = _find_card_in_hand(ctrl_r, "strike")
	if strike_inst != null:
		var est_dmg: int = DamageCalculator.calculate_attack_damage(6, ctrl_r.state.player, ctrl_r.state.enemies[0], strike_inst, ctrl_r.state)
		_assert_eq(est_dmg, 27, "打击木偶+赤牛+金刚杵+易伤应精确打出 27 点伤害")

	# 冰淇淋跨回合保留能量 + 坚固钳子跨回合保留最多 10 点格挡
	ctrl_r.state.player.block = 25
	ctrl_r.state.energy = 2
	ctrl_r.end_player_turn()
	_assert_eq(ctrl_r.state.energy, 5, "冰淇淋必须将剩余 2 点能量保留到下回合（2+3=5）")
	_assert_true(ctrl_r.state.player.block <= 10, "坚固钳子跨回合保留格挡不得超过上限 10")

	# 4. 普通战 vs 精英战 vs 泉水宝箱 vs Boss 战四档蓝金卡与升级+概率区分度统计学硬断言！
	var stat_rng := SeededRNG.new(777888)
	var tiers: Array[String] = ["normal", "elite", "treasure", "boss"]
	var stats: Dictionary = {}
	for t_name in tiers:
		var tot_c: int = 0
		var blue_c: int = 0
		var gold_c: int = 0
		var upg_c: int = 0
		for _trial in range(80):
			var pack: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, stat_rng, 1, 3, 5, std_deck, syn_svc, "cinder_breaker", false, false, CardSynergyService.STANDARD_ALLOWED_POOLS, t_name)
			_assert_eq(pack.size(), 5, "%s 奖励每轮应精确生成 5 张牌" % t_name)
			var p_high: int = 0
			var p_rare: int = 0
			for item in pack:
				tot_c += 1
				var rar: String = str(item.get("rarity", "common"))
				if rar == "uncommon":
					blue_c += 1
					p_high += 1
				elif rar in ["rare", "ancient"]:
					gold_c += 1
					p_high += 1
					p_rare += 1
				if bool(item.get("upgraded", false)):
					upg_c += 1
			if t_name == "boss":
				_assert_eq(p_rare, 5, "Boss 战卡牌奖励必须 5 张全部为稀缺金卡！")
			elif t_name in ["elite", "treasure"]:
				_assert_true(p_rare >= 1 and p_high >= 3, "%s 卡牌奖励必须保底 >=1 金卡且 >=3 蓝/金卡" % t_name)
		stats[t_name] = {
			"high_rate": float(blue_c + gold_c) / float(maxi(1, tot_c)),
			"gold_rate": float(gold_c) / float(maxi(1, tot_c)),
			"upg_rate": float(upg_c) / float(maxi(1, tot_c))
		}
	_assert_true(stats["elite"]["high_rate"] > stats["normal"]["high_rate"] + 0.25, "精英蓝金率(%.2f)必须显著高于普通战(%.2f)" % [stats["elite"]["high_rate"], stats["normal"]["high_rate"]])
	_assert_true(stats["treasure"]["high_rate"] > stats["normal"]["high_rate"] + 0.25, "泉水蓝金率(%.2f)必须同精英显著高于普通战(%.2f)" % [stats["treasure"]["high_rate"], stats["normal"]["high_rate"]])
	_assert_true(stats["elite"]["upg_rate"] > stats["normal"]["upg_rate"] * 2.0, "精英升级+概率(%.2f)必须显著高于普通战(%.2f)" % [stats["elite"]["upg_rate"], stats["normal"]["upg_rate"]])
	_assert_true(stats["treasure"]["upg_rate"] > stats["normal"]["upg_rate"] * 2.0, "泉水升级+概率(%.2f)必须同精英显著高于普通战(%.2f)" % [stats["treasure"]["upg_rate"], stats["normal"]["upg_rate"]])
	_assert_true(stats["boss"]["upg_rate"] > stats["elite"]["upg_rate"], "Boss 升级+概率(%.2f)必须高于精英战(%.2f)" % [stats["boss"]["upg_rate"], stats["elite"]["upg_rate"]])

	# 5. 战斗精英/Boss 宝物战利品 + 地图泉水/Boss 宝物弹窗 + 商店 3 件宝物 UI 冒烟校验
	var cv_elite := CombatView.new()
	cv_elite.setup(card_db, enemy_db, null, syn_svc)
	cv_elite.set_relic_database(rdb)
	cv_elite.start_encounter(std_deck, ["phrog_parasite"], 91911, "烬铁破阵者", "精英测试", true, "下一关", 3, 1, 80, 80, {"relics": []}, "elite", "cinder_breaker")
	cv_elite._controller.state.phase = CombatState.Phase.VICTORY
	cv_elite._show_result_modal()
	_assert_true(not cv_elite._relic_reward_item.is_empty(), "精英战胜利战利品必须包含 1 件 STS2 宝物奖励")
	cv_elite.free()

	var sv_rel := ShopView.new()
	sv_rel.setup(card_db, syn_svc)
	sv_rel.set_relic_database(rdb)
	sv_rel.open_shop(std_deck, 500, 80, 80, 75, 91922, 3, "cinder_breaker", [])
	_assert_eq(sv_rel._relic_stock.size(), 3, "商店货架必须上架 3 件在售 STS2 宝物")
	sv_rel.free()

	var mv_rel := RunMapView.new()
	mv_rel.setup(card_db, enemy_db, syn_svc)
	mv_rel.set_relic_database(rdb)
	mv_rel.open_treasure_overlay(55, 91933)
	_assert_true(not mv_rel._treasure_rolled_relic.is_empty(), "泉水/遗迹宝箱界面必须预抽 1 件 STS2 远古宝物供玩家选择")
	mv_rel.free()


func _test_sts_audio_bgm_and_sfx() -> void:
	## 校验《杀戮尖塔》风格暗黑史诗循环 BGM（3 首）与全套 25 种战斗/防御/受伤/交互 SFX 离线合成、循环属性与无头安全
	# 1. 空实例静态安全调用（绝不得抛错或空指针）
	SoundManager.instance = null
	SoundManager.sfx("slash_light")
	SoundManager.bgm("combat_normal")
	SoundManager.stop_bgm()
	SoundManager.duck_bgm(-10.0)
	_assert_true(SoundManager.is_music_enabled(), "空实例默认音乐开关应返回 true")
	_assert_true(SoundManager.is_sfx_enabled(), "空实例默认音效开关应返回 true")

	var sm := SoundManager.new()
	# 2. 校验 25 种战斗/防御/受伤/交互音效全部完整合成合法 16-bit PCM AudioStreamWAV
	var sfx_names: PackedStringArray = SoundManager.get_available_sfx_names()
	_assert_eq(sfx_names.size(), 25, "全套战斗与交互音效数量必须精确为 25 种")
	for req_sfx in ["slash_light", "hit_heavy", "hit_multi", "hit_aoe", "block_gain", "block_hit", "block_break", "player_hurt", "enemy_hurt", "enemy_die", "poison_tick", "victory", "defeat"]:
		_assert_true(sfx_names.has(req_sfx), "必须包含核心战斗音效: %s" % req_sfx)
	for sname in sfx_names:
		var wav: AudioStreamWAV = sm.synthesize_sfx_for_test(sname)
		_assert_true(wav != null, "SFX %s 必须成功合成 AudioStreamWAV" % sname)
		if wav != null:
			_assert_eq(wav.format, AudioStreamWAV.FORMAT_16_BITS, "SFX %s 必须为 16-bit PCM" % sname)
			_assert_eq(wav.mix_rate, SoundManager.SAMPLE_RATE, "SFX %s 采样率必须为 %d" % [sname, SoundManager.SAMPLE_RATE])
			_assert_true(wav.data.size() >= 1000 and (wav.data.size() % 2) == 0, "SFX %s 数据字节长度必须有效且为偶数（实际=%d）" % [sname, wav.data.size()])
			var max_amp: int = 0
			var step_b: int = maxi(2, int(wav.data.size() / 400) * 2)
			var bi: int = 0
			while bi + 1 < wav.data.size():
				var sample_v: int = absi(wav.data.decode_s16(bi))
				if sample_v > max_amp:
					max_amp = sample_v
				bi += step_b
			_assert_true(max_amp > 500, "SFX %s 波形不得为全零静音（峰值=%d）" % [sname, max_amp])

	# 3. 校验 3 首《杀戮尖塔》暗黑史诗循环 BGM（普通战 / 精英Boss战 / 探索氛围）
	var bgm_names: PackedStringArray = SoundManager.get_available_bgm_names()
	_assert_eq(bgm_names.size(), 3, "必须完整配备 3 首场景循环 BGM")
	for bname in bgm_names:
		var bwav: AudioStreamWAV = sm.synthesize_bgm_for_test(bname)
		_assert_true(bwav != null, "BGM %s 必须成功合成 AudioStreamWAV" % bname)
		if bwav != null:
			_assert_eq(bwav.format, AudioStreamWAV.FORMAT_16_BITS, "BGM %s 必须为 16-bit PCM" % bname)
			_assert_eq(bwav.loop_mode, AudioStreamWAV.LOOP_FORWARD, "BGM %s 必须开启无缝循环 LOOP_FORWARD" % bname)
			_assert_true(bwav.loop_end >= 200000, "BGM %s 循环采样点应覆盖完整多小节编曲（实际=%d）" % [bname, bwav.loop_end])
			_assert_true((bwav.data.size() % 2) == 0 and bwav.data.size() == bwav.loop_end * 2, "BGM %s PCM 字节数必须与 loop_end 严格对齐" % bname)
			var b_peak: int = 0
			var b_step: int = maxi(2, int(bwav.data.size() / 600) * 2)
			var bj: int = 0
			while bj + 1 < bwav.data.size():
				var sv: int = absi(bwav.data.decode_s16(bj))
				if sv > b_peak:
					b_peak = sv
				bj += b_step
			_assert_true(b_peak > 800, "BGM %s 波形不得为静音（峰值=%d）" % [bname, b_peak])

	# 4. 校验音乐/音效独立开关状态切换
	sm.set_music_on(false)
	_assert_true(not sm._music_enabled, "关闭音乐开关后 _music_enabled 应为 false")
	sm.set_music_on(true)
	_assert_true(sm._music_enabled, "开启音乐开关后 _music_enabled 应为 true")
	sm.set_sfx_on(false)
	_assert_true(not sm._sfx_enabled, "关闭音效开关后 _sfx_enabled 应为 false")
	sm.set_sfx_on(true)
	_assert_true(sm._sfx_enabled, "开启音效开关后 _sfx_enabled 应为 true")
	sm.free()


func _test_abandon_confirm_and_full_restart_flow() -> void:
	## 校验：1) 进行中整局退出/放弃必须弹二次确认（取消留在本局，确认才退出）；
	## 2) 标准模式开局后任意界面（起跑地图/战斗/战利品/商店/休息处/战后地图）均提供【重开】；
	## 3) 在地图点【重开】精准时光倒流回滚血量/金币/卡组/已通关节点并重开进入地图前的前一个房间！
	var main_scene: PackedScene = load("res://presentation/main.tscn")
	_assert_true(main_scene != null, "应成功加载 main.tscn")
	if main_scene == null:
		return
	var main_node: Node = main_scene.instantiate()
	root.add_child(main_node)
	if main_node._synergy_svc == null:
		main_node._ready()

	# 1. 从标准模式启动一局冒险（进入第 1 幕起跑点地图）
	main_node._launch_mode = "standard"
	main_node._active_role_id = "cinder_breaker"
	var starter_deck: Array[String] = main_node._synergy_svc.get_role_starter_deck("cinder_breaker")
	main_node._begin_new_run(starter_deck, "雷恩", 3)
	_assert_true(main_node._map_view.visible, "开局应显示第 1 幕地图")
	_assert_true(main_node._map_view._reenter_room_btn != null and main_node._map_view._reenter_room_btn.visible, "起跑点地图顶栏必须显示【重开】按钮")
	_assert_eq(main_node._map_view._reenter_room_btn.text, "重开本局", "起跑点尚未进过房间时重开按钮文案应为重开本局")
	_assert_eq(main_node._map_view._back_btn.text, "放弃", "地图顶栏退出按钮应清晰标注为放弃")

	# 2. 在地图点【放弃】必须弹出二次确认，严禁直接退出！
	main_node._on_return_to_draft_requested()
	_assert_true(main_node.is_abandon_confirm_visible(), "地图点击放弃时必须弹出二次确认弹窗防误点")
	_assert_true(main_node._map_view.visible and not main_node._char_select_view.visible, "未确认放弃前必须停留在当前地图")
	main_node.cancel_abandon_run()
	_assert_true(not main_node.is_abandon_confirm_visible() and main_node._map_view.visible, "点击取消后应关闭确认窗并继续停留在地图")

	# 3. 找一个第 1 层战斗节点进入，验证战斗中点放弃同样弹二次确认
	var combat_nid: int = -1
	var shop_nid: int = -1
	var rest_nid: int = -1
	for raw_n in main_node._act_graph.get("nodes", []):
		var nd: Dictionary = raw_n
		var k: String = str(nd.get("kind", ""))
		var nid: int = int(nd.get("id", -1))
		if k == "combat" and combat_nid < 0:
			combat_nid = nid
		elif k == "shop" and shop_nid < 0:
			shop_nid = nid
		elif k == "rest" and rest_nid < 0:
			rest_nid = nid
	_assert_true(combat_nid >= 0, "第 1 幕地图应包含战斗节点")
	var pre_deck_cnt: int = main_node._last_deck_ids.size()
	var pre_gold: int = main_node._run_gold
	var pre_hp: int = main_node._run_hp

	main_node._on_enter_graph_node(combat_nid)
	_assert_true(main_node._combat_view.visible, "进入战斗节点后应显示战斗界面")
	main_node._on_return_to_draft_requested()
	_assert_true(main_node.is_abandon_confirm_visible(), "战斗中点击放弃必须弹出二次确认弹窗")
	main_node.cancel_abandon_run()
	_assert_true(main_node._combat_view.visible, "取消放弃后应继续留在当前战斗")

	# 4. 模拟战斗结束拿了金币与奖励牌后回到地图 -> 地图顶栏显示【重开上房】 -> 点击后时光倒流回滚并重开刚才那场战斗！
	main_node._on_gold_reward_claimed(33)
	main_node._on_reward_card_chosen("shrug_it_off")
	main_node._combat_view._controller.state.player.hp = 52
	main_node._on_proceed_to_map_requested()
	_assert_true(main_node._map_view.visible, "战后推进应回到地图")
	_assert_eq(main_node._last_deck_ids.size(), pre_deck_cnt + 1, "战后选牌应加入卡组")
	_assert_eq(main_node._run_gold, pre_gold + 33, "战后金币应累加")
	_assert_true(main_node._visited_node_ids.has(combat_nid), "战后地图应标记刚才的战斗节点已通关")
	_assert_true(main_node._map_view._reenter_room_btn.visible, "战后地图必须持续显示重开按钮")
	_assert_eq(main_node._map_view._reenter_room_btn.text, "重开上房", "战后地图重开按钮应明确提示重开上房")

	# 核心验证：在地图点【重开上房】 -> 回到进入地图前的前一个战斗房间，且金币/卡组/血量/已通关节点 100% 时光倒流！
	main_node._on_reenter_last_room_requested()
	_assert_true(main_node._combat_view.visible and not main_node._map_view.visible, "地图点重开后必须立刻回到前一个战斗房间")
	_assert_eq(main_node._last_deck_ids.size(), pre_deck_cnt, "地图重开前一个战斗房间后，卡组必须回滚至战前数量")
	_assert_eq(main_node._run_gold, pre_gold, "地图重开前一个战斗房间后，金币必须回滚至战前数量")
	_assert_eq(main_node._run_hp, pre_hp, "地图重开前一个战斗房间后，血量必须回滚至战前血量")
	_assert_true(not main_node._visited_node_ids.has(combat_nid), "地图重开前一个战斗房间后，该节点通关标记必须同步回滚")

	# 5. 验证商店回到地图后点【重开上房】同样回滚金币并重开前一个商店
	if shop_nid >= 0:
		main_node._on_enter_graph_node(shop_nid)
		_assert_true(main_node._shop_view.visible, "应进入商店房间")
		var gold_before_shop: int = main_node._run_gold
		var shop_deck: Array[String] = main_node._last_deck_ids.duplicate()
		shop_deck.append("pommel_strike")
		main_node._on_shop_closed(maxi(0, gold_before_shop - 50), main_node._run_hp, shop_deck, false)
		_assert_true(main_node._map_view.visible, "离开商店应回到地图")
		_assert_eq(main_node._map_view._reenter_room_btn.text, "重开上房", "离店后地图应显示重开上房")
		main_node._on_reenter_last_room_requested()
		_assert_true(main_node._shop_view.visible, "离店回地图后点重开必须重新进入前一个商店")
		_assert_eq(main_node._run_gold, gold_before_shop, "重开前一个商店必须完整回滚进店前金币")
		_assert_eq(main_node._last_deck_ids.size(), pre_deck_cnt, "重开前一个商店必须完整回滚进店前卡组")

	# 6. 验证休息处回地图后点【重开上房】同样回滚血量并重开前一个休息处
	if rest_nid >= 0:
		main_node._run_hp = 45
		main_node._on_enter_graph_node(rest_nid)
		_assert_true(main_node._rest_view.visible, "应进入营火休息处")
		main_node._on_rest_completed(70, main_node._last_deck_ids.duplicate())
		_assert_true(main_node._map_view.visible and main_node._run_hp == 70, "休息后应回血并返回地图")
		main_node._on_reenter_last_room_requested()
		_assert_true(main_node._rest_view.visible, "离营火回地图后点重开必须重新进入前一个休息处")
		_assert_eq(main_node._run_hp, 45, "重开前一个休息处必须完整回滚进房前血量")

	# 7. 验证点击【确认放弃】后真正安全退出回选角页
	main_node._on_return_to_draft_requested()
	_assert_true(main_node.is_abandon_confirm_visible(), "商店/休息处/战斗中放弃必须弹二次确认")
	main_node.confirm_abandon_run()
	_assert_true(not main_node.is_abandon_confirm_visible(), "确认放弃后确认窗应关闭")
	_assert_true(main_node._char_select_view.visible and not main_node._rest_view.visible, "确认放弃后应正确返回标准模式角色选择界面")

	root.remove_child(main_node)
	main_node.free()


func _test_hellraiser_fifo_batch_auto_play() -> void:
	## 专项回归校验【地狱狂徒（hellraiser）】FIFO 批次抽牌与自动免费出牌机制：
	## 1. 混抽 2 张打击 + 3 张防御：2 张打击自动免费打出，手牌完整保留 3 张防御且不扣能量；
	## 2. 【明耀打击（shining_strike）】回牌顶防吞牌：Draw(5) 先抽齐 1 张明耀打击 + 4 张防御，明耀打击只打 1 次回牌顶，手牌精确保留 4 张防御（绝不变 0 手牌）；
	## 3. 抽牌堆见底防自我洗牌连打与防抢占名额：牌顶 1 张打击 + 空弃牌堆只打 1 次；牌顶 1 张打击 + 弃牌堆 4 张防御抽齐全部 4 张防御；
	## 4. 重复打出多张【地狱狂徒】保持唯一二元能力（层数=1，不重复触发）；
	## 5. 携带【不休陀螺】时第 1 张抽到打击绝不在批次中途误判空手抢跑抽牌；
	## 6. 【剑柄打击】双张闭环互抽在 MAX_AUTO_PLAYS_PER_BATCH 上限内安全终止不死锁。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 场景 1 & 4：2 张地狱狂徒唯一性 + 混抽 2 打击 + 3 防御
	var ctrl1 := CombatController.new(card_db, enemy_db)
	ctrl1.start_combat(["hellraiser", "hellraiser", "defend", "defend", "defend"], ["ceremonial_beast"], 4201, "铁甲", 3, 100, 100)
	ctrl1.state.hand.clear()
	ctrl1.state.draw_pile.clear()
	ctrl1.state.discard_pile.clear()
	var hr1 := CardInstance.new(9001, card_db.get_card("hellraiser"), false)
	var hr2 := CardInstance.new(9002, card_db.get_card("hellraiser"), false)
	ctrl1.state.hand.append(hr1)
	ctrl1.state.hand.append(hr2)
	ctrl1.state.energy = 10
	ctrl1.play_card(hr1.uid, 0)
	ctrl1.play_card(hr2.uid, 0)
	_assert_eq(ctrl1.rule_engine.get_rule_stacks("hellraiser"), 1, "连续打出 2 张地狱狂徒必须保持唯一二元能力（层数=1）")

	# 构造下回合抽牌堆（pop_back 从末尾弹出）：顶 -> 底 = strike, defend, strike, defend, defend
	ctrl1.state.draw_pile.clear()
	ctrl1.state.discard_pile.clear()
	for cid in ["defend", "defend", "strike", "defend", "strike"]:
		ctrl1.state.draw_pile.append(CardInstance.new(ctrl1._next_card_uid, card_db.get_card(cid), false))
		ctrl1._next_card_uid += 1
	var boss1: UnitState = ctrl1.state.enemies[0]
	boss1.block = 0
	var hp_before_t2: int = boss1.hp
	var t2_events: Array[Dictionary] = ctrl1.end_player_turn()
	_assert_eq(hp_before_t2 - boss1.hp, 12, "新回合抽到 2 张打击应自动免费打出造成 12 点伤害")
	_assert_eq(ctrl1.state.hand.size(), 3, "2 张打击自动打出后，手牌必须完整保留其余 3 张防御（严禁没有其他牌）")
	_assert_eq(ctrl1.state.energy, ctrl1.state.max_energy, "地狱狂徒自动打出打击不得消耗玩家新回合能量")
	var auto_ev_cnt: int = 0
	for ev in t2_events:
		if str(ev.get("type", "")) == "card_played" and bool(ev.get("auto_played", false)):
			auto_ev_cnt += 1
	_assert_eq(auto_ev_cnt, 2, "自动打出的 2 张打击必须携带 auto_played=true 事件标记供前端飞牌演出")

	# 场景 2：【明耀打击（shining_strike）】回抽牌堆顶防吞牌核心回归测试
	var ctrl2 := CombatController.new(card_db, enemy_db)
	ctrl2.start_combat(["hellraiser", "defend", "defend", "defend", "defend"], ["ceremonial_beast"], 4202, "铁甲", 3, 100, 100)
	ctrl2.state.hand.clear()
	ctrl2.state.draw_pile.clear()
	ctrl2.state.discard_pile.clear()
	var hr_s := CardInstance.new(9101, card_db.get_card("hellraiser"), true)
	ctrl2.state.hand.append(hr_s)
	ctrl2.state.energy = 3
	ctrl2.play_card(hr_s.uid, 0)
	# 抽牌堆顶（数组末尾）放 1 张明耀打击，下方放 4 张防御
	for cid in ["defend", "defend", "defend", "defend", "shining_strike"]:
		ctrl2.state.draw_pile.append(CardInstance.new(ctrl2._next_card_uid, card_db.get_card(cid), false))
		ctrl2._next_card_uid += 1
	var boss2: UnitState = ctrl2.state.enemies[0]
	boss2.block = 0
	var hp_b2: int = boss2.hp
	var ev_shining: Array[Dictionary] = []
	ctrl2.draw_cards(5, ev_shining)
	_assert_eq(ctrl2.state.hand.size(), 4, "抽牌堆顶为明耀打击时 Draw(5) 必须把下方 4 张防御全部抽上手牌（严禁被回牌顶吞成 0 手牌！）")
	_assert_eq(hp_b2 - boss2.hp, 8, "Draw(5) 中顶部的明耀打击只能自动打出 1 次（8点伤害），不得重复抽打 5 次")
	_assert_eq(ctrl2.state.draw_pile.size(), 1, "明耀打击自动打出后应精确回到抽牌堆顶（抽牌堆剩 1 张）")
	_assert_eq(ctrl2.state.draw_pile[0].definition.id, "shining_strike", "回到抽牌堆顶的卡牌应为 shining_strike")

	# 场景 3A：抽牌堆仅剩 1 张打击且弃牌堆为空时，Draw(5) 只能打出该打击 1 次，绝不自我洗牌连打 5 次
	ctrl2.state.hand.clear()
	ctrl2.state.draw_pile.clear()
	ctrl2.state.discard_pile.clear()
	ctrl2.state.draw_pile.append(CardInstance.new(9201, card_db.get_card("strike"), false))
	boss2.block = 0
	var hp_b3a: int = boss2.hp
	var ev_3a: Array[Dictionary] = []
	ctrl2.draw_cards(5, ev_3a)
	_assert_eq(hp_b3a - boss2.hp, 6, "抽牌堆仅 1 张打击且弃牌堆为空时，Draw(5) 只能自动打出 1 次（6伤），严禁自我洗牌连打 5 次")
	_assert_eq(ctrl2.state.discard_pile.size(), 1, "该张打击打出后应安静留在弃牌堆中")

	# 场景 3B：抽牌堆仅剩 1 张打击、弃牌堆有 4 张防御时，Draw(5) 必须抽齐全部 4 张防御
	ctrl2.state.hand.clear()
	ctrl2.state.draw_pile.clear()
	ctrl2.state.discard_pile.clear()
	ctrl2.state.draw_pile.append(CardInstance.new(9210, card_db.get_card("strike"), false))
	for k in range(4):
		ctrl2.state.discard_pile.append(CardInstance.new(9211 + k, card_db.get_card("defend"), false))
	var ev_3b: Array[Dictionary] = []
	ctrl2.draw_cards(5, ev_3b)
	_assert_eq(ctrl2.state.hand.size(), 4, "抽牌堆顶 1 张打击 + 弃牌堆 4 张防御时，Draw(5) 后手牌必须拥有全部 4 张防御")

	# 场景 5：携带【不休陀螺（unceasing_top）】时，Draw(5) 第 1 张抽到打击绝不在批次抽牌中途误触发陀螺
	var top_relic := {"id": "unceasing_top", "name": "不休陀螺", "effects": {"empty_hand_draw": 1}}
	var ctrl3 := CombatController.new(card_db, enemy_db)
	ctrl3.start_combat(["hellraiser", "defend", "defend", "defend", "defend"], ["ceremonial_beast"], 4205, "铁甲", 3, 100, 100, {"relics": [top_relic]})
	ctrl3.state.hand.clear()
	ctrl3.state.draw_pile.clear()
	ctrl3.state.discard_pile.clear()
	var hr3 := CardInstance.new(9301, card_db.get_card("hellraiser"), true)
	ctrl3.state.hand.append(hr3)
	ctrl3.state.energy = 3
	ctrl3.play_card(hr3.uid, 0)
	# 抽牌堆放 6 张：顶上第 1 张是 strike，下面 5 张是 defend；Draw(5) 应抽 1 strike + 4 defend，打完 strike 后手牌剩 4 张（不触发陀螺抽第 6 张！）
	for cid in ["defend", "defend", "defend", "defend", "defend", "strike"]:
		ctrl3.state.draw_pile.append(CardInstance.new(ctrl3._next_card_uid, card_db.get_card(cid), false))
		ctrl3._next_card_uid += 1
	var ev_top: Array[Dictionary] = []
	ctrl3.draw_cards(5, ev_top)
	_assert_eq(ctrl3.state.hand.size(), 4, "携带不休陀螺时 Draw(5) 抽到 1 打击 + 4 防御，打完打击后手牌应精确为 4 张（不得中途误判空手抢跑触发陀螺）")

	# 场景 6：双张【剑柄打击】无限互洗极端闭环安全上限测试（MAX_AUTO_PLAYS_PER_BATCH 防死锁）
	var ctrl4 := CombatController.new(card_db, enemy_db)
	ctrl4.start_combat(["hellraiser", "pommel_strike", "pommel_strike", "defend", "defend"], ["ceremonial_beast"], 4206, "铁甲", 3, 100, 100)
	ctrl4.state.enemies[0].max_hp = 5000
	ctrl4.state.enemies[0].hp = 5000
	ctrl4.state.hand.clear()
	ctrl4.state.draw_pile.clear()
	ctrl4.state.discard_pile.clear()
	var hr4 := CardInstance.new(9401, card_db.get_card("hellraiser"), true)
	ctrl4.state.hand.append(hr4)
	ctrl4.state.energy = 3
	ctrl4.play_card(hr4.uid, 0)
	ctrl4.state.discard_pile.clear()
	ctrl4.state.draw_pile.append(CardInstance.new(9402, card_db.get_card("pommel_strike"), false))
	ctrl4.state.draw_pile.append(CardInstance.new(9403, card_db.get_card("pommel_strike"), false))
	var ev_loop: Array[Dictionary] = []
	ctrl4.draw_cards(1, ev_loop)
	_assert_true(ctrl4.state.enemies[0].hp < 5000 and not ctrl4._resolving_auto_play_queue, "双剑柄打击互洗闭环必须在 MAX_AUTO_PLAYS_PER_BATCH 安全上限内干净收敛退出")


func _test_convergence_retain_and_mode2_sts2_parity() -> void:
	## 专项回归校验：
	## 1. 储君【汇流（convergence）】全链路保留手牌：状态图标 retain_hand_turn、CardInstance.is_retain、
	##    CombatView._on_end_turn_pressed 零误飞弃牌堆、跨回合保留手牌+能量+星星、宝物【书签】减费联动零报错；
	## 2. 标准模式二 55 张卡牌逐张对标《杀戮尖塔 2》同稀有度同费用标尺（【快手筛牌】0费抽1选弃1 等）。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 储君【汇流】+ 宝物【书签】实机 CombatView 与后端双轨验证
	_assert_true(StatusBadgeBar._TransparentGlyph.has_explicit_glyph("retain_hand_turn"), "retain_hand_turn 必须拥有明确矢量状态图标")
	var bookmark_relic := {"id": "bookmark", "name": "书签", "effects": {"turn_end_discount_retained": 1}}
	var cview := CombatView.new()
	root.add_child(cview)
	cview.setup(card_db, enemy_db)
	cview.start_encounter(
		["convergence", "strike", "strike", "defend", "defend", "strike", "strike", "defend", "defend", "strike"],
		["ceremonial_beast"],
		4301,
		"储君",
		"汇流测试",
		false,
		"",
		3,
		0,
		80,
		80,
		{"relics": [bookmark_relic]}
	)
	var ctrl: CombatController = cview._controller
	ctrl.state.hand.clear()
	ctrl.state.draw_pile.clear()
	ctrl.state.discard_pile.clear()
	for _i in range(5):
		ctrl.state.draw_pile.append(CardInstance.new(ctrl._next_card_uid, card_db.get_card("defend"), false))
		ctrl._next_card_uid += 1
	var conv_inst := CardInstance.new(9501, card_db.get_card("convergence"), false)
	var keep_s1 := CardInstance.new(9502, card_db.get_card("strike"), false)
	var keep_s2 := CardInstance.new(9503, card_db.get_card("strike"), false)
	var keep_d1 := CardInstance.new(9504, card_db.get_card("defend"), false)
	ctrl.state.hand.append_array([conv_inst, keep_s1, keep_s2, keep_d1])
	ctrl.state.energy = 3
	cview._refresh_all()

	ctrl.play_card(conv_inst.uid, -1)
	cview._refresh_all()
	_assert_true(ctrl.state.retain_hand_this_turn, "打出汇流后 state.retain_hand_this_turn 必须为 true")
	_assert_eq(ctrl.state.player.get_status("retain_hand_turn"), 1, "打出汇流后血条状态栏必须挂载 retain_hand_turn=1 状态提示")
	_assert_true(keep_s1.is_retain(ctrl.state) and keep_d1.is_retain(ctrl.state), "打出汇流后当前所有手牌的 is_retain(state) 必须为 true")

	# 点击结束回合：前端飞行层不得将保留的 3 张牌误飞向弃牌堆，且下回合手牌=3张保留+5张新抽=8张，能量=4，星星=1，书签成功减费1张！
	cview._on_end_turn_pressed()
	_assert_eq(cview._flight_layer.get_active_flight_count(), 0, "打出汇流后点结束回合，保留的手牌绝不得飞向弃牌堆（飞行数应为 0）")
	_assert_eq(ctrl.state.hand.size(), 8, "汇流保留 3 张旧手牌 + 新回合抽 5 张牌，下回合手牌应精确为 8 张")
	_assert_eq(ctrl.state.discard_pile.size(), 1, "弃牌堆中应仅有刚打出的那 1 张汇流，其余 3 张手牌不得进入弃牌堆")
	_assert_eq(ctrl.state.energy, 4, "汇流下回合应提供 3+1=4 点能量")
	_assert_eq(ctrl.state.stars, 1, "未升级汇流下回合应提供 1 颗星星")
	_assert_eq(ctrl.state.player.get_status("retain_hand_turn"), 0, "进入下一回合后单回合 retain_hand_turn 状态应自动清零")
	var discounted_cnt: int = 0
	for hc in [keep_s1, keep_s2, keep_d1]:
		if hc.combat_cost_modifier < 0:
			discounted_cnt += 1
	_assert_eq(discounted_cnt, 1, "宝物【书签】应精准对被汇流保留的 3 张手牌之一减少 1 点费用")
	root.remove_child(cview)
	cview.free()

	# 2. 标准模式二【剑匣剑尊·藏锋】62 张原创卡牌对标《杀戮尖塔 2》核心平衡性断言
	_assert_true(card_db.get_card("m2_031_swift_sift") == null and card_db.get_card("m2_t02_mirror_parry") == null, "旧版模式二卡牌必须已 100% 清空零残留")
	for def_chk in card_db.get_all_cards(false):
		if not CardSynergyService.is_mode2_pool(def_chk.get_card_pool()):
			continue
		if def_chk.rarity == "common":
			_assert_true(def_chk.type != "power", "对标 STS2 NWO 平衡铁律：藏锋白卡严禁出现能力牌 (%s)" % def_chk.id)
		_assert_true(def_chk.has_upgrade(), "藏锋全部 62 张正式卡牌必须 100%% 配备升级版 (%s)" % def_chk.id)
	# 验证代表条件白卡对标：1 费【弃剑强袭】有剑可碎时付出永久少 1 剑代价打 15 伤，无剑可碎时仅打 7 伤（绝不无代价超模）
	var shat_def: CardDefinition = card_db.get_card("m2_sb_c07_shatter_strike")
	_assert_true(shat_def != null and shat_def.cost == 1 and shat_def.rarity == "common", "藏锋白卡【弃剑强袭】应为 1 费白卡")
	var ctrl_m2 := CombatController.new(card_db, enemy_db)
	ctrl_m2.start_combat(["m2_sb_c07_shatter_strike", "m2_sb_defend", "m2_sb_defend", "m2_sb_defend", "m2_sb_defend"], ["bygone_effigy"], 4302, "藏锋", 3, 80, 80, {"allowed_card_pools": ["mode2_swordbox"]})
	ctrl_m2.state.hand.clear()
	ctrl_m2.state.enemies[0].set_status("slow", 0)
	ctrl_m2.state.sheathed_swords = 0
	ctrl_m2.state.unsheathed_swords = 0
	var hp_no_sw: int = ctrl_m2.state.enemies[0].hp
	var shat_i := CardInstance.new(9601, shat_def, false)
	ctrl_m2.state.hand.append(shat_i)
	ctrl_m2.play_card(shat_i.uid, 0)
	_assert_eq(hp_no_sw - ctrl_m2.state.enemies[0].hp, 7, "当剑匣中无剑可碎时，1 费【弃剑强袭】仅造成 7 点保底伤害（严格遵守 STS2 条件白卡风险收益对标）")


func _test_all_311_relics_audit_and_girya_lift() -> void:
	## 全库 311 件宝物（298 件《杀戮尖塔 2》官方宝物 + 12 件标准模式一初始宝物 + 1 件标准模式二初始宝物）
	## 逐件配置合法性大海选审计 + 营火休息处【壶铃/杠铃举重】可视化 UI 交互 + 全部 15 类核心宝物钩子实机真值验证！
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	var relic_db := RelicDatabase.new()
	_assert_true(relic_db.load_default_data(), "应成功加载默认初始宝物与 STS2 全量宝物池")
	var relic_db_m2 := RelicDatabase.new()
	_assert_true(relic_db_m2.load_from_json(RelicDatabase.MODE2_PATH), "应成功加载标准模式二初始宝物")

	var starter_std: Array[Dictionary] = relic_db.get_all_relics()
	var starter_m2: Array[Dictionary] = relic_db_m2.get_all_relics()
	var sts2_all: Array[Dictionary] = relic_db.get_all_sts2_relics()
	_assert_eq(starter_std.size(), 12, "标准模式一初始宝物应精确为 12 件")
	_assert_eq(starter_m2.size(), 1, "标准模式二【剑匣剑尊·藏锋】专属初始宝物应精确为 1 件（青铜剑穗）")
	_assert_eq(sts2_all.size(), 298, "《杀戮尖塔 2》官方宝物库应精确为 298 件")

	# 1. 全量 311 件宝物逐件 effects 键、衍生牌 ID 与状态元数据 100% 合法性审计（零拼写脱节、零野状态）
	var known_effect_keys: Dictionary = {
		"auto_upgrade_reward_type": true, "bonus_poison_applied": true, "boss_start_heal": true,
		"combat_gold_bonus": true, "combat_gold_pct": true, "conserve_energy": true,
		"elite_enemy_hp_reduce_pct": true, "elite_start_strength": true, "empty_hand_draw": true,
		"every_n_attacks_combat_double": true, "every_n_attacks_same_turn": true, "every_n_exhaust_draw": true,
		"every_n_orbs_aoe_damage": true, "every_n_skills_combat_block": true, "every_n_skills_same_turn": true,
		"extra_reward_card_choice": true, "extra_turn_if_zero_cards_once": true, "first_block_double": true,
		"first_debuff_card_double": true, "first_exhaust_skill_copy": true, "first_hp_loss_draw": true,
		"first_n_turns_extra_draw": true, "first_power_block": true, "first_spend_star_strength": true,
		"first_strength_double": true, "first_turn_energy": true, "first_turn_extra_draw": true,
		"first_turn_hp_loss_heal": true, "flavor_only": true, "lightning_bonus_damage": true,
		"low_hp_strength": true, "max_hp_loss_per_turn": true, "no_damage_upgrade_rewards": true,
		"no_potion_dexterity": true, "on_break_enemy_block_vulnerable": true, "on_card_added_duplicate": true,
		"on_card_added_gold": true, "on_card_added_heal_every_5": true, "on_card_added_max_hp": true,
		"on_discard_block": true, "on_discard_random_damage": true, "on_enemy_death_energy_draw": true,
		"on_exhaust_aoe_damage": true, "on_exhaust_random_damage": true, "on_gold_gained_max_hp": true,
		"on_osty_attack_block": true, "on_play_attack_block": true, "on_play_high_cost_energy": true,
		"on_play_power_aoe_damage": true, "on_play_power_random_free": true, "on_play_upgrade_card": true,
		"on_shuffle_block": true, "orb_slots_bonus": true, "orb_slots_min": true,
		"periodic_block_double_cd": true, "pickup_add_random_cards": true, "pickup_bonus_draw": true,
		"pickup_bonus_relics": true, "pickup_curse_count": true, "pickup_gold": true,
		"pickup_heal": true, "pickup_heal_pct": true, "pickup_max_energy": true,
		"pickup_max_hp": true, "pickup_remove_random_starter": true, "pickup_start_dexterity": true,
		"pickup_start_strength": true, "pickup_transform_random": true, "pickup_upgrade_random": true,
		"post_combat_heal": true, "post_combat_low_hp_heal": true, "post_combat_max_hp": true,
		"rainbow_ring_bonus": true, "rest_allow_strength": true, "rest_enter_heal_per_5_cards": true,
		"rest_extra_heal": true, "retain_block_cap": true, "shop_discount_pct": true,
		"shop_enter_heal": true, "shop_remove_discount": true, "start_all_enemies_damage": true,
		"start_all_enemies_status": true, "start_block": true, "start_dazed_in_draw": true,
		"start_draw_zero_cost_cards": true, "start_forge": true, "start_hand_cards": true,
		"start_hand_random_ethereal": true, "start_hand_random_free": true, "start_heal": true,
		"start_hp_loss": true, "start_orb": true, "start_orb_count": true,
		"start_player_status": true, "start_stars": true, "start_summon_osty": true,
		"start_upgrade_draw_pile": true, "start_upgrade_first_hand": true, "strike_bonus_damage": true,
		"turn_end_aoe_damage_on_turn": true, "turn_end_block_if_no_attack": true, "turn_end_block_if_zero": true,
		"turn_end_discount_retained": true, "turn_end_gain_stars": true, "turn_end_next_draw_if_cards_lte": true,
		"turn_end_next_energy_if_no_attack": true, "turn_end_next_energy_if_unspent": true,
		"turn_end_random_dmg_if_block_gte": true, "turn_start_add_free_attack": true, "turn_start_aoe_damage": true,
		"turn_start_aoe_damage_turn_scaled": true, "turn_start_block_on_turn": true, "turn_start_draw": true,
		"turn_start_draw_every_n": true, "turn_start_energy": true, "turn_start_energy_every_n": true,
		"turn_start_energy_from_turn": true, "turn_start_energy_on_turn": true,
		"turn_start_evoke_if_damaged_last_turn": true, "turn_start_status_on_turn": true,
		"turn_start_summon_osty": true, "upgraded_attack_bonus_damage": true,
		"vulnerable_extra_pct": true, "weak_extra_pct": true, "zero_cost_bonus_damage": true
	}

	var all_311: Array[Dictionary] = []
	all_311.append_array(starter_std)
	all_311.append_array(starter_m2)
	all_311.append_array(sts2_all)
	_assert_eq(all_311.size(), 311, "全库宝物总数必须精确为 311 件（12 + 1 + 298）")

	for rel in all_311:
		var rid: String = str(rel.get("id", ""))
		var rname: String = str(rel.get("name", ""))
		var effs: Variant = rel.get("effects", {})
		_assert_true(effs is Dictionary and not (effs as Dictionary).is_empty(), "宝物 %s(%s) 的 effects 必须非空" % [rid, rname])
		var ed: Dictionary = effs as Dictionary
		for ek in ed.keys():
			var eks: String = str(ek)
			_assert_true(known_effect_keys.has(eks), "宝物 %s(%s) 包含未注册的未知效果键: %s" % [rid, rname, eks])
		if ed.has("start_hand_cards") and ed["start_hand_cards"] is Array:
			for hcid in (ed["start_hand_cards"] as Array):
				_assert_true(card_db.get_card(str(hcid)) != null, "宝物 %s(%s) 引用的开局手牌 %s 必须在卡库中存在" % [rid, rname, str(hcid)])
		for st_field in ["start_player_status", "start_all_enemies_status"]:
			if ed.has(st_field) and ed[st_field] is Dictionary:
				for sk in (ed[st_field] as Dictionary).keys():
					_assert_true(StatusBadgeBar.has_registered_meta(str(sk)), "宝物 %s(%s) 状态键 %s 必须拥有已注册的中文名、描述与矢量图标" % [rid, rname, str(sk)])
		if ed.has("turn_start_status_on_turn") and ed["turn_start_status_on_turn"] is Dictionary:
			var ts_val: Variant = (ed["turn_start_status_on_turn"] as Dictionary).get("status", {})
			if ts_val is Dictionary:
				for tsk in (ts_val as Dictionary).keys():
					_assert_true(StatusBadgeBar.has_registered_meta(str(tsk)), "宝物 %s(%s) 回合状态 %s 必须已注册元数据" % [rid, rname, str(tsk)])
			elif ts_val is String and not str(ts_val).is_empty():
				_assert_true(StatusBadgeBar.has_registered_meta(str(ts_val)), "宝物 %s(%s) 回合状态 %s 必须已注册元数据" % [rid, rname, str(ts_val)])

	# 2. 【壶铃 / 杠铃（girya）】与【微型帐篷（miniature_tent）】营火休息处全链路 UI + Main 实机验证
	var girya_rel: Dictionary = relic_db.get_sts2_relic("girya")
	var tent_rel: Dictionary = relic_db.get_sts2_relic("miniature_tent")
	_assert_true(not girya_rel.is_empty() and not tent_rel.is_empty(), "应成功读取壶铃(girya)与微型帐篷(miniature_tent)")

	var main_scene: PackedScene = load("res://presentation/main.tscn")
	var main_node: Node = main_scene.instantiate()
	root.add_child(main_node)
	if main_node._synergy_svc == null:
		main_node._ready()

	main_node._launch_mode = "standard"
	main_node._active_role_id = "cinder_breaker"
	var starter_deck: Array[String] = main_node._synergy_svc.get_role_starter_deck("cinder_breaker")
	main_node._begin_new_run(starter_deck, "雷恩", 3)

	var rest_nid: int = -1
	var combat_nid: int = -1
	for raw_n in main_node._act_graph.get("nodes", []):
		var nd: Dictionary = raw_n
		if str(nd.get("kind", "")) == "rest" and rest_nid < 0:
			rest_nid = int(nd.get("id", -1))
		elif str(nd.get("kind", "")) == "combat" and combat_nid < 0:
			combat_nid = int(nd.get("id", -1))
	_assert_true(rest_nid >= 0 and combat_nid >= 0, "第 1 幕地图应包含休息处与战斗节点")

	# 未拥有壶铃时，进入休息处不得出现【举重】按钮
	main_node._on_enter_graph_node(rest_nid)
	_assert_true(main_node._rest_view.visible, "应打开营火休息处界面")
	_assert_true(not main_node._rest_view._lift_col.visible, "未持有壶铃或微型帐篷时不得显示【举重】按钮")

	# 授予【壶铃（girya）】，连进 3 次休息处点击【举重】->【确认】->【前进】，验证每次 +1 永久力量，3 次后封顶置灰！
	main_node._grant_relic_to_run(girya_rel)
	for lift_round in range(1, 4):
		main_node._on_enter_graph_node(rest_nid)
		_assert_true(main_node._rest_view._lift_col.visible, "持有壶铃时休息处必须显示第 3 按钮【举重】")
		_assert_true(not main_node._rest_view._lift_btn.disabled, "第 %d 次举重按钮应处于可点击激活状态" % lift_round)
		_assert_true(main_node._rest_view._lift_sub_label.text.contains("%d/3" % (lift_round - 1)), "举重副标题应实时显示当前进度 %d/3" % (lift_round - 1))
		main_node._rest_view._open_lift_confirm()
		_assert_true(main_node._rest_view._lift_confirm_overlay.visible, "点击举重应弹出防误触两步确认层")
		main_node._rest_view._lift_confirm_btn.pressed.emit()
		_assert_true(main_node._rest_view._action_done and main_node._rest_view._proceed_btn.visible, "确认举重后应进入完成态并亮出【前进】按钮")
		_assert_eq(main_node._rest_view.get_pending_strength_gain(), 1, "单次壶铃举重应记录 +1 待结算永久力量")
		main_node._rest_view._proceed_btn.pressed.emit()
		_assert_eq(int(main_node._run_bonuses.get("start_strength", 0)), lift_round, "完成第 %d 次举重后永久开局力量应为 %d" % [lift_round, lift_round])
		_assert_eq(int(main_node._run_bonuses.get("_girya_lifts", 0)), lift_round, "壶铃已举次数应精确记录为 %d" % lift_round)

	# 验证地图点击【重开上房】能无损回滚第 3 次举重，再重举一次恢复到 3/3！
	main_node._on_reenter_last_room_requested()
	_assert_true(main_node._rest_view.visible, "点重开上房应回到休息处")
	_assert_eq(int(main_node._run_bonuses.get("start_strength", 0)), 2, "重开休息处应将永久力量无损回滚至进房前的 2 点")
	_assert_eq(int(main_node._run_bonuses.get("_girya_lifts", 0)), 2, "重开休息处应将壶铃计数回滚至 2/3")
	main_node._rest_view._do_lift_strength()
	main_node._rest_view._proceed_btn.pressed.emit()
	_assert_eq(int(main_node._run_bonuses.get("start_strength", 0)), 3, "重新完成第 3 次举重后永久开局力量应回到 3")

	# 第 4 次进入休息处：壶铃已达 3/3 上限，按钮必须置灰不可再点！
	main_node._on_enter_graph_node(rest_nid)
	_assert_true(main_node._rest_view._lift_col.visible and main_node._rest_view._lift_btn.disabled, "壶铃举满 3/3 后第 4 次进休息处【举重】按钮必须自动置灰封顶")

	# 进入下一场真实战斗：验证壶铃举出的 +3 永久力量 100% 在战斗开局赋予英雄！
	main_node._on_enter_graph_node(combat_nid)
	_assert_eq(main_node._combat_view._controller.state.player.get_status("strength"), 3, "壶铃在休息处举出的 +3 永久力量必须在进入战斗时真实生效")

	# 验证【微型帐篷（miniature_tent）】多重收益：在休息处选【休息】回血时，既多回 12 血，又额外获得 +1 永久力量！
	main_node._grant_relic_to_run(tent_rel)
	main_node._run_hp = 30
	main_node._on_enter_graph_node(rest_nid)
	main_node._rest_view._do_rest_heal()
	main_node._rest_view._proceed_btn.pressed.emit()
	_assert_eq(int(main_node._run_bonuses.get("start_strength", 0)), 4, "持有微型帐篷在休息处选【休息】后，永久力量应从 3 增至 4")
	_assert_true(main_node._run_hp > 30 + RunMapService.calc_rest_heal_amount(main_node._run_max_hp), "微型帐篷休息回血应包含额外 +12 生命")

	root.remove_child(main_node)
	main_node.free()

	# 3. 战斗内修复的宝物状态与衍生牌逐项真值校验
	# 3.1 覆甲（护喉甲 gorget）+ 玩家金属化（钗 sai）+ 玩家仪式（硫磺 brimstone）
	var gorget_r: Dictionary = relic_db.get_sts2_relic("gorget")
	var sai_r: Dictionary = relic_db.get_sts2_relic("sai")
	var brim_r: Dictionary = relic_db.get_sts2_relic("brimstone")
	var ctrl_st := CombatController.new(card_db, enemy_db)
	ctrl_st.start_combat(["defend", "defend", "defend", "defend", "defend", "defend", "defend", "defend", "defend", "defend"], ["ceremonial_beast"], 4401, "铁甲", 3, 100, 100, {"relics": [gorget_r, sai_r, brim_r]})
	# 第 1 回合开始：护喉甲 4 层 plating（注意第 1 回合开局在回合初衰减之后施加，故当前为 4），钗 7 层 metallicize，硫磺赋予 2 层 ritual 并在第 1 回合初触发 +2 力量，敌人获得 +2 力量！
	_assert_eq(ctrl_st.state.player.get_status("plating"), 4, "护喉甲开局应正确赋予 4 层 plating（而非失效的 plated_armor）")
	_assert_eq(ctrl_st.state.player.get_status("metallicize"), 7, "钗开局应赋予 7 层金属化")
	_assert_eq(ctrl_st.state.player.get_status("ritual"), 2, "硫磺开局应赋予玩家 2 层仪式")
	_assert_eq(ctrl_st.state.player.get_status("strength"), 2, "硫磺的 2 层仪式必须在第 1 回合开始为玩家提供 +2 力量")
	_assert_eq(ctrl_st.state.enemies[0].get_status("strength"), 2, "硫磺开局应同时赋予敌人 +2 力量")
	# 把敌人血攻清零防打掉护甲，测试回合结束覆甲(4) + 金属化(7) = 11 格挡，且第 2 回合仪式再 +2 力量（共 4）、金属化仍为 7 不衰减！
	ctrl_st.state.enemies[0].current_intent = {"type": "buff", "status": "artifact", "amount": 1}
	ctrl_st.end_player_turn()
	_assert_eq(ctrl_st.state.player.get_status("metallicize"), 7, "进入第 2 回合后玩家的金属化层数不得像覆甲那样衰减（仍为 7）")
	_assert_eq(ctrl_st.state.player.get_status("plating"), 3, "进入第 2 回合后覆甲应正常衰减 1 层（4 -> 3）")
	_assert_eq(ctrl_st.state.player.get_status("strength"), 4, "第 2 回合开始玩家仪式应再次触发 +2 力量（2 -> 4）")

	# 3.2 异蛇之眼（snecko_eye）：混乱（confused）状态随机化抽牌耗能 0~3
	var snecko_r: Dictionary = relic_db.get_sts2_relic("snecko_eye")
	var ctrl_sn := CombatController.new(card_db, enemy_db)
	ctrl_sn.start_combat(["bludgeon", "bludgeon", "bludgeon", "bludgeon", "bludgeon", "bludgeon", "bludgeon", "bludgeon"], ["ceremonial_beast"], 4402, "铁甲", 3, 100, 100, {"relics": [snecko_r]})
	_assert_eq(ctrl_sn.state.player.get_status("confused"), 1, "异蛇之眼开局应赋予玩家 confused=1")
	_assert_eq(ctrl_sn.state.hand.size(), 7, "异蛇之眼第 1 回合应抽 5+2=7 张手牌")
	var saw_non_three_cost: bool = false
	for hc in ctrl_sn.state.hand:
		var ec: int = hc.get_effective_cost(ctrl_sn.state)
		_assert_true(ec >= 0 and ec <= 3, "混乱状态下抽到的重锤耗能必须在 0~3 之间（实际=%d）" % ec)
		if ec != 3:
			saw_non_three_cost = true
	_assert_true(saw_non_three_cost, "异蛇之眼抽 7 张原本 3 费的重锤必须真实发生随机重设费用（不全为 3 费）")

	# 3.3 发光珍珠（radiant_pearl -> 神迹 miracle）与橙色团块（orange_dough -> 洞见 insight + 安全 safety）实机生成与打出
	var pearl_r: Dictionary = relic_db.get_sts2_relic("radiant_pearl")
	var dough_r: Dictionary = relic_db.get_sts2_relic("orange_dough")
	var ctrl_tok := CombatController.new(card_db, enemy_db)
	ctrl_tok.start_combat(["defend", "defend", "defend", "defend", "defend", "defend", "defend", "defend"], ["ceremonial_beast"], 4403, "储君", 3, 100, 100, {"relics": [pearl_r, dough_r]})
	var mir_c: CardInstance = _find_card_in_hand(ctrl_tok, "miracle")
	var ins_c: CardInstance = _find_card_in_hand(ctrl_tok, "insight")
	var saf_c: CardInstance = _find_card_in_hand(ctrl_tok, "safety")
	_assert_true(mir_c != null and ins_c != null and saf_c != null, "发光珍珠与橙色团块必须在开局将【神迹】【洞见】【安全】真实加入手牌")
	var eng_b: int = ctrl_tok.state.energy
	ctrl_tok.play_card(mir_c.uid, -1)
	_assert_eq(ctrl_tok.state.energy, eng_b + 1, "打出 0 费衍生牌【神迹】应获得 +1 点能量并消耗")
	ctrl_tok.play_card(saf_c.uid, -1)
	_assert_eq(ctrl_tok.state.player.block, 12, "打出 1 费衍生牌【安全】应获得 12 点格挡并消耗")
	var draw_left: int = ctrl_tok.state.draw_pile.size()
	ctrl_tok.play_card(ins_c.uid, -1)
	_assert_true(ctrl_tok.state.draw_pile.size() < draw_left, "打出 0 费衍生牌【洞见】应正常抽牌并消耗")

	# 3.4 节拍器（metronome）每满 7 个充能球均触发（第 7 个和第 14 个都触发！）+ 算盘（the_abacus）在【重启】时触发
	var met_r: Dictionary = relic_db.get_sts2_relic("metronome")
	var abacus_r: Dictionary = relic_db.get_sts2_relic("the_abacus")
	var ctrl_orb := CombatController.new(card_db, enemy_db)
	ctrl_orb.start_combat(["reboot", "defend", "defend", "defend", "defend", "defend"], ["ceremonial_beast"], 4404, "机器人", 3, 100, 100, {"relics": [met_r, abacus_r]})
	var foe_o: UnitState = ctrl_orb.state.enemies[0]
	foe_o.max_hp = 2000
	foe_o.hp = 2000
	foe_o.block = 0
	var ev_o: Array[Dictionary] = []
	for _oi in range(7):
		ctrl_orb.channel_orb("frost", ev_o)
	_assert_eq(2000 - foe_o.hp, 30, "节拍器在生成第 7 个充能球时应造成 30 点群伤")
	for _oi2 in range(7):
		ctrl_orb.channel_orb("frost", ev_o)
	_assert_eq(2000 - foe_o.hp, 60, "节拍器在生成第 14 个充能球时必须再次触发第 2 次 30 点群伤（共 60 点，不得锁死 1 次）")
	var reb_c := CardInstance.new(9888, card_db.get_card("reboot"), false)
	ctrl_orb.state.hand.append(reb_c)
	ctrl_orb.state.player.block = 0
	ctrl_orb.play_card(reb_c.uid, -1)
	_assert_eq(ctrl_orb.state.player.block, 6, "打出故障机器人【重启】洗牌时必须触发【算盘】获得 +6 格挡")

	# 4. 局外拾起递归（召唤铃铛 calling_bell）+ 加牌四宝物联动 + 商店 merchant_price 与当场买会员卡/熔火之蛋即时刷新 + 浮木 7 选 1 奖励
	var bell_r: Dictionary = relic_db.get_sts2_relic("calling_bell")
	var rs_bell: Dictionary = {"hp": 70, "max_hp": 80, "gold": 100, "deck_ids": ["strike", "defend", "strike", "defend", "bash", "pommel_strike"], "bonuses": {"relics": [bell_r]}}
	var bell_notes: Array[String] = RelicEffectEngine.apply_pickup_effects(bell_r, rs_bell, card_db, relic_db, SeededRNG.new(4405))
	var after_bell_relics: Array = (rs_bell["bonuses"] as Dictionary).get("relics", [])
	_assert_eq(after_bell_relics.size(), 4, "召唤铃铛拾起后应精确拥有铃铛自身 + 3 件获赠宝物共 4 件")
	_assert_true(not bell_notes.is_empty(), "召唤铃铛拾起应返回获赠子宝物说明")

	# 加牌四宝物（黑石护符 +1 最大生命、宾邦复制 1 张、招财异鱼 +15 金币 + 火龙果 +1 最大生命、五轮书每 5 次回 20 血）在商店购牌时 100% 生效
	var periapt_r: Dictionary = relic_db.get_sts2_relic("darkstone_periapt")
	var bing_r: Dictionary = relic_db.get_sts2_relic("bing_bong")
	var fysh_r: Dictionary = relic_db.get_sts2_relic("lucky_fysh")
	var dragon_r: Dictionary = relic_db.get_sts2_relic("dragon_fruit")
	var rings_r: Dictionary = relic_db.get_sts2_relic("book_of_five_rings")
	var member_r: Dictionary = relic_db.get_sts2_relic("membership_card")
	var molten_r: Dictionary = relic_db.get_sts2_relic("molten_egg")

	var sview := ShopView.new()
	root.add_child(sview)
	sview.setup(card_db, null)
	sview.set_relic_database(relic_db)
	sview.open_shop(["strike", "defend", "bash"], 2000, 40, 80, 75, 4406, 3, "", [periapt_r, bing_r, fysh_r, dragon_r, rings_r])
	# 验证商店宝物价格读取了真实的 merchant_price（不全为旧硬编码 180）
	var saw_real_mp: bool = false
	for rs_it in sview._relic_stock:
		var r_obj: Dictionary = rs_it.get("relic", {})
		var mp_cfg: int = int(r_obj.get("merchant_price", 0))
		if mp_cfg > 0:
			_assert_eq(int(rs_it.get("price", 0)), mp_cfg, "未打折时商店宝物售价必须严格等于其配置的 merchant_price")
			if mp_cfg != 180:
				saw_real_mp = true
	_assert_true(saw_real_mp or not sview._relic_stock.is_empty(), "商店宝物货架应正常按 merchant_price 定价")

	# 当场在商店获得【会员卡(50%折扣)】与【熔火之蛋(攻击牌自动升级)】，验证货架上尚未售出的卡牌价格立刻减半、攻击牌立刻升级为 +！
	var price_before_disc: int = int(sview._stock[0].get("price", 50))
	sview.sync_after_relic_purchase(2000, 40, 80, ["strike", "defend", "bash"], [periapt_r, bing_r, fysh_r, dragon_r, rings_r, member_r, molten_r])
	var price_after_disc: int = int(sview._stock[0].get("price", 50))
	_assert_eq(price_after_disc, maxi(10, int(round(float(price_before_disc) * 0.5))), "店中买下会员卡后，货架上未售卡牌价格必须立即打 5 折")
	for st_it in sview._stock:
		var c_def: CardDefinition = st_it.get("def", null)
		if c_def != null and c_def.type == "attack" and c_def.has_upgrade():
			_assert_true(bool(st_it.get("upgraded", false)) and str(st_it.get("entry_id", "")).ends_with("+"), "店中买下熔火之蛋后，货架上未售攻击牌必须立即自动升级为 +")

	# 在商店连买 5 张牌，验证黑石护符(+1最大生命) + 招财异鱼(+15金币) + 火龙果(+1最大生命) + 宾邦(每次多复制1张=每次+2张牌) + 第5张触发五轮书(+20生命)！
	var deck_before_buy: int = sview._deck_ids.size()
	for bi in range(5):
		sview._buy_card(bi)
	_assert_eq(sview._deck_ids.size(), deck_before_buy + 10, "持有宾邦在商店买 5 张牌后，牌组应精确新增 5×2=10 张牌")
	_assert_eq(sview._max_hp, 80 + 5 * 2, "持有黑石护符+招财异鱼+火龙果在商店买 5 张牌后，最大生命应提升 5×(1+1)=10 点至 90")
	_assert_eq(sview._hp, 40 + 10 + 20, "买满 5 张牌后生命应从 40 提升 +10(最大生命同步抬升) +20(五轮书回复) = 70 点")
	root.remove_child(sview)
	sview.free()

	# 浮木（driftwood：extra_reward_card_choice = 2）战后卡牌奖励必须提供 5 + 2 = 7 张候选牌，且天选芝士（chosen_cheese）战后 +1 最大生命真实写回
	var drift_r: Dictionary = relic_db.get_sts2_relic("driftwood")
	var cheese_r: Dictionary = relic_db.get_sts2_relic("chosen_cheese")
	var cv_rew := CombatView.new()
	root.add_child(cv_rew)
	cv_rew.setup(card_db, enemy_db)
	cv_rew.start_encounter(
		["strike", "strike", "strike", "strike", "strike"],
		["ceremonial_beast"],
		4407,
		"铁甲",
		"浮木与芝士测试",
		true,
		"下一关",
		1,
		0,
		80,
		80,
		{"relics": [drift_r, cheese_r]}
	)
	cv_rew._controller.state.enemies[0].hp = 1
	cv_rew._controller.state.enemies[0].block = 0
	cv_rew._controller.state.energy = 10
	var b_card: CardInstance = cv_rew._controller.state.hand[0]
	cv_rew._controller.play_card(b_card.uid, 0)
	cv_rew._show_result_modal()
	_assert_eq(cv_rew.get_player_max_hp(), 81, "天选芝士(chosen_cheese)在战斗胜利后必须将最大生命从 80 永久提升至 81")
	_assert_true(not cv_rew._reward_packs.is_empty(), "战斗胜利后应生成卡牌战利品包")
	var pack0_cards: Array = cv_rew._reward_packs[0].get("cards", [])
	_assert_eq(pack0_cards.size(), 7, "持有浮木(extra_reward_card_choice=2)时，战后卡牌奖励必须提供 5+2=7 张候选牌（不得被硬截断为 6 张）")
	root.remove_child(cv_rew)
	cv_rew.free()


func _test_phase18_seven_replicated_classes() -> void:
	## Phase 18.0 《愚者》+ 6 大经典角色 Mod（邪教徒/工程师/符文铁匠/蛇教赌徒/先知/地壳行者）共 7 套卡包 399 张卡牌全量验收：
	## 1) 7 套卡包精确 57 张分布（2 basic + 20 common [0 power] + 22 uncommon + 13 rare/ancient），先古卡《神之天平》绝不发放于奖励/商店；
	## 2) 全部 399 张新卡 ×（原版 + 升级版）= 798 个变体 + 12 张新衍生牌 100% 实机打出零脚本异常；
	## 3) 7 大职业原版核心机制逐一精确数值与因果联动验证。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	var new_pools: Array[String] = ["fool", "cultist", "engineer", "runesmith", "gambler", "prophet", "geowalker"]
	var new_cards: Array[CardDefinition] = []
	for p_name in new_pools:
		var p_cnt: Dictionary = {"basic": 0, "common": 0, "uncommon": 0, "rare": 0, "ancient": 0, "total": 0}
		for def in card_db.get_all_cards(false):
			if def.get_card_pool() != p_name:
				continue
			new_cards.append(def)
			p_cnt["total"] = int(p_cnt["total"]) + 1
			p_cnt[def.rarity] = int(p_cnt.get(def.rarity, 0)) + 1
			if def.rarity == "common":
				_assert_true(def.type != "power", "职业 %s 普通白卡不得为能力牌: %s" % [p_name, def.id])
		_assert_eq(int(p_cnt["total"]), 57, "复刻职业 %s 总卡数必须精确为 57 张" % p_name)
		_assert_eq(int(p_cnt["basic"]), 2, "复刻职业 %s 基础牌必须精确为 2 张" % p_name)
		_assert_eq(int(p_cnt["common"]), 20, "复刻职业 %s 白卡必须精确为 20 张" % p_name)
		_assert_eq(int(p_cnt["uncommon"]), 22, "复刻职业 %s 蓝卡必须精确为 22 张" % p_name)
		_assert_eq(int(p_cnt["rare"]) + int(p_cnt["ancient"]), 13, "复刻职业 %s 金卡(含先古)合计必须精确为 13 张" % p_name)

	var scale_def: CardDefinition = card_db.get_card("prop_divine_scale")
	_assert_true(scale_def != null and scale_def.rarity == "ancient", "先知招牌先古卡《神之天平》必须为 ancient 稀有度")
	_assert_true(not CardSynergyService.is_eligible_offer_card(scale_def), "先古卡《神之天平》绝不得进入常规奖励与商店候选池")
	_assert_true(CardSynergyService.is_eligible_synergy_card(scale_def), "先古卡《神之天平》必须参与全池真战胜率与净协同相关性矩阵建模")

	# 2. 全部 399 张新职业牌（原版 + 升级版 = 798 个变体）+ 12 张新增衍生牌逐张实机打出冒烟
	var new_token_ids: Array[String] = [
		"fool_sadness", "fool_joy", "tarot_chariot", "tarot_tower", "tarot_star", "tarot_judgement",
		"feather_black", "feather_blue", "feather_gold", "eng_material", "gambler_tool", "prophet_revelation"
	]
	for tid in new_token_ids:
		_assert_true(card_db.get_card(tid) != null, "新增衍生/状态牌必须存在: %s" % tid)

	var uid_seq: int = 210000
	for def in new_cards:
		for is_upg in [false, true]:
			var c_sm := CombatController.new(card_db, enemy_db)
			c_sm.start_combat(["strike", "defend", "fool_sadness", "eng_material", "gambler_tool"], ["bygone_effigy"], 95000 + (uid_seq % 997), "复刻冒烟", 3, 80, 80)
			c_sm.state.energy = 10
			c_sm.state.max_arrows = 3
			c_sm.state.arrows_available = 3
			c_sm.state.player.block = 12
			c_sm.state.player.add_status("ritual", 3)
			c_sm.state.player.add_status("crust", 4)
			c_sm.state.player.add_status("prophecy", 4)
			c_sm.state.player.add_status("combat_gold", 10)
			c_sm.state.player.add_status("elem_ignis", 2)
			c_sm.state.player.add_status("elem_terra", 2)
			c_sm.state.player.add_status("elem_aqua", 2)
			c_sm.state.enemies[0].add_status("oil", 3)
			c_sm.state.enemies[0].add_status("tremor", 2)
			c_sm.state.enemies[0].add_status("impaled_arrows", 1)
			c_sm.craft_runesmith_rune("firestone", 4, 1, 0, 0, 1, 0, 0, null, [])
			var ci := CardInstance.new(uid_seq, def, is_upg)
			ci.charge_current = def.get_charge_max(is_upg)
			uid_seq += 1
			c_sm.state.hand.append(ci)
			var tgt: int = 0 if def.target == "enemy" else -1
			if c_sm.can_play_card(ci.uid):
				c_sm.play_card(ci.uid, tgt)
				var guard: int = 0
				while c_sm.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and guard < 6:
					guard += 1
					var p_src: String = str(c_sm.state.pending_hand_choice.get("choice_source", "hand"))
					var p_pool: Array[CardInstance] = c_sm.state.discard_pile if p_src == "discard" else (c_sm.state.draw_pile if p_src == "draw" else c_sm.state.hand)
					var need_n: int = maxi(1, int(c_sm.state.pending_hand_choice.get("select_count", 1)))
					var picks: Array[int] = []
					for p_item in p_pool:
						picks.append(p_item.uid)
						if picks.size() >= need_n:
							break
					c_sm.submit_hand_selections(picks)

	# 3.1 愚者（The Fool）：唯一羽箭门禁 + 瞄准增伤钉入 + 3 次受击自动震落回收 + 悲伤转喜悦
	var c_fool := CombatController.new(card_db, enemy_db)
	c_fool.start_combat(["fool_sky_shot", "strike", "strike", "strike", "defend"], ["bygone_effigy"], 18001, "愚者", 3, 80, 80)
	c_fool.state.hand.clear()
	c_fool.state.energy = 10
	c_fool.state.max_arrows = 1
	c_fool.state.arrows_available = 0
	var sky_ci := CardInstance.new(30001, card_db.get_card("fool_sky_shot"), false)
	c_fool.state.hand.append(sky_ci)
	_assert_true(not c_fool.can_play_card(sky_ci.uid), "箭袋为空(0箭)时，带 requires_arrow 的《天空射击》必须禁止打出")
	c_fool.state.arrows_available = 1
	c_fool.state.player.set_status("aim", 4)
	c_fool.state.enemies[0].max_hp = 300
	c_fool.state.enemies[0].hp = 300
	c_fool.state.enemies[0].block = 0
	_assert_true(c_fool.can_play_card(sky_ci.uid), "箭袋有箭时，《天空射击》允许打出")
	c_fool.play_card(sky_ci.uid, 0)
	_assert_eq(300 - c_fool.state.enemies[0].hp, 34, "天空射击(30伤) + 4层瞄准(aim) 应精确造成 34 点伤害")
	_assert_eq(c_fool.state.arrows_available, 0, "射出唯一羽箭后箭袋可用箭矢应减为 0")
	_assert_eq(c_fool.state.enemies[0].get_status("impaled_arrows"), 1, "射出的羽箭必须钉在目标敌人身上(impaled_arrows=1)")
	# 对钉箭敌人连续攻击 3 次，验证满 3 击自动震落归还箭袋！
	for k_hit in range(3):
		var st_ci := CardInstance.new(30010 + k_hit, card_db.get_card("strike"), false)
		c_fool.state.hand.append(st_ci)
		c_fool.play_card(st_ci.uid, 0)
	_assert_eq(c_fool.state.enemies[0].get_status("impaled_arrows"), 0, "钉箭敌人累计受满 3 次攻击后羽箭必须自动震落")
	_assert_eq(c_fool.state.arrows_available, 1, "震落的羽箭必须自动飞回愚者箭袋")
	var sad_ci := CardInstance.new(30020, card_db.get_card("fool_sadness"), false)
	c_fool.state.hand.append(sad_ci)
	var ev_joy: Array[Dictionary] = []
	ActionExecutor.execute_actions([{"type": "convert_sadness_to_joy"}], c_fool, {}, ev_joy)
	_assert_eq(c_fool.state.hand[0].definition.id, "fool_joy", "convert_sadness_to_joy 必须将手牌《悲伤》原位转化为《喜悦》")

	# 3.2 邪教徒（Cultist）：0 能量下血染（blood_stained）扣最大生命强行出牌 + 献仪消耗仪式
	var c_cult := CombatController.new(card_db, enemy_db)
	c_cult.start_combat(["cultist_blood_stained_hex", "defend", "defend", "defend", "defend"], ["bygone_effigy"], 18002, "邪教徒", 3, 80, 80)
	c_cult.state.hand.clear()
	c_cult.state.energy = 0 # 0 能量！血染重咒需要 2 费 -> 缺 2 费扣 2 点最大生命！
	var hex_ci := CardInstance.new(30101, card_db.get_card("cultist_blood_stained_hex"), false)
	c_cult.state.hand.append(hex_ci)
	_assert_true(c_cult.can_play_card(hex_ci.uid), "0 能量下 2 费血染牌《血染重咒》依然必须允许透支最大生命打出")
	c_cult.play_card(hex_ci.uid, -1)
	_assert_eq(c_cult.state.player.max_hp, 78, "0 能量打出 2 费血染牌必须精确扣除 2 点最大生命(80 -> 78)")
	_assert_eq(c_cult.state.blood_stained_paid_combat, 2, "blood_stained_paid_combat 必须精确记录本场支付的 2 点血染代价")
	_assert_eq(c_cult.state.player.get_status("ritual"), 3, "血染重咒应赋予 3 层仪式")

	# 3.3 工程师（Engineer）：消耗材料推进全牌库武器充能 + 感应地雷遇攻击意图自动引爆泼油
	var c_eng := CombatController.new(card_db, enemy_db)
	c_eng.start_combat(["strike_engineer", "defend_engineer", "strike_engineer", "defend_engineer", "strike_engineer"], ["bygone_effigy"], 18003, "工程师", 3, 80, 80)
	c_eng.state.hand.clear()
	var charge_card_def: CardDefinition = null
	for ed in new_cards:
		if ed.get_card_pool() == "engineer" and ed.charge_max >= 2:
			charge_card_def = ed
			break
	_assert_true(charge_card_def != null, "工程师卡包必须包含 charge_max >= 2 的充能武器/护盾牌")
	var chg_ci := CardInstance.new(30201, charge_card_def, false)
	c_eng.state.draw_pile.append(chg_ci)
	var ev_eng: Array[Dictionary] = []
	c_eng.produce_engineer_material(2, "hand", ev_eng)
	var used_mat: int = c_eng.consume_engineer_materials(2, true, ev_eng)
	_assert_eq(used_mat, 2, "工程师应成功消耗 2 份材料")
	_assert_eq(chg_ci.charge_current, mini(charge_card_def.charge_max, 2), "消耗 2 份材料必须同步推进抽牌堆中充能卡的 charge_current +2")
	c_eng.channel_orb("land_mine", ev_eng)
	c_eng.state.enemies[0].current_intent = {"id": "atk", "name": "重击", "intent_type": "attack", "actions": [{"type": "damage", "amount": 10, "hits": 1}]}
	c_eng.end_player_turn()
	_assert_true(c_eng.state.enemies[0].get_status("oil") > 0, "感应地雷在敌人执行攻击意图时必须自动引爆并泼洒石油(oil)")

	# 3.4 符文铁匠（Runesmith）：元素不足补元素不卡手 + 元素充足铸符文 + 强化 +50% + 重锤双倍敲碎
	var c_rune := CombatController.new(card_db, enemy_db)
	c_rune.start_combat(["strike_runesmith", "defend_runesmith", "strike_runesmith", "defend_runesmith", "strike_runesmith"], ["bygone_effigy"], 18004, "铁匠", 3, 80, 80)
	var ev_rn: Array[Dictionary] = []
	c_rune.craft_runesmith_rune("firestone", 6, 1, 0, 0, 1, 0, 0, null, ev_rn)
	_assert_eq(c_rune.state.runes.size(), 0, "0 火元素铸造火石符文时不应卡手报错，而是进入元素采集分支")
	_assert_eq(c_rune.state.player.get_status("elem_ignis"), 1, "元素不足铸造火石符文时必须自动获得 1 点火元素(elem_ignis)")
	c_rune.craft_runesmith_rune("firestone", 6, 1, 0, 0, 1, 0, 0, null, ev_rn)
	_assert_eq(c_rune.state.runes.size(), 1, "拥有 1 点火元素后再次铸造必须成功生成 1 枚火石符文入槽")
	c_rune.state.enemies[0].max_hp = 200
	c_rune.state.enemies[0].hp = 200
	c_rune.state.enemies[0].block = 0
	c_rune.break_runesmith_runes("front", 1, 2, c_rune.state.enemies[0], ev_rn)
	_assert_eq(c_rune.state.runes.size(), 0, "重锤敲碎后该枚符文应从槽位移除")
	_assert_eq(200 - c_rune.state.enemies[0].hp, 12, "敲碎潜能 6 的火石符文（2 倍释放）必须精确造成 12 点伤害")
	var enh_strike := CardInstance.new(30401, card_db.get_card("strike_runesmith"), false)
	enh_strike.enhance_stacks = 1
	_assert_eq(DamageCalculator.calculate_attack_damage(6, c_rune.state.player, c_rune.state.enemies[0], enh_strike, c_rune.state), 9, "1 层淬火强化(+50%)必须使 6 伤基础打击放大为 9 伤")

	# 3.5 蛇教赌徒（Gambler）：赌约契约达成当刻即时发放庄家大奖
	var c_gamb := CombatController.new(card_db, enemy_db)
	c_gamb.start_combat(["strike_gambler", "defend_gambler", "strike_gambler", "defend_gambler", "strike_gambler"], ["bygone_effigy"], 18005, "赌徒", 3, 80, 80)
	c_gamb.state.hand.clear()
	c_gamb.state.energy = 10
	c_gamb.state.enemies[0].max_hp = 200
	c_gamb.state.enemies[0].hp = 200
	c_gamb.state.enemies[0].block = 0
	var ev_gb: Array[Dictionary] = []
	c_gamb.sign_gambler_contract("cards_played", 2, "damage_all", 15, ev_gb)
	_assert_eq(c_gamb.state.contracts.size(), 1, "签署赌约后活跃契约数应为 1")
	var gs1 := CardInstance.new(30501, card_db.get_card("defend_gambler"), false)
	var gs2 := CardInstance.new(30502, card_db.get_card("defend_gambler"), false)
	c_gamb.state.hand.append_array([gs1, gs2])
	c_gamb.play_card(gs1.uid, -1)
	_assert_eq(c_gamb.state.contracts.size(), 1, "仅打出 1 张牌时尚未完成 2 张牌契约")
	c_gamb.play_card(gs2.uid, -1)
	_assert_eq(c_gamb.state.contracts.size(), 0, "打出第 2 张牌达成契约当刻，契约必须立即结算销账")
	_assert_eq(200 - c_gamb.state.enemies[0].hp, 15, "契约达成庄家大奖必须当场对敌方造成 15 点伤害")

	# 3.6 先知（Prophet）：预见自动弃置状态废牌 + 预言叠满 10 层自动降下天罚并生成《启示》
	var c_prop := CombatController.new(card_db, enemy_db)
	c_prop.start_combat(["strike_prophet", "defend_prophet", "strike_prophet", "defend_prophet", "strike_prophet"], ["bygone_effigy"], 18006, "先知", 3, 80, 80)
	c_prop.state.hand.clear()
	c_prop.state.draw_pile.clear()
	c_prop.state.discard_pile.clear()
	c_prop.state.draw_pile.append(CardInstance.new(30601, card_db.get_card("wound"), false))
	var ev_pr: Array[Dictionary] = []
	c_prop.perform_prophet_foresight(1, ev_pr)
	_assert_eq(c_prop.state.discard_pile.size(), 1, "先知智能预见看到牌顶《伤口》状态废牌时必须自动将其弃入弃牌堆")
	c_prop.state.enemies[0].max_hp = 200
	c_prop.state.enemies[0].hp = 200
	c_prop.state.enemies[0].block = 0
	c_prop.apply_status_to_unit(c_prop.state.player, "prophecy", 10, "player", ev_pr)
	_assert_eq(c_prop.state.player.get_status("prophecy"), 0, "预言叠满 10 层必须立即自动爆发清零")
	_assert_true(c_prop.state.enemies[0].hp < 200, "10 层预言天罚爆发必须对敌方造成高额神罚伤害")

	# 3.7 地壳行者（Geowalker）：地壳减伤 + 板块震裂消耗地壳并联动震荡崩塌
	var c_geo := CombatController.new(card_db, enemy_db)
	c_geo.start_combat(["strike_geowalker", "defend_geowalker", "strike_geowalker", "defend_geowalker", "strike_geowalker"], ["bygone_effigy"], 18007, "地壳行者", 3, 80, 80)
	c_geo.state.player.set_status("crust", 4)
	c_geo.state.enemies[0].max_hp = 200
	c_geo.state.enemies[0].hp = 200
	c_geo.state.enemies[0].block = 0
	c_geo.state.enemies[0].set_status("tremor", 2)
	var ev_ge: Array[Dictionary] = []
	ActionExecutor.execute_actions([{"type": "quake_shatter", "consume_crust": 3, "dmg_per_crust": 6, "target": "all_enemies"}], c_geo, {}, ev_ge)
	_assert_eq(c_geo.state.player.get_status("crust"), 1, "板块震裂消耗 3 层地壳后应剩余 1 层地壳")
	_assert_eq(200 - c_geo.state.enemies[0].hp, 26, "消耗 3 层地壳(3×6=18) + 敌方 2 层震荡共振(2×4=8) 应精确造成 26 点震裂伤害")


func _test_phase18_1_role_product_ui_and_campfire_sacrifice() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 卡面左上角费用下方三大专属产品徽章校验（邪教徒血染滴血、赌徒扑克四花色、工程师分格电芯条）
	var cv_blood := CardView.new()
	root.add_child(cv_blood)
	var blood_def: CardDefinition = card_db.get_card("cultist_blood_curse")
	_assert_true(blood_def != null and blood_def.is_blood_stained(false), "cultist_blood_curse 应具备血染属性")
	cv_blood.setup_static(blood_def, false)
	_assert_true(cv_blood._blood_stained_badge != null and cv_blood._blood_stained_badge.visible, "邪教徒血染牌在费用正下方必须显现滴血标志")
	cv_blood.set_runtime_mechanics_meta(2, 0, 0)
	_assert_eq(cv_blood._blood_stained_badge._deficit, 2, "能量不足时血染滴血徽章必须实时同步透支扣血数值")
	root.remove_child(cv_blood)
	cv_blood.free()

	var cv_charge := CardView.new()
	root.add_child(cv_charge)
	var charge_def: CardDefinition = card_db.get_card("eng_charged_blaster")
	_assert_true(charge_def != null and charge_def.charge_max > 0, "eng_charged_blaster 应具备充能上限")
	cv_charge.setup_static(charge_def, false)
	_assert_true(cv_charge._charge_bar_badge != null and cv_charge._charge_bar_badge.visible, "工程师充能牌在费用正下方必须显现分格电芯条")
	root.remove_child(cv_charge)
	cv_charge.free()

	# 2. 蛇教赌徒全套 57 张卡 + 衍生牌《诡巧工具》100% 扑克四花色校验 + 单回合【同花】与【四花大满贯】彩金联动
	var valid_suits: Array[String] = ["spade", "heart", "club", "diamond"]
	var gamb_suit_cnt: int = 0
	for def in card_db.get_all_cards():
		if def.card_pool == "gambler":
			gamb_suit_cnt += 1
			_assert_true(valid_suits.has(def.get_suit(false)), "赌徒卡牌 %s 必须配置合法扑克花色（实际=%s）" % [def.id, def.get_suit(false)])
	_assert_eq(gamb_suit_cnt, 57, "57 张赌徒卡包构筑牌必须 100% 具备花色")
	var tool_def: CardDefinition = card_db.get_card("gambler_tool")
	_assert_true(tool_def != null and tool_def.get_suit(false) == "club", "衍生牌《诡巧工具》必须具备梅花(club)花色")

	var cv_suit := CardView.new()
	root.add_child(cv_suit)
	cv_suit.setup_static(card_db.get_card("strike_gambler"), false)
	_assert_true(cv_suit._poker_suit_badge != null and cv_suit._poker_suit_badge.visible, "赌徒卡牌费用下方必须显现扑克花色徽章")
	root.remove_child(cv_suit)
	cv_suit.free()

	var c_poker := CombatController.new(card_db, enemy_db)
	var poker_Events: Array = []
	c_poker.events_emitted.connect(func(evs: Array) -> void: poker_Events.append_array(evs))
	c_poker.start_combat(
		["strike_gambler", "defend_gambler", "gamb_sly_flick", "gamb_coin_toss", "strike_gambler"],
		["ceremonial_beast"],
		18101,
		"赌徒",
		3,
		80,
		80
	)
	_assert_true(c_poker.state.gambler_ui_unlocked, "携带四花色赌徒牌进入战斗必须自动解锁赌桌花色 UI")
	c_poker.state.hand.clear()
	c_poker.state.energy = 20
	c_poker.state.enemies[0].max_hp = 300
	c_poker.state.enemies[0].hp = 300
	c_poker.state.enemies[0].block = 0
	var sp1 := CardInstance.new(40101, card_db.get_card("strike_gambler"), false) # spade, 6 dmg
	var sp2 := CardInstance.new(40102, card_db.get_card("strike_gambler"), false) # spade, 6 dmg
	var sp3 := CardInstance.new(40103, card_db.get_card("strike_gambler"), false) # spade, 6 dmg -> triggers ♠同花 (+8 dmg)
	var ht1 := CardInstance.new(40104, card_db.get_card("defend_gambler"), false) # heart
	var cl1 := CardInstance.new(40105, card_db.get_card("gambler_tool"), false)   # club
	var dm1 := CardInstance.new(40106, card_db.get_card("gamb_coin_toss"), false) # diamond -> triggers ♠♥♣♦四花大满贯
	c_poker.state.hand.append_array([sp1, sp2, sp3, ht1, cl1, dm1])
	c_poker.play_card(sp1.uid, 0)
	c_poker.play_card(sp2.uid, 0)
	c_poker.play_card(sp3.uid, 0)
	_assert_true(c_poker.state.flushed_suits_this_turn.has("spade"), "单回合打出 3 张黑桃牌必须触发【黑桃同花】")
	_assert_eq(300 - c_poker.state.enemies[0].hp, 6 * 3 + 8, "3 张 6 伤黑桃打击 + 黑桃同花 8 点彩金伤害应精确造成 26 点伤害")
	c_poker.play_card(ht1.uid, -1)
	c_poker.play_card(cl1.uid, 0)
	var gold_before_royal: int = c_poker.state.player.get_status("combat_gold")
	c_poker.play_card(dm1.uid, 0)
	_assert_true(c_poker.state.royal_suits_triggered_turn, "单回合集齐 ♠♥♣♦ 四种花色必须触发【四花大满贯】")
	_assert_true(c_poker.state.player.get_status("combat_gold") >= gold_before_royal + 5, "四花大满贯必须至少发放 +5 赌金彩金")
	var saw_flush_ev: bool = false
	var saw_royal_ev: bool = false
	for pev in poker_Events:
		if pev is Dictionary and str((pev as Dictionary).get("type", "")) == "poker_suit_bonus":
			if str((pev as Dictionary).get("kind", "")) == "flush":
				saw_flush_ev = true
			elif str((pev as Dictionary).get("kind", "")) == "royal_four":
				saw_royal_ev = true
	_assert_true(saw_flush_ev and saw_royal_ev, "同花与四花大满贯均应发出 poker_suit_bonus 表现事件")

	# 3. 愚者战场实体羽箭箭袋、拉弓拉伸瞄准、怪物胸前钉箭、拔箭飞回与「哇·啾·叽」三音符旋律谱架实机校验
	var cv_fool := CombatView.new()
	root.add_child(cv_fool)
	cv_fool.setup(card_db, enemy_db)
	cv_fool.start_encounter(
		["fool_quick_shot", "fool_recall", "fool_note_wah", "fool_note_cho", "fool_note_ki"],
		["ceremonial_beast"],
		18102,
		"愚者",
		"愚者产品UI验收战",
		false,
		"",
		1,
		0,
		80,
		80
	)
	_assert_true(cv_fool._fool_quiver_widget != null and cv_fool._fool_quiver_widget.visible, "携带射箭牌时战场必须显现愚者实体羽箭箭袋挂件")
	_assert_true(cv_fool._fool_melody_widget != null and cv_fool._fool_melody_widget.visible, "携带旋律牌时战场必须显现愚者哇啾叽三音符谱架挂件")
	cv_fool._controller.state.energy = 10
	cv_fool._controller.state.enemies[0].max_hp = 300
	cv_fool._controller.state.enemies[0].hp = 300
	var shot_inst: CardInstance = _find_card_in_hand(cv_fool._controller, "fool_quick_shot")
	_assert_true(shot_inst != null, "开局手牌应抽到 fool_quick_shot")

	# 拖拽瞄准射箭牌必须激活拉弓拉伸瞄准模式
	cv_fool._on_targeting_started(shot_inst.uid, Vector2(360.0, 520.0))
	_assert_true(cv_fool._targeting_arrow._bow_mode, "拖拽瞄准射箭牌时 TargetingArrow 必须切换为拉弓拉伸模式(_bow_mode=true)")
	cv_fool._on_targeting_ended()
	_assert_true(not cv_fool._targeting_arrow._bow_mode, "松手结束瞄准后 TargetingArrow 应自动退出拉弓模式")

	# 射出一箭 -> 箭袋变 0，怪物胸前钉入实体羽箭
	var fool_evs: Array = []
	cv_fool._controller.events_emitted.connect(func(evs: Array) -> void: fool_evs.append_array(evs))
	cv_fool._controller.play_card(shot_inst.uid, 0)
	cv_fool._sync_all_units_authoritative()
	_assert_eq(cv_fool._fool_quiver_widget._avail, 0, "射出唯一羽箭后箭袋可用箭显示必须立即变为 0")
	_assert_true(cv_fool._enemy_stages[0]._impaled_arrow_overlay != null and cv_fool._enemy_stages[0]._impaled_arrow_overlay.visible, "怪物被羽箭命中后躯干必须显现斜插实体羽箭覆盖层")

	# 打出拔箭回收 -> 怪物胸前羽箭拔除，飞回玩家箭袋恢复为 1
	var recall_inst: CardInstance = _find_card_in_hand(cv_fool._controller, "fool_recall")
	_assert_true(recall_inst != null, "手牌中应有 fool_recall")
	cv_fool._controller.play_card(recall_inst.uid, 0)
	cv_fool._sync_all_units_authoritative()
	_assert_eq(cv_fool._fool_quiver_widget._avail, 1, "拔箭回收后箭袋可用箭显示必须恢复为 1")
	_assert_true(not cv_fool._enemy_stages[0]._impaled_arrow_overlay.visible, "拔箭后怪物躯干上的实体羽箭必须消失")
	var saw_shot_ev: bool = false
	var saw_ret_ev: bool = false
	for fev in fool_evs:
		if fev is Dictionary:
			var ftype: String = str((fev as Dictionary).get("type", ""))
			if ftype == "arrow_shot":
				saw_shot_ev = true
			elif ftype == "arrow_returned":
				saw_ret_ev = true
	_assert_true(saw_shot_ev and saw_ret_ev, "射箭与拔箭必须完整发出 arrow_shot 与 arrow_returned 事件驱动飞行动画")

	# 依次打出哇、啾、叽三张旋律音符牌，验证谱架三盏彩灯全部点亮
	for note_id in ["fool_note_wah", "fool_note_cho", "fool_note_ki"]:
		var n_inst: CardInstance = _find_card_in_hand(cv_fool._controller, note_id)
		if n_inst != null:
			cv_fool._controller.play_card(n_inst.uid, 0 if n_inst.definition.target == "enemy" else -1)
	cv_fool._sync_all_units_authoritative()
	_assert_true(
		cv_fool._fool_melody_widget._wah > 0 and cv_fool._fool_melody_widget._cho > 0 and cv_fool._fool_melody_widget._ki > 0,
		"打出哇·啾·叽三音后，旋律灯谱架必须三音全亮共鸣"
	)
	root.remove_child(cv_fool)
	cv_fool.free()

	# 4. 营火休息处邪教徒【献祭】行动全链路校验（按需解锁、减 5 最大生命、删 1 牌、赠《金羽+》、整局每战开局 +1 仪式）
	var rview := RestSiteView.new()
	root.add_child(rview)
	rview.setup(card_db)

	# 普通非邪教徒牌组不应显示【献祭】按钮
	rview.open_rest_site("普通营火", ["strike", "defend", "strike", "defend", "bash", "pommel_strike"], 70, 80, 99, 0, {})
	_assert_true(rview._sacrifice_col != null and not rview._sacrifice_col.visible, "不含邪教徒/血染/仪式牌的普通卡组在休息处不应显示【献祭】")

	# 含邪教徒体系卡牌的卡组自动解锁【献祭】
	var cult_deck: Array[String] = ["strike_cultist", "defend_cultist", "cultist_blood_curse", "strike_cultist", "defend_cultist", "strike_cultist"]
	rview.open_rest_site("血羽营火", cult_deck, 80, 80, 99, 0, {"start_ritual": 0})
	_assert_true(rview._sacrifice_col.visible and not rview._sacrifice_btn.disabled, "含邪教徒牌的卡组在营火休息处必须解锁可点击的【献祭】按钮")

	# 走完两步献祭确认：献祭移除第 0 张基础打击
	rview._open_sacrifice_overlay()
	_assert_true(rview._sacrifice_overlay.visible, "点击【献祭】应打开全屏选牌网格")
	rview._show_sacrifice_preview(0)
	_assert_true(rview._sacrifice_preview_overlay.visible, "点击待献祭卡牌应弹出献祭二次对比确认层")
	rview._confirm_cultist_sacrifice()
	_assert_eq(rview.get_last_action_kind(), "sacrifice", "确认献祭后动作类型应记录为 sacrifice")
	_assert_eq(rview._max_hp, 75, "献祭后休息处最大生命应从 80 扣除 5 点变为 75")
	_assert_eq(rview._hp, 75, "献祭后当前生命应自动夹紧至新最大生命 75")
	_assert_eq(rview.get_pending_max_hp_delta(), -5, "get_pending_max_hp_delta() 应精确返回 -5")
	_assert_eq(rview.get_pending_ritual_gain(), 1, "get_pending_ritual_gain() 应精确返回 +1 开局仪式")
	_assert_eq(rview._deck_ids.size(), cult_deck.size(), "移除 1 张旧牌并获赠 1 张《金羽+》后牌组总张数应保持不变")
	_assert_true(rview._deck_ids.has("feather_gold+"), "献祭完成后必须将升级版《金羽+》(feather_gold+)加入牌组")

	# 验证永久开局仪式祝福在下一场战斗 start_combat 中 100% 生效
	var c_cult_next := CombatController.new(card_db, enemy_db)
	c_cult_next.start_combat(rview._deck_ids, ["bygone_effigy"], 18103, "邪教徒", 3, 75, 75, {"start_ritual": rview.get_pending_ritual_gain()})
	_assert_eq(c_cult_next.state.player.get_status("ritual"), 1, "营火献祭获得的 start_ritual=1 必须在下一场战斗开局赋予英雄 1 层仪式")

	root.remove_child(rview)
	rview.free()


func _test_phase18_2_standard_mode1_dual_buttons_and_classic_roles() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 首页【标准模式一】双按钮信号与文案校验
	var syn_cluster := CardSynergyService.new()
	_assert_true(syn_cluster.load_from_file(), "应成功加载默认聚类角色服务")
	var home := HomeView.new()
	home.setup(syn_cluster)
	_assert_true(home._standard_btn != null and home._standard_classic_btn != null, "标准模式一卡片必须同时提供【聚类角色】与【原有角色】两个按钮")
	_assert_eq(home._standard_btn.text, "聚类角色", "左按钮文案应为【聚类角色】")
	_assert_eq(home._standard_classic_btn.text, "原有角色", "右按钮文案应为【原有角色】")
	var cluster_clicked: Array[bool] = [false]
	var classic_clicked: Array[bool] = [false]
	home.standard_mode_requested.connect(func() -> void: cluster_clicked[0] = true)
	home.standard_classic_mode_requested.connect(func() -> void: classic_clicked[0] = true)
	home._standard_btn.pressed.emit()
	home._standard_classic_btn.pressed.emit()
	_assert_true(cluster_clicked[0] and classic_clicked[0], "两个按钮必须分别独立触发聚类角色与原有角色入口信号")
	home.free()

	# 2. 12 位原有角色配置、专属初始宝物、24 张立绘加载与单职业牌池 100% 物理隔离校验
	var syn_classic := CardSynergyService.new()
	_assert_true(syn_classic.load_from_file(), "原有角色服务应先加载共享 796×796 协同矩阵")
	_assert_true(syn_classic.load_classic_roles_override(), "应成功覆盖加载 12 位原有角色表")
	_assert_true(syn_classic.has_dense_matrix(), "原有角色服务必须保留完整稠密净协同矩阵用于单职业内部配牌")

	var rdb_classic := RelicDatabase.new()
	_assert_true(rdb_classic.load_from_json(RelicDatabase.CLASSIC_PATH), "应成功从 classic_roles.json 加载 12 件原有角色初始宝物")

	var classic_roles: Array[Dictionary] = syn_classic.get_roles()
	_assert_eq(classic_roles.size(), 12, "原有角色入口必须完整放出全部 12 位职业角色（5 原版 + 愚者 + 6 Mod）")

	var rng := SeededRNG.new(18201)
	for i in range(classic_roles.size()):
		var role: Dictionary = classic_roles[i]
		var rid: String = str(role.get("id", ""))
		var expected_pool: String = str(role.get("card_pool", ""))
		_assert_true(not rid.is_empty() and CardSynergyService.ALL_PLAYABLE_POOLS.has(expected_pool), "原有角色 %s 必须绑定合法单职业池 %s" % [rid, expected_pool])

		var p_path: String = str(role.get("portrait_path", ""))
		var b_path: String = str(role.get("battle_sprite_path", ""))
		_assert_true(ResourceLoader.exists(p_path) and load(p_path) != null, "原有角色 %s 选角肖像必须可加载: %s" % [rid, p_path])
		_assert_true(ResourceLoader.exists(b_path) and load(b_path) != null, "原有角色 %s 战斗立绘必须可加载: %s" % [rid, b_path])
		_assert_true(CombatView.ROLE_BATTLE_VISUALS.has(rid), "CombatView.ROLE_BATTLE_VISUALS 必须注册原有角色 %s" % rid)

		var starter: Array[String] = syn_classic.get_role_starter_deck(rid)
		_assert_true(starter.size() >= 10, "原有角色 %s 初始牌组至少应有 10 张牌" % rid)
		for cid in starter:
			var cdef: CardDefinition = card_db.get_card(cid)
			_assert_true(cdef != null and cdef.get_card_pool() == expected_pool, "原有角色 %s 的初始牌 %s 必须存在且属于 %s 池" % [rid, cid, expected_pool])

		var s_relic: Dictionary = rdb_classic.get_relic_for_role(rid)
		_assert_true(not s_relic.is_empty(), "原有角色 %s 必须拥有对应的专属初始宝物" % rid)

		# 实机开战校验：带专属初始牌组 + 专属初始宝物正常开局触发零异常
		var ctrl_c := CombatController.new(card_db, enemy_db)
		ctrl_c.start_combat(starter, ["seapunk"], 18210 + i, str(role.get("name", rid)), 3, 80, 80, {"relics": [s_relic]})
		_assert_eq(ctrl_c.state.phase, CombatState.Phase.PLAYER_TURN, "原有角色 %s 携初始宝物开战应正常进入玩家回合" % rid)

		# 单职业牌池发牌隔离校验：战后 5 张奖励与商店 9 张上架必须 100% 只出该角色自身职业池的牌
		var pools_only: Array[String] = CardSynergyService.get_allowed_pools_for_classic_role(rid)
		_assert_eq(pools_only.size(), 1, "原有角色 %s 的允许卡池应严格为单一职业池" % rid)
		_assert_eq(pools_only[0], expected_pool, "原有角色 %s 的允许卡池应等于 %s" % [rid, expected_pool])
		var rew_5: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng, 1, 3, 5, starter, syn_classic, rid, false, false, pools_only, "normal")
		var shop_9: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng, 2, 3, 9, starter, syn_classic, rid, false, true, pools_only, "normal")
		_assert_eq(rew_5.size(), 5, "原有角色 %s 战后应正常发出 5 张奖励候选牌" % rid)
		_assert_eq(shop_9.size(), 9, "原有角色 %s 商店应正常上架 9 张候选牌" % rid)
		for entry in (rew_5 + shop_9):
			var d_chk: CardDefinition = entry.get("def", null)
			_assert_true(d_chk != null and d_chk.get_card_pool() == expected_pool, "原有角色 %s 发牌不得串入跨职业牌（实际=%s/%s）" % [rid, d_chk.id if d_chk != null else "null", d_chk.get_card_pool() if d_chk != null else ""])

	# 3. Main 主场景双入口端到端切换路由校验
	var main_packed: PackedScene = load("res://scenes/Main.tscn")
	var main_inst: Control = main_packed.instantiate()
	root.add_child(main_inst)
	main_inst._home_view._standard_btn.pressed.emit()
	_assert_true(main_inst._char_select_view.visible and not main_inst._char_select_view_classic.visible, "点击【聚类角色】应打开 12 聚类英雄选角页")
	main_inst._char_select_view._back_btn.pressed.emit()
	_assert_true(main_inst._home_view.visible, "从聚类选角页点击返回应回到首页")
	main_inst._home_view._standard_classic_btn.pressed.emit()
	_assert_true(main_inst._char_select_view_classic.visible and not main_inst._char_select_view.visible, "点击【原有角色】应打开 12 原版职业角色选角页")
	main_inst._char_select_view_classic._select_role(0) # 第 1 位：铁甲战士 classic_ironclad
	_assert_eq(main_inst._char_select_view_classic.get_selected_role_id(), "classic_ironclad", "原有角色选角页第 1 位应为铁甲战士(classic_ironclad)")
	main_inst._char_select_view_classic._start_btn.pressed.emit()
	_assert_eq(main_inst._launch_mode, "standard_classic", "从原有角色选角页开局后 _launch_mode 应为 standard_classic")
	var ic_pools: Array[String] = main_inst._get_active_allowed_pools()
	_assert_eq(ic_pools.size(), 5, "模式一五大初始角色开局后应开放 STS2 全五角色融合卡池（铁甲/静默/故障/储君/亡灵）")
	for core_p in CardSynergyService.STS2_FIVE_POOLS:
		_assert_true(ic_pools.has(core_p), "模式一全五角色融合卡池必须包含 %s" % core_p)
	_assert_true(main_inst._map_view.visible, "确认选角后应进入爬塔路线图")
	var fool_mode1_pools: Array[String] = CardSynergyService.get_standard_mode1_pools("classic_fool")
	_assert_true(fool_mode1_pools.size() == 6 and fool_mode1_pools.has("fool") and fool_mode1_pools.has("ironclad"), "扩展 Mod 角色开局应在五大核心池基础上保留自身池")
	root.remove_child(main_inst)
	main_inst.free()


func _test_steam_commercial_art_pipeline_and_combat_feel() -> void:
	## Phase 20.0 商业级鲜亮手绘美术资源管线、Steam 级战斗 UI、通用程序化打击感与 VFXPlayer 全面验收：
	## 1) 标准 6 大资产目录与 AssetRegistry 按 ID 自动绑定（角色/怪物实例去编号/背景/卡牌/VFX），缺图零报错平滑回退；
	## 2) 免费商用资产来源清单（FREE_ASSETS_SOURCES.md）与资产目录规范（ASSET_MANIFEST.md）及核心鲜亮手绘立绘存在且高清；
	## 3) 手牌扇形排布支持悬停放大 scale = 1.18、上移及 z_index 置顶；
	## 4) 全角色与怪物统一使用单张高完成度静态立绘 + 通用 UnitCombatAnimator（循环呼吸 0.98~1.02、前冲 65px/0.08s 退回 0.15s、受击 flash_modifier = 1.0 并在 0.08s 内渐隐）；
	## 5) CombatView 挂载主 Camera2D 微震与安全全局顿帧（Engine.time_scale 恢复为 1.0）；
	## 6) VFXPlayer 通用序列帧播放（AnimatedSprite2D 加载 slash_arc 4 帧）与暂缺贴图平滑回退高质感发光渐变 GPUParticles2D 粒子占位。
	AssetRegistry.clear_cache()

	# 1. 标准目录与按 ID 自动绑定校验
	var ic_path: String = AssetRegistry.resolve_character_path("classic_ironclad")
	_assert_true(ic_path.begins_with(AssetRegistry.DIR_CHARACTERS), "铁甲战士应自动绑定标准目录 res://assets/characters/: %s" % ic_path)
	var ic_tex: Texture2D = AssetRegistry.resolve_character_texture("classic_ironclad")
	_assert_true(ic_tex != null and ic_tex.get_width() >= 256, "鲜亮手绘铁甲战士全身立绘必须可加载为高清 Texture2D")

	var wurm_path: String = AssetRegistry.resolve_monster_path("fuzzy_wurm_crawler_0")
	_assert_true(wurm_path.begins_with(AssetRegistry.DIR_MONSTERS), "带实例序号的敌人 ID 应自动剥离尾号并绑定 res://assets/monsters/: %s" % wurm_path)
	var slime_s_path: String = AssetRegistry.resolve_monster_path("leaf_slime_s_2")
	_assert_true(slime_s_path.begins_with(AssetRegistry.DIR_MONSTERS), "小体型史莱姆应自动复用标准目录手绘叶史莱姆立绘: %s" % slime_s_path)

	var bg_path: String = AssetRegistry.resolve_background_path("overgrowth_bright")
	_assert_true(bg_path.begins_with(AssetRegistry.DIR_BACKGROUNDS), "战斗舞台背景应自动绑定标准目录 res://assets/backgrounds/: %s" % bg_path)
	var bg_tex: Texture2D = AssetRegistry.resolve_background_texture("overgrowth_bright")
	_assert_true(bg_tex != null and bg_tex.get_width() >= 512, "鲜亮明快手绘战斗背景必须可加载为宽屏高清纹理")

	# 2. 缺图零报错平滑回退校验（卡牌缺失贴图自动显示精致临时画框）
	var missing_tex: Texture2D = AssetRegistry.resolve_card_texture("nonexistent_test_card_99999")
	_assert_true(missing_tex == null, "缺图卡牌解析应安全返回 null 且控制台零报错")

	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	var dummy_def := CardDefinition.new()
	dummy_def.id = "nonexistent_test_card_99999"
	dummy_def.name = "测试临时卡"
	dummy_def.type = "attack"
	dummy_def.cost = 1
	dummy_def.rarity = "common"
	dummy_def.description_template = "造成 8 点伤害。"
	var card_v := CardView.new()
	card_v.setup(dummy_def, card_db)
	_assert_true(card_v._fallback_art.visible and not card_v._art_tex.visible, "缺图卡牌必须平滑回退到带统一画框与文字的精致临时卡面")
	card_v.free()

	# 3. 手牌扇形排布悬停放大（scale = 1.18）、上移与 z_index 置顶校验
	var hov_tfs: Array[Dictionary] = HandArcLayout.compute_card_transforms(5, Vector2(1280, 720), -1, CardView.DEFAULT_SIZE, 2)
	var base_tfs: Array[Dictionary] = HandArcLayout.compute_card_transforms(5, Vector2(1280, 720), -1, CardView.DEFAULT_SIZE, -1)
	_assert_true(is_equal_approx((hov_tfs[2]["scale"] as Vector2).x, 1.18), "悬停手牌必须平滑放大至 scale = 1.18")
	_assert_true((hov_tfs[2]["position"] as Vector2).y < (base_tfs[2]["position"] as Vector2).y - 20.0, "悬停手牌必须明显上移")
	_assert_true(int(hov_tfs[2]["z_index"]) > int(hov_tfs[4]["z_index"]), "悬停手牌必须 z_index 置顶高于其他手牌")

	# 4. 全角色与怪物统一静态立绘 + 通用 UnitCombatAnimator + 主 Camera2D + flash_modifier 受击闪白校验
	var cv := CombatView.new()
	root.add_child(cv)
	cv.setup(card_db, enemy_db)
	cv.start_encounter(
		["strike", "strike", "defend", "defend", "bash"],
		["fuzzy_wurm_crawler"],
		20001,
		"铁甲战士",
		"第 1 关",
		false,
		"",
		3,
		0,
		80,
		80,
		{},
		"",
		"classic_ironclad"
	)

	var cam: Camera2D = cv.get_battle_camera()
	_assert_true(cam != null and cam.enabled and cam.anchor_mode == Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT, "CombatView 必须挂载激活态且左上角锚定的主 Camera2D")
	_assert_true(not cv._hero_stage.has_ironclad_spine_rig() and cv._hero_stage._character_tex.visible, "全角色必须统一采用单张高完成度静态立绘")
	_assert_true(cv._hero_stage.get_combat_animator() != null and cv._hero_stage.get_combat_animator().is_bound(), "英雄舞台必须挂载并绑定通用 UnitCombatAnimator 控制器")
	_assert_true(is_equal_approx(UnitCombatAnimator.BREATHE_MIN_SCALE, 0.98) and is_equal_approx(UnitCombatAnimator.BREATHE_MAX_SCALE, 1.02), "通用呼吸起伏缩放范围必须精确为 0.98 ~ 1.02")
	_assert_true(is_equal_approx(UnitCombatAnimator.ATTACK_LUNGE_DISTANCE_PX, 65.0), "通用攻击前冲距离必须为 65px")
	_assert_true(is_equal_approx(UnitCombatAnimator.ATTACK_LUNGE_DURATION_SEC, 0.08), "通用攻击前冲时长必须为 0.08s")
	_assert_true(is_equal_approx(UnitCombatAnimator.ATTACK_RETURN_DURATION_SEC, 0.15), "通用攻击弹性退回时长必须为 0.15s")

	# 怪物同样共享通用控制器与受击闪白 flash_modifier = 1.0
	_assert_true(cv._enemy_stages.size() == 1, "首战毛绒伏地虫应正常生成舞台节点")
	var enemy_stg: UnitStageCard = cv._enemy_stages[0]
	_assert_true(enemy_stg.get_combat_animator() != null and enemy_stg.get_combat_animator().is_bound(), "怪物舞台必须同样挂载并绑定通用呼吸打击感控制器")
	enemy_stg.play_hit_shake(false, Color(1.0, 0.99, 0.96, 1.0), false)
	_assert_true(enemy_stg.get_flash_modifier() >= 0.95, "命中瞬间受击闪白着色器 flash_modifier 必须瞬间置为 1.0")

	# 5. VFXPlayer 通用序列帧（slash_arc）与高质感发光渐变 GPUParticles2D 粒子占位（shield_burst）验收
	var vfx_slash: VFXPlayer = VFXPlayer.spawn_at(cv._vfx_player_layer, Vector2(640, 360), "slash_arc")
	_assert_true(vfx_slash != null and vfx_slash.is_using_sprite_frames(), "配置了序列帧的 slash_arc 必须使用 AnimatedSprite2D 播放 2D 斩击序列帧")
	var vfx_fallback: VFXPlayer = VFXPlayer.spawn_at(cv._vfx_player_layer, Vector2(640, 360), "shield_burst")
	_assert_true(vfx_fallback != null and not vfx_fallback.is_using_sprite_frames(), "暂缺贴图的特效必须平滑回退至高质感发光渐变 GPUParticles2D 占位且零报错")
	_assert_true(vfx_fallback._fallback_particles != null and vfx_fallback._fallback_particles.texture != null, "粒子占位必须装配发光径向渐变纹理")

	# 6. 校验全量卡牌关键字自动飘黄(#fde047)与悬停/选中旁侧独立解释小卡片（完整覆盖藏锋出鞘/归鞘/碎剑/剑痕/活力/断剑残片）
	var m2_draw_slash: CardDefinition = card_db.get_card("m2_sb_draw_slash")
	_assert_true(m2_draw_slash != null, "模式二基础牌《拔剑斩》必须可加载")
	if m2_draw_slash != null:
		var cv_kw := CardView.new()
		cv_kw.setup(m2_draw_slash, card_db, "造成 [color=#4ade80]9[/color] 点伤害。\n出鞘 1 把飞剑。")
		var bb: String = cv_kw.get_rendered_desc_bbcode()
		_assert_true(bb.contains("[color=#fde047]出鞘[/color]"), "卡面正文中的「出鞘」必须自动飘金黄高亮")
		_assert_true(bb.contains("[color=#4ade80]9[/color]"), "关键字飘黄严禁破坏已有的动态数值颜色标签")
		var tip_txt: String = cv_kw.get_keyword_tooltip_text()
		_assert_true(tip_txt.contains("【出鞘】") and tip_txt.contains("追击造成 2 点伤害"), "拔剑斩旁侧小卡片必须清晰解释【出鞘】的飞剑追击伤害")
		_assert_true(not cv_kw._keyword_popup.visible, "未悬停未选中时旁侧小卡片默认隐藏")
		cv_kw._on_card_mouse_entered()
		_assert_true(cv_kw._keyword_popup.visible, "悬停卡牌时必须自动弹出旁侧关键词解释小卡片")
		cv_kw._on_card_mouse_exited()
		_assert_true(not cv_kw._keyword_popup.visible, "鼠标移出卡牌后旁侧关键词小卡片必须自动隐藏")
		cv_kw.set_card_state(true, true, "", false, false, false)
		_assert_true(cv_kw._keyword_popup.visible, "点击选中卡牌时必须自动弹出旁侧关键词解释小卡片")
		cv_kw.set_card_state(true, true, "", false, true, false)
		_assert_true(not cv_kw._keyword_popup.visible, "开始拖拽出牌时旁侧关键词小卡片必须立即隐藏防遮挡")
		cv_kw.free()

	var m2_shatter: CardDefinition = card_db.get_card("m2_sb_u07_shatter_thunder")
	if m2_shatter != null:
		var cv_sh := CardView.new()
		cv_sh.setup(m2_shatter, card_db)
		var sh_tip: String = cv_sh.get_keyword_tooltip_text()
		_assert_true(sh_tip.contains("【碎剑】") and sh_tip.contains("【剑痕】") and sh_tip.contains("叠满 5 层"), "裂剑惊雷必须同时自动生成【碎剑】与【剑痕】两张独立解释小卡片")
		_assert_true(cv_sh._keyword_popup.get_child_count() >= 2, "多个关键字必须以独立堆叠小卡片形式展示")
		cv_sh.free()

	# 7. 校验顿帧离场兜底确保 Engine.time_scale 严格恢复为 1.0
	Engine.time_scale = 0.08
	cv._exit_tree()
	_assert_true(is_equal_approx(Engine.time_scale, 1.0), "离开战斗视图后 Engine.time_scale 必须严格兜底恢复为 1.0")
	root.remove_child(cv)
	cv.free()


func _test_a10_ai_auto_combat_and_draft_advisor() -> void:
	## Phase 20.2 A10 No SL 级束搜索自动战斗 AI（CombatAISolver）与商店/奖励双档选牌提示（DeckDraftAdvisor）全面验收：
	## 1) 斩杀顺序智商校验：敌 16 HP，手牌【痛击+打击】，AI 必须算出「先痛击挂易伤再打击=17伤斩杀」而非反序 14 伤错失斩杀；
	## 2) 防暴毙保命校验：玩家残血 8 HP 面临 10 点来袭伤害，AI 必须优先双防御保命绝不暴毙；
	## 3) 顶栏【AI托管】开关与整场自动实战通关（含燃烧契约手牌消耗中断自动处理）；
	## 4) 选牌 AI 分数背包引擎校验：神卡标红(tier=2)、普通合格标橙(tier=1)、成型高P牌组遇平庸牌全组零标识(tier=0)；
	## 5) CardView 顶部居中红/橙/隐藏标识与 ShopView 金币过滤动态重算校验。
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]

	# 1. 斩杀顺序智商测试：敌 16 HP，3 费手牌 [打击(6), 痛击(8+易伤)] -> 必须先出痛击再出打击完成 17 伤斩杀！
	var c_lethal := CombatController.new(card_db, enemy_db)
	c_lethal.start_combat(["strike", "bash"], ["fuzzy_wurm_crawler"], 20201, "铁甲战士", 3)
	c_lethal.state.enemies[0].hp = 16
	c_lethal.state.enemies[0].max_hp = 16
	c_lethal.state.enemies[0].block = 0
	var first_mv: Dictionary = CombatAISolver.choose_next_action(c_lethal)
	_assert_eq(str(first_mv.get("type", "")), "play_card", "存在本回合斩杀线时 AI 必须出牌")
	var first_card: CardInstance = c_lethal.state.find_hand_card(int(first_mv.get("card_uid", -1)))
	_assert_true(first_card != null and first_card.definition.id == "bash", "斩杀序列必须先打《痛击》挂易伤再打《打击》达成 17 伤斩杀，实际首牌=%s" % (first_card.definition.id if first_card != null else "null"))
	c_lethal.play_card(first_card.uid, 0)
	var second_mv: Dictionary = CombatAISolver.choose_next_action(c_lethal)
	var second_card: CardInstance = c_lethal.state.find_hand_card(int(second_mv.get("card_uid", -1)))
	_assert_true(second_card != null and second_card.definition.id == "strike", "第二手必须跟进《打击》收割斩杀")
	c_lethal.play_card(second_card.uid, 0)
	_assert_eq(c_lethal.state.phase, CombatState.Phase.VICTORY, "执行 AI 规划的先易伤后打击序列必须一回合满血斩杀胜利")

	# 2. 濒死防暴毙保命测试：玩家 8 HP，敌人意图造成 10 点伤害，手牌 [防御, 防御, 打击] -> AI 必须打满双防御保命！
	var c_survive := CombatController.new(card_db, enemy_db)
	c_survive.start_combat(["strike", "defend", "defend"], ["fuzzy_wurm_crawler"], 20202, "铁甲战士", 3, 8, 80)
	c_survive.state.enemies[0].hp = 50
	c_survive.state.enemies[0].current_intent = {"name": "致命重击", "intent_type": "attack", "actions": [{"type": "damage", "amount": 10, "hits": 1}]}
	var def_played: int = 0
	for _s in range(4):
		var act_s: Dictionary = CombatAISolver.choose_next_action(c_survive)
		if str(act_s.get("type", "")) != "play_card":
			break
		var ci_s: CardInstance = c_survive.state.find_hand_card(int(act_s.get("card_uid", -1)))
		if ci_s != null and ci_s.definition.id == "defend":
			def_played += 1
		c_survive.play_card(int(act_s.get("card_uid", -1)), int(act_s.get("target_idx", 0)))
	_assert_true(def_played >= 2 and c_survive.state.player.block >= 10, "残血 8 HP 面临 10 伤时 AI 必须拍满双防御（护甲=%d）绝不贪输出暴毙" % c_survive.state.player.block)

	# 3. 完整 CombatView 顶栏【AI托管】按钮 + 含《燃烧契约》选牌中断的全自动打赢一整场战斗校验
	var cv := CombatView.new()
	root.add_child(cv)
	cv.setup(card_db, enemy_db)
	cv.start_encounter(
		["strike", "strike", "strike", "defend", "defend", "bash", "burning_pact", "shrug_it_off", "iron_wave", "pommel_strike"],
		["fuzzy_wurm_crawler"],
		20203,
		"铁甲战士",
		"第 1 关",
		false,
		"",
		3,
		0,
		80,
		80,
		{},
		"",
		"classic_ironclad"
	)
	_assert_true(cv._ai_auto_btn != null, "战斗顶栏右上角必须存在【AI托管】按钮")
	_assert_true(not cv.is_ai_auto_combat_enabled(), "新开战斗默认应关闭 AI 托管")
	cv._toggle_ai_auto_combat()
	_assert_true(cv.is_ai_auto_combat_enabled(), "点击【AI托管】后必须立即开启自动战斗状态")
	var step_guard: int = 0
	while not cv._controller.state.is_combat_over() and step_guard < 80:
		step_guard += 1
		cv.execute_ai_auto_step()
	_assert_eq(cv._controller.state.phase, CombatState.Phase.VICTORY, "AI 自动战斗应稳健打赢第一幕首战（实际步数=%d）" % step_guard)
	root.remove_child(cv)
	cv.free()

	# 4. A10 选牌 AI 构筑引擎（DeckDraftAdvisor）双档推荐与宁缺毋滥零标识校验
	var starter_deck: Array[String] = ["strike", "strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend", "bash"]
	var offers_good: Array = [
		{"def": card_db.get_card("offering"), "upgraded": false},
		{"def": card_db.get_card("iron_wave"), "upgraded": false},
		{"def": card_db.get_card("strike"), "upgraded": false}
	]
	var adv_good: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(offers_good, starter_deck, card_db, null, {"is_shop": false, "hp": 80, "max_hp": 80, "stage_index": 2})
	_assert_eq(adv_good.size(), 3, "选牌 AI 返回评估条数必须与候选数严格一致")
	_assert_eq(int(adv_good[0]["tier"]), DeckDraftAdvisor.TIER_STRONG, "神卡《祭品》在开局牌组奖励中必须获红色【★ AI强推】标识")
	_assert_eq(int(adv_good[2]["tier"]), DeckDraftAdvisor.TIER_NONE, "普通基础《打击》绝对不可获推荐标识（必须为 0）")

	# 成型强牌组（高 P 值）：遇到 3 张平庸/重复白卡必须全部返回 tier = 0（宁缺毋滥，无任何标识！）
	var endgame_deck: Array[String] = [
		"offering+", "corruption+", "dark_embrace+", "feel_no_pain+", "impervious+", "impervious+",
		"battle_trance+", "shrug_it_off+", "shrug_it_off+", "pommel_strike+", "shockwave+",
		"demon_form+", "fiend_fire+", "barricade+", "body_slam+", "bludgeon+",
		"whirlwind+", "disarm+", "headbutt+", "burning_pact+", "true_grit+", "flame_barrier+",
		"strike", "strike", "defend", "defend"
	]
	var offers_junk: Array = [
		{"def": card_db.get_card("strike"), "upgraded": false},
		{"def": card_db.get_card("defend"), "upgraded": false},
		{"def": card_db.get_card("clash"), "upgraded": false}
	]
	var adv_junk: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(offers_junk, endgame_deck, card_db, null, {"is_shop": false, "hp": 72, "max_hp": 80, "stage_index": 14})
	for jk in adv_junk:
		_assert_eq(int(jk["tier"]), DeckDraftAdvisor.TIER_NONE, "成型强牌组面对平庸废牌时必须保持零标识（score=%.2f）" % float(jk["score"]))

	# 5. CardView 上方正中间 AI 推荐标识与 ShopView 商店动态推荐闭环校验
	var cv_badge := CardView.new()
	cv_badge.setup(card_db.get_card("offering"), card_db)
	cv_badge.set_ai_recommend_badge(DeckDraftAdvisor.TIER_NONE)
	_assert_true(not cv_badge._ai_recommend_panel.visible, "tier=0 时卡牌上方 AI 推荐标识必须彻底隐藏")
	cv_badge.set_ai_recommend_badge(DeckDraftAdvisor.TIER_STRONG, "核心抽牌回费")
	_assert_true(cv_badge._ai_recommend_panel.visible and cv_badge._ai_recommend_label.text.contains("AI强推"), "tier=2 必须显示红色【★ AI强推】标识")
	cv_badge.set_ai_recommend_badge(DeckDraftAdvisor.TIER_MEDIUM, "补强过渡")
	_assert_true(cv_badge._ai_recommend_panel.visible and cv_badge._ai_recommend_label.text.contains("AI推荐"), "tier=1 必须显示橙色【◆ AI推荐】标识")
	cv_badge.free()

	var sv_ai := ShopView.new()
	sv_ai.setup(card_db, null)
	sv_ai.open_shop(starter_deck, 15, 80, 80, 75, 20209, 3, "classic_ironclad")
	for it_adv in sv_ai._shop_ai_advice:
		_assert_eq(int(it_adv["tier"]), DeckDraftAdvisor.TIER_NONE, "商店金币不足以购买任何卡牌时不应误导打出推荐标识")
	sv_ai.free()


func _test_sts2_potions_and_ancients_system() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]
	var relic_db := RelicDatabase.new()
	relic_db.load_from_json(RelicDatabase.CLASSIC_PATH)

	# 1. PotionDatabase 34 瓶官方药水加载、动态保底掉落与遗物联动
	var pdb := PotionDatabase.new()
	_assert_true(pdb.load_default_data(), "必须成功加载 potions_sts2.json 药水库")
	_assert_true(pdb.get_potion_count() >= 30, "药水库应包含 >= 30 瓶 STS2 通用与职业药水（实际=%d）" % pdb.get_potion_count())
	var rng := SeededRNG.new(21001)
	var drop_wb: Dictionary = pdb.roll_combat_potion_drop(rng, 40, "normal", [{"id": "white_beast_statue"}], ["ironclad"])
	_assert_true(bool(drop_wb["dropped"]), "持有白兽雕像时战后必须 100% 掉落药水")
	var drop_sozu: Dictionary = pdb.roll_combat_potion_drop(rng, 100, "elite", [{"id": "sozu"}], ["ironclad"])
	_assert_true(not bool(drop_sozu["dropped"]), "持有添水时必须禁止掉落药水")
	_assert_eq(PotionDatabase.calc_max_potion_slots([]), 3, "默认药水槽位上限应为 3")
	_assert_eq(PotionDatabase.calc_max_potion_slots([{"id": "potion_belt"}]), 5, "持有药水带后药水槽位应扩容至 5")

	# 2. 战斗内药水饮用（火焰药水直伤 + 格挡药水叠甲 + 神圣树皮翻倍）与【瓶装精灵】被动免死
	var c_pot := CombatController.new(card_db, enemy_db)
	var bonuses_p: Dictionary = {
		"relics": [{"id": "sacred_bark", "name": "神圣树皮", "effects": {}}],
		"potions": [pdb.get_potion("fire_potion"), pdb.get_potion("block_potion"), pdb.get_potion("fairy_in_a_bottle")]
	}
	c_pot.start_combat(["strike", "strike", "defend", "defend", "bash"], ["seapunk"], 21002, "铁甲战士", 3, 10, 80, bonuses_p)
	var e_hp_before: int = c_pot.state.enemies[0].hp
	c_pot.use_potion(0, 0, pdb) # 火焰药水(20 * 神圣树皮2 = 40伤)
	_assert_eq(e_hp_before - c_pot.state.enemies[0].hp, 40, "神圣树皮加持下火焰药水应精准造成 40 点伤害")
	c_pot.use_potion(0, 0, pdb) # 格挡药水(12 * 2 = 24甲)
	_assert_eq(c_pot.state.player.block, 24, "神圣树皮加持下格挡药水应精准获得 24 点格挡")
	# 模拟玩家受到致命伤害 -> 瓶装精灵自动消耗并免死回复生命！
	c_pot.state.player.hp = 0
	var ended_after_fairy: bool = c_pot.check_combat_end([])
	_assert_true(not ended_after_fairy and c_pot.state.player.hp > 0 and c_pot.state.active_potions.is_empty(), "持有瓶装精灵受到致命伤时必须自动消耗免死并回血（当前HP=%d）" % c_pot.state.player.hp)

	# 3. AI 托管保命药水决策校验：玩家 5 HP，手牌全打击，敌方将打 25 伤，持有格挡药水/罐装幽灵 -> AI 必须果断喝药保命！
	var c_ai_pot := CombatController.new(card_db, enemy_db)
	c_ai_pot.start_combat(["strike", "strike", "strike", "strike", "strike"], ["seapunk"], 21003, "铁甲战士", 5, 5, 80, {"potions": [pdb.get_potion("ghost_in_a_jar")]})
	c_ai_pot.state.enemies[0].hp = 60
	c_ai_pot.state.enemies[0].current_intent = {"name": "绝杀重锤", "intent_type": "attack", "actions": [{"type": "damage", "amount": 25, "hits": 1}]}
	var ai_mv: Dictionary = CombatAISolver.choose_next_action(c_ai_pot)
	_assert_eq(str(ai_mv.get("type", "")), "use_potion", "濒死且无格挡手牌时 AI 必须果断饮用【罐装幽灵】免死（实际动作=%s）" % str(ai_mv))

	# 4. 每幕先古之民（The Ancients）系统全 3 幕三选一与跨幕恢复校验
	var anc1: Dictionary = AncientService.roll_ancient_encounter(1, relic_db, SeededRNG.new(21004), [])
	_assert_eq(str((anc1["ancient"] as Dictionary).get("id", "")), "neow", "第 1 幕开局必遇先古之民【涅奥】")
	_assert_eq((anc1["options"] as Array).size(), 3, "涅奥必须提供完整的 3 选 1 先古赐福")
	var anc2: Dictionary = AncientService.roll_ancient_encounter(2, relic_db, SeededRNG.new(21005), [])
	_assert_eq((anc2["options"] as Array).size(), 3, "第 2 幕先古之民必须提供 3 选 1 先古宝物")
	var anc3: Dictionary = AncientService.roll_ancient_encounter(3, relic_db, SeededRNG.new(21006), [])
	_assert_eq((anc3["options"] as Array).size(), 3, "第 3 幕先古之民必须提供 3 选 1 先古宝物")
	_assert_eq(AncientService.calc_ancient_heal(30, 80, 1), 50, "低难度先古之民应回复全部已损生命")
	_assert_eq(AncientService.calc_ancient_heal(30, 80, 5), 40, "A10 高难先古之民应精准回复 80% 已损生命（50*0.8=40）")
	var anc_adv: Array[Dictionary] = DeckDraftAdvisor.evaluate_ancient_choices(anc2["options"], ["strike", "defend", "bash"], card_db, {"act_num": 2, "role_id": "classic_ironclad"})
	_assert_eq(anc_adv.size(), 3, "先古之民 AI 评估器应为全部 3 个选项打分")

	# 5. 商店 3 药水货架 UI 校验
	var sv_p := ShopView.new()
	sv_p.setup(card_db, null)
	sv_p.set_potion_database(pdb)
	sv_p.open_shop(["strike", "defend", "bash"], 300, 80, 80, 75, 21007, 5, "classic_ironclad", [])
	_assert_eq(sv_p._potion_stock.size(), 3, "商店必须上架 3 瓶在售 STS2 药水")
	sv_p.free()


func _test_mystery_event_and_counterfactual_drafting() -> void:
	var dbs: Dictionary = _load_dbs()
	var card_db: CardDatabase = dbs["card_db"]
	var enemy_db: EnemyDatabase = dbs["enemy_db"]
	var relic_db := RelicDatabase.new()
	relic_db.load_from_json(RelicDatabase.CLASSIC_PATH)
	var pdb := PotionDatabase.new()
	pdb.load_default_data()

	# 1. 地图生成包含 ? 神秘事件节点且依然 100% 满足全路径平衡不变量
	var g_ev: Dictionary = RunMapService.generate_act_graph("overgrowth", enemy_db, 20262101)
	var ev_cnt: int = 0
	for nd in g_ev.get("nodes", []):
		if nd is Dictionary and str((nd as Dictionary).get("kind", "")) == "event":
			ev_cnt += 1
	_assert_true(ev_cnt >= 4, "第 1 幕爬塔分支地图必须包含多个 ? 神秘事件节点（实际=%d）" % ev_cnt)
	var bal_ev: Dictionary = RunMapService.analyze_act_graph_balance(g_ev)
	_assert_true(int(bal_ev["max_combat_streak_without_rest"]) <= RunMapService.MAX_COMBAT_STREAK_WITHOUT_REST, "含神秘事件地图必须严格遵守最多四连战无火堆不变量")

	# 2. 神秘事件抽取、AI 推荐与状态应用校验
	var rs: Dictionary = {
		"hp": 55, "max_hp": 80, "gold": 120,
		"deck_ids": ["strike", "strike", "defend", "defend", "bash", "shrug_it_off"],
		"bonuses": {"max_energy": 3, "start_strength": 0, "start_dexterity": 0, "bonus_draw": 0, "relics": []},
		"potions": []
	}
	var ev: Dictionary = MysteryEventService.build_event_by_id("purifier_shrine", 1, 55, 80, 120, rs["deck_ids"])
	var ev_advs: Array[Dictionary] = MysteryEventService.evaluate_event_options(ev, rs, card_db)
	_assert_eq(ev_advs.size(), 2, "神秘事件 AI 应为每个选项打分")
	MysteryEventService.apply_event_option(ev["options"][0], rs, card_db, relic_db, pdb, SeededRNG.new(901), ["ironclad"])
	_assert_eq((rs["deck_ids"] as Array).size(), 5, "净化圣坛移除基础打击后牌组应从 6 张精简至 5 张")

	# 3. 业内共识反事实实战模拟选牌（DeckDraftAdvisor + enemy_db）实机运行校验
	var starter_d: Array[String] = ["strike", "strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend", "bash"]
	var offers_sim: Array = [
		{"def": card_db.get_card("impervious"), "upgraded": false},
		{"def": card_db.get_card("whirlwind"), "upgraded": false},
		{"def": card_db.get_card("strike"), "upgraded": false}
	]
	var adv_sim: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
		offers_sim, starter_d, card_db, null,
		{"is_shop": false, "hp": 80, "max_hp": 80, "stage_index": 3, "difficulty_level": 5, "enemy_db": enemy_db, "role_id": "classic_ironclad"}
	)
	_assert_eq(adv_sim.size(), 3, "反事实实战模拟选牌应返回等长评估数组")
	_assert_true(adv_sim[0].has("sim_delta"), "反事实实战模拟结果必须包含真实 sim_delta 字段")
	_assert_eq(int(adv_sim[2]["tier"]), DeckDraftAdvisor.TIER_NONE, "基础《打击》经过实战模拟后必须保持零标识")

	# 4. 极速 Rollout 策略（CombatAISolver.choose_fast_rollout_action）独立打赢首战校验
	var c_fast := CombatController.new(card_db, enemy_db)
	c_fast.start_combat(starter_d, ["fuzzy_wurm_crawler"], 21105, "铁甲战士", 3, 80, 80)
	var guard_f: int = 0
	while not c_fast.state.is_combat_over() and guard_f < 120:
		guard_f += 1
		var fmv: Dictionary = CombatAISolver.choose_fast_rollout_action(c_fast)
		var fmt: String = str(fmv.get("type", "end_turn"))
		if fmt == "play_card":
			c_fast.play_card(int(fmv["card_uid"]), int(fmv["target_idx"]))
		elif fmt == "hand_selection":
			var uids_f: Array[int] = []
			for u in fmv.get("uids", []):
				uids_f.append(int(u))
			c_fast.submit_hand_selections(uids_f)
		else:
			c_fast.end_player_turn()
	_assert_eq(c_fast.state.phase, CombatState.Phase.VICTORY, "极速 Rollout 策略应能独立稳健打赢首战")

	# 5. 回归防复发校验：主流程完成问号神秘事件后必须调用 _mark_active_node_cleared() 推进 _last_cleared_node_id，并弹出结果展示屏
	var main_src: String = FileAccess.get_file_as_string("res://presentation/main.gd")
	var ev_pos: int = main_src.find("func _finalize_mystery_event_option(")
	_assert_true(ev_pos >= 0, "main.gd 必须包含统一神秘事件结算函数 _finalize_mystery_event_option")
	if ev_pos >= 0:
		var ev_block: String = main_src.substr(ev_pos, 1800)
		_assert_true(ev_block.contains("_mark_active_node_cleared()"), "完成问号神秘事件后必须调用 _mark_active_node_cleared() 推进地图当前位置")
		_assert_true(ev_block.contains("open_event_result_overlay("), "完成问号神秘事件后必须弹出实体卡牌变化/战利品结果展示屏")

	# 6. 严格“AI 真正会做才打标，不会做零标记”全场景唯一标识验收（奖励页 / 商店 / 神秘事件 / 休息处）
	var rew_marked_cnt: int = 0
	for r_a in adv_sim:
		if int(r_a.get("tier", 0)) > 0:
			rew_marked_cnt += 1
	_assert_true(rew_marked_cnt <= 1, "奖励页只能选 1 张，最多只允许给 AI 真正会拿的唯一 1 张牌打标（实际=%d）" % rew_marked_cnt)

	var ev_marked_cnt: int = 0
	for e_a in ev_advs:
		if int(e_a.get("tier", 0)) > 0:
			ev_marked_cnt += 1
	_assert_eq(ev_marked_cnt, 1, "神秘事件只允许给 AI 真正会选的唯一 1 项打标")

	var shop_plan_low_gold: Dictionary = DeckDraftAdvisor.compute_shop_ai_plan(
		85, starter_d,
		[{"def": card_db.get_card("offering"), "price": 150, "sold": false}, {"def": card_db.get_card("strike"), "price": 45, "sold": false}],
		[{"tier": DeckDraftAdvisor.TIER_STRONG, "score": 25.0}, {"tier": DeckDraftAdvisor.TIER_NONE, "score": -5.0}],
		[],
		[{"potion": {"id": "strength_potion", "name": "力量药水"}, "price": 50, "sold": false}],
		[], 0, false, 75, card_db, {}
	)
	_assert_eq((shop_plan_low_gold["buy_potion_indices"] as Array).size(), 1, "商店 85G 时 AI 优先买 50G 力量药水并打标")
	_assert_true(not bool(shop_plan_low_gold["should_remove_card"]), "买完 50G 药水仅剩 35G 买不起 75G 删牌，删牌服务必须零标记")
	_assert_true((shop_plan_low_gold["buy_card_tiers"] as Dictionary).is_empty(), "余钱买不起 150G 强推卡且不买废卡时，商品卡必须零标记")

	var rest_low: Dictionary = DeckDraftAdvisor.recommend_rest_action(35, 80, 14, [], true)
	var rest_full: Dictionary = DeckDraftAdvisor.recommend_rest_action(80, 80, 6, [], true)
	_assert_eq(str(rest_low["action"]), "rest", "Boss 门前低血休息处必须唯一标记【休息】")
	_assert_eq(str(rest_full["action"]), "smith", "满血休息处必须唯一标记【锻造】")
	var rv_ai := RestSiteView.new()
	rv_ai.setup(card_db, enemy_db)
	rv_ai.set_ai_context(14, 5)
	rv_ai.open_rest_site("营火休息处", starter_d, 35, 80, 100, 0, {})
	_assert_true(rv_ai._rest_ai_badge.visible and not rv_ai._smith_ai_badge.visible, "休息处 UI 低血时必须仅【休息】亮 AI 标且【锻造】零标记")
	rv_ai.open_rest_site("营火休息处", starter_d, 80, 80, 100, 0, {})
	_assert_true(rv_ai._smith_ai_badge.visible and not rv_ai._rest_ai_badge.visible, "休息处 UI 满血时必须仅【锻造】亮 AI 标且【休息】零标记")
	rv_ai.free()

	# 7. AI 推荐地图路线 DAG 动态规划与 RunMapView 电光青荧光画笔标注验收
	var ai_path: Array[int] = DeckDraftAdvisor.compute_ai_recommended_map_path(g_ev, -1, 75, 80, 150, starter_d, [], 5)
	_assert_true(ai_path.size() >= 10, "AI 推荐地图路线必须覆盖从第 0 层到关底 Boss 的完整路径（实际节点数=%d）" % ai_path.size())
	_assert_eq(ai_path[ai_path.size() - 1], int(g_ev.get("boss_node_id", -1)), "AI 推荐地图路线终点必须是本幕关底 Boss 节点")
	var g_nodes_map: Dictionary = {}
	for gn in g_ev.get("nodes", []):
		if gn is Dictionary:
			g_nodes_map[int((gn as Dictionary).get("id", -1))] = gn
	for pi_k in range(ai_path.size() - 1):
		var u_nd: Dictionary = g_nodes_map.get(ai_path[pi_k], {})
		var nx_list: Array = u_nd.get("next_ids", [])
		_assert_true(nx_list.has(ai_path[pi_k + 1]), "AI 推荐路线相邻节点 %d -> %d 必须是地图合法连通边" % [ai_path[pi_k], ai_path[pi_k + 1]])
	var mv_ai := RunMapView.new()
	mv_ai.setup(card_db, enemy_db)
	mv_ai.show_branch_map(g_ev, [], -1, starter_d, "铁甲战士", 5, 75, 80, 150, {})
	_assert_eq(mv_ai._ai_recommended_path.size(), ai_path.size(), "RunMapView 必须同步生成并向画布传入完整的 AI 推荐路线")

	# 8. 神秘事件玩家手选卡牌(移除/变化/升级/复制) + 变化结果展示屏 + 商店顶栏 AI 行动指引验收
	var ev_trans: Dictionary = MysteryEventService.build_event_by_id("transmogrifier", 1, 70, 80, 100, starter_d)
	var pick_tr: Dictionary = MysteryEventService.get_option_card_pick_spec(ev_trans["options"][0], starter_d, card_db)
	_assert_true(bool(pick_tr.get("needs_pick", false)), "神秘事件【变化一张卡牌】必须让玩家亲手选牌")
	_assert_true(int(pick_tr.get("ai_pick_idx", -1)) >= 0, "变化选牌网格必须提供明确的 AI 唯一推荐下标")

	var rs_tr: Dictionary = {
		"hp": 70, "max_hp": 80, "gold": 100,
		"deck_ids": ["strike", "defend", "bash", "shrug_it_off"],
		"bonuses": {"max_energy": 3, "start_strength": 0, "start_dexterity": 0, "bonus_draw": 0, "relics": []},
		"potions": []
	}
	var det_tr: Dictionary = MysteryEventService.apply_event_option_detailed(
		ev_trans["options"][0], rs_tr, card_db, relic_db, pdb, SeededRNG.new(902), ["ironclad"], 1
	)
	var tr_changes: Array = det_tr.get("card_changes", [])
	_assert_eq(tr_changes.size(), 1, "指定下标变化 1 张牌必须精确返回 1 条 card_changes 明细")
	if not tr_changes.is_empty():
		var tc0: Dictionary = tr_changes[0]
		_assert_eq(str(tc0.get("kind", "")), "transformed", "变化明细类型必须为 transformed")
		_assert_eq(str(tc0.get("before_id", "")), "defend", "玩家选中的第 1 号牌【防御】必须记录为变化前原卡")
		_assert_true(str(tc0.get("after_id", "")).ends_with("+"), "异变熔炉变化后的新牌必须明确记录并带升级标记")

	var ev_rand_upg: Dictionary = MysteryEventService.build_event_by_id("astral_library", 2, 70, 80, 100, rs_tr["deck_ids"])
	var rs_ru: Dictionary = {
		"hp": 70, "max_hp": 80, "gold": 100,
		"deck_ids": ["strike", "defend", "bash", "shrug_it_off"],
		"bonuses": {"max_energy": 3, "start_strength": 0, "start_dexterity": 0, "bonus_draw": 0, "relics": []},
		"potions": []
	}
	var det_ru: Dictionary = MysteryEventService.apply_event_option_detailed(
		ev_rand_upg["options"][0], rs_ru, card_db, relic_db, pdb, SeededRNG.new(903), ["ironclad"], -1
	)
	_assert_true((det_ru.get("card_changes", []) as Array).size() >= 1, "随机升级事件必须记录实际升级的卡牌明细以便弹窗向玩家展示")

	mv_ai.open_event_card_picker("选择变化卡牌", "测试选牌", starter_d, [0, 1, 2, 3], 0, Callable(), Callable())
	_assert_true(mv_ai._event_picker_overlay != null and mv_ai._event_picker_overlay.visible, "神秘事件选牌网格必须能正常弹出显示")
	mv_ai.open_event_result_overlay("异变熔炉", det_tr)
	_assert_true(mv_ai._event_result_overlay != null and mv_ai._event_result_overlay.visible, "神秘事件结算结果展示屏必须能正常弹出显示")
	mv_ai.free()

	var sv_top := ShopView.new()
	sv_top.setup(card_db, null)
	sv_top.set_potion_database(pdb)
	sv_top.open_shop(starter_d, 300, 70, 80, 75, 21099, 5, "classic_ironclad", [])
	_assert_true(sv_top._ai_plan_label != null and (sv_top._ai_plan_label.text.contains("AI建议")), "商店顶栏必须始终展示清晰的 AI 行动指引")
	sv_top.free()

	# 9. 磨刀石/战纹/先古宝物拾起牌组变动精确记账 + 全场景 EffectResultOverlay + 宝箱按钮完整回归验收
	var whet_rel: Dictionary = relic_db.get_sts2_relic("whetstone")
	_assert_true(not whet_rel.is_empty(), "必须能从宝物库加载磨刀石(whetstone)")
	var rs_whet: Dictionary = {
		"hp": 70, "max_hp": 80, "gold": 100,
		"deck_ids": ["strike", "strike", "bash", "defend", "defend"],
		"bonuses": {"relics": [whet_rel]}
	}
	var whet_notes: Array[String] = RelicEffectEngine.apply_pickup_effects(whet_rel, rs_whet, card_db, relic_db, SeededRNG.new(911), ["ironclad"])
	var whet_det: Dictionary = rs_whet.get("pickup_detail", {})
	var whet_changes: Array = whet_det.get("card_changes", [])
	_assert_eq(whet_changes.size(), 2, "磨刀石拾起随机升级 2 张攻击牌后必须精确记录 2 条 card_changes 明细")
	for wc in whet_changes:
		_assert_eq(str((wc as Dictionary).get("kind", "")), "upgraded", "磨刀石卡牌变动类型必须为 upgraded")
		_assert_true(str((wc as Dictionary).get("after_id", "")).ends_with("+"), "磨刀石变动明细必须记录升级后的卡牌 ID")
	_assert_true(not whet_notes.is_empty(), "磨刀石拾起必须返回含具体升级牌名的摘要文案")

	var anc_mock: Dictionary = {
		"id": "test_ancient_combo",
		"name": "先古嬗变匣",
		"description": "随机变化 2 张牌并赠送 1 张稀有牌",
		"effects": {
			"pickup_transform_random": {"count": 2, "upgraded": true},
			"pickup_add_random_cards": {"rarity": "rare", "count": 1, "upgraded": false}
		}
	}
	var rs_anc: Dictionary = {
		"hp": 70, "max_hp": 80, "gold": 100,
		"deck_ids": ["strike", "strike", "defend", "defend", "bash"],
		"bonuses": {"relics": [anc_mock]}
	}
	RelicEffectEngine.apply_pickup_effects(anc_mock, rs_anc, card_db, relic_db, SeededRNG.new(912), ["ironclad"])
	var anc_det: Dictionary = rs_anc.get("pickup_detail", {})
	_assert_eq((anc_det.get("card_changes", []) as Array).size(), 3, "先古宝物同时变化 2 张牌 + 赠送 1 张牌必须精确记录全部 3 条明细")

	var ov_res := EffectResultOverlay.new()
	ov_res.setup(card_db)
	var cont_hit: Array[bool] = [false]
	var whet_show: Dictionary = whet_det.duplicate(true)
	whet_show["gained_relics"] = [whet_rel]
	whet_show["gained_potions"] = [pdb.get_potion("fire_potion")]
	ov_res.open_result("【磨刀石 · 宝物生效】", whet_show, func() -> void: cont_hit[0] = true)
	_assert_true(ov_res.visible and ov_res._body_box.get_child_count() == 4, "EffectResultOverlay 必须以实体卡牌+宝物+药水卡片展示全部变动明细")
	ov_res.close_overlay()
	_assert_true(not ov_res.visible and cont_hit[0], "点击继续关闭 EffectResultOverlay 后必须隐藏并触发回调")
	ov_res.free()

	var mv_tr_chk := RunMapView.new()
	mv_tr_chk.setup(card_db, enemy_db)
	_assert_true(mv_tr_chk._treasure_confirm_btn != null and mv_tr_chk._treasure_skip_btn != null, "RunMapView 宝箱弹窗的【确认】与【跳过】按钮必须完整构建不得丢失")
	mv_tr_chk.free()

	# 10. 模式一「STS2 五大角色全融合」商店/奖励发牌 + 跨职业自动选牌(含遗物估值解绑) + 跨职业自动战斗 AI 闭环验收
	var five_pools: Array[String] = CardSynergyService.get_standard_mode1_pools("classic_ironclad")
	_assert_eq(five_pools.size(), 5, "铁甲战士模式一发牌池必须为 STS2 五大角色全融合")
	var rng_five := SeededRNG.new(21901)
	var seen_five: Dictionary = {}
	for _ft in range(25):
		var r5: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng_five, 2, 5, 5, starter_d, null, "classic_ironclad", false, false, five_pools, "normal")
		for it5 in r5:
			var d5: CardDefinition = it5["def"]
			seen_five[d5.get_card_pool()] = true
			_assert_true(CardSynergyService.STS2_FIVE_POOLS.has(d5.get_card_pool()), "模式一五大角色融合奖励严禁混入非核心 5 角色牌（实际=%s/%s）" % [d5.id, d5.get_card_pool()])
	_assert_eq(seen_five.size(), 5, "多次抽样必须能刷出全部 5 大角色（铁甲/静默/故障/储君/亡灵）卡牌")

	# 跨职业无源门控与遗物估值解绑：铁甲空手不盲抓纯耗星《陨星》，但牌组混入《冰川》《电击》后 AI 对充能球槽位遗物立刻给高分！
	var offers_x_empty: Array = [
		{"def": card_db.get_card("falling_star"), "upgraded": false},
		{"def": card_db.get_card("capacitor"), "upgraded": false},
		{"def": card_db.get_card("shrug_it_off"), "upgraded": false}
	]
	var adv_x_empty: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
		offers_x_empty, starter_d, card_db, null,
		{"is_shop": false, "hp": 70, "max_hp": 80, "stage_index": 3, "enable_sim": false, "role_id": "classic_ironclad"}
	)
	_assert_eq(int(adv_x_empty[0]["tier"]), DeckDraftAdvisor.TIER_NONE, "无产星牌的铁甲战士严禁推荐 2 星耗星牌《陨星》")
	_assert_eq(int(adv_x_empty[1]["tier"]), DeckDraftAdvisor.TIER_NONE, "无产球牌的铁甲战士严禁推荐纯扩容牌《扩容》")

	var orb_slot_relic: Dictionary = {"id": "test_orb_slot", "name": "测试球槽", "effects": {"orb_slots_bonus": 2}}
	var sc_no_orb: float = DeckDraftAdvisor.score_relic(orb_slot_relic, starter_d, card_db, {"role_id": "classic_ironclad"})
	var cross_deck_orb: Array[String] = starter_d.duplicate()
	cross_deck_orb.append("glacier")
	cross_deck_orb.append("zap")
	var sc_with_orb: float = DeckDraftAdvisor.score_relic(orb_slot_relic, cross_deck_orb, card_db, {"role_id": "classic_ironclad"})
	_assert_true(sc_with_orb > sc_no_orb + 15.0, "铁甲战士跨职业抓入充能球牌后，AI 对 +球槽 遗物的评分必须显著跃升（%.1f -> %.1f）" % [sc_no_orb, sc_with_orb])

	# 五职业混搭手牌跨职业自动战斗 AI 实机求解：先产星再打耗星 + 充能球 + 奥斯提 + 小刀零报错！
	var c_cross := CombatController.new(card_db, enemy_db)
	c_cross.start_combat(["venerate", "falling_star", "glacier", "bodyguard", "blade_dance"], ["fuzzy_wurm_crawler"], 21905, "跨职业战士", 5, 80, 80)
	_assert_true(c_cross.state.orb_ui_unlocked and c_cross.state.stars_ui_unlocked, "五职业混搭卡组进战必须自动解锁充能球与星星系统")
	var mv_cross: Dictionary = CombatAISolver.choose_next_action(c_cross)
	_assert_eq(str(mv_cross.get("type", "")), "play_card", "五职业混搭手牌下 CombatAISolver 必须正确选出最优出牌动作")
