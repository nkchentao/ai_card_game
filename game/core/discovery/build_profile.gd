class_name BuildProfile
extends RefCounted

## 构筑画像分析器：基于玩家所选卡牌的机制标签动态评估成长方向与演化称号（无硬编码职业）。
var tag_counts: Dictionary = {}
var total_cards: int = 0
var dominant_tags: Array[String] = []
var identity_title: String = "未定型旅者"
var identity_summary: String = "尚未形成固定流派，自由挑选机制卡牌以塑造你的角色。"


static func analyze(deck_ids: Array[String], card_db: CardDatabase) -> BuildProfile:
	var profile := BuildProfile.new()
	profile.total_cards = deck_ids.size()

	for raw_cid in deck_ids:
		var cid: String = raw_cid.substr(0, raw_cid.length() - 1) if raw_cid.ends_with("+") else raw_cid
		var def: CardDefinition = card_db.get_card(cid)
		if def == null:
			continue
		for tag_id in def.mechanic_tags:
			profile.tag_counts[tag_id] = int(profile.tag_counts.get(tag_id, 0)) + 1

	# 统计非 common 的主导机制标签
	var non_common: Array[Dictionary] = []
	for tag_id in profile.tag_counts.keys():
		if str(tag_id) == "common":
			continue
		non_common.append({"id": str(tag_id), "count": int(profile.tag_counts[tag_id])})

	non_common.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["count"]) > int(b["count"])
	)

	for i in range(mini(3, non_common.size())):
		profile.dominant_tags.append(str(non_common[i]["id"]))

	var self_dmg: int = int(profile.tag_counts.get("self_damage", 0))
	var strength: int = int(profile.tag_counts.get("strength", 0))
	var exhaust: int = int(profile.tag_counts.get("exhaust", 0))
	var draw_cnt: int = int(profile.tag_counts.get("draw", 0))
	var vuln: int = int(profile.tag_counts.get("vulnerable", 0))
	var poison: int = int(profile.tag_counts.get("poison", 0))
	var shiv: int = int(profile.tag_counts.get("shiv", 0))
	var discard: int = int(profile.tag_counts.get("discard", 0))

	if profile.total_cards == 0:
		profile.identity_title = "空白旅者"
		profile.identity_summary = "还没有选牌，点击下方卡牌池开始构筑你的第一套牌组。"
	elif poison >= 2:
		profile.identity_title = "幽毒暗杀者"
		profile.identity_summary = "以【剧毒侵蚀】为核心：叠加高额中毒并配合触媒与毒性爆发融化强敌。"
	elif shiv >= 2:
		profile.identity_title = "疾风刃舞者"
		profile.identity_summary = "以【小刀连击】为核心：高频生成 0 费小刀，叠加精准与刀扇倾泻狂风连斩。"
	elif discard >= 3:
		profile.identity_title = "奇巧诡术师"
		profile.identity_summary = "以【弃牌奇巧】为核心：高速滤牌丢弃，触发奇巧免费出牌实现无限运转。"
	elif self_dmg >= 2 and strength >= 2:
		profile.identity_title = "血怒觉醒者"
		profile.identity_summary = "已初具【放血自残 × 力量翻倍】体系雏形：通过撕裂与放血叠加力量，再以突破引爆输出。"
	elif exhaust >= 1 and draw_cnt >= 2:
		profile.identity_title = "灰烬契约师"
		profile.identity_summary = "偏向【消耗提纯 × 高速过牌】运转：烧毁冗余牌以快速循环关键核心组件。"
	elif vuln >= 1 and (strength >= 1 or draw_cnt >= 1):
		profile.identity_title = "铁血破阵者"
		profile.identity_summary = "偏向【易伤破甲 × 稳健强攻】：利用痛击打开增伤窗口后集火斩杀。"
	elif self_dmg >= 1:
		profile.identity_title = "猩红试炼者"
		profile.identity_summary = "开始涉足【自残放血】机制，搭配【撕裂】与【突破】将触发质变联动。"
	else:
		profile.identity_title = "未定型旅者"
		profile.identity_summary = "目前以泛用基础攻防为主，继续挑选机制牌即可逐步演化出专属角色定位。"

	return profile
