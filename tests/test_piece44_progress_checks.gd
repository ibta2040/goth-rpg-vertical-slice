extends RefCounted
## Piece 44 checks for Grey Fens quests and the Fen Guide companion.

func item5() -> Array:
	var out: Array = []
	var qu = GreyFens.mod("quests")
	var gm = GameManager
	var iv = gm.inventory
	qu.reset()
	gm.active_quests = []
	gm.completed_quests = []
	gm.coin = 0
	out.append(qu.quest_count() == 7 and qu.main_count() == 4 and qu.side_count() == 3)
	for id in qu.quests():
		out.append(qu.has_quest(id) and qu.quest_name(id) != "" and qu.start_text(id) != "" and qu.step_count(id) >= 3 and not qu.reward(id).is_empty() and qu.hint(id) != "")
	var aq: String = "fens_path_patrol"
	iv.erase("fen_charm")
	out.append(qu.start(aq) and qu.is_active(aq) and gm.active_quests.has("Main: Fen Path Patrol") and qu.hint(aq) == qu.steps(aq)[0] and not qu.start(aq))
	out.append(qu.advance(aq) and qu.step_index(aq) == 1 and qu.hint(aq) == qu.steps(aq)[1] and not qu.complete(aq))
	out.append(qu.finish(aq) and qu.is_completed(aq) and gm.coin == 35 and int(iv.get("fen_charm", 0)) == 1 and gm.completed_quests.has("Main: Fen Path Patrol") and qu.hint(aq).contains("Completed"))
	out.append(qu.journal_act() == "Act 3: The Wilds" and JournalMapPass.act_for(qu.journal_entry(aq)) == "Act 3: The Wilds" and qu.journal_entry(aq) == "Main: Fen Path Patrol")
	var pq: String = "the_mire_pact"
	out.append(qu.requires_choice(pq) and qu.choices(pq).size() == 2 and qu.choices(pq).has("spare_fen_witch") and qu.choices(pq).has("break_the_hex"))
	var sl: String = qu.later_line(pq, "spare_fen_witch")
	var br: String = qu.later_line(pq, "break_the_hex")
	out.append(sl != "" and br != "" and sl != br and qu.outcome_line(pq, "spare_fen_witch") != qu.outcome_line(pq, "break_the_hex"))
	qu.reset()
	gm.active_quests = []
	gm.completed_quests = []
	gm.coin = 0
	iv.erase("witch_sigil")
	iv.erase("broken_hex")
	out.append(qu.start(pq) and not qu.finish(pq))
	out.append(qu.finish(pq, "spare_fen_witch") and qu.outcome(pq) == "spare_fen_witch" and qu.outcome_line(pq).contains("spare") and qu.later_line(pq) == sl and gm.coin == 60 and int(iv.get("witch_sigil", 0)) == 1 and qu.later_line(pq) != br)
	qu.save_state()
	qu.active = {}
	qu.completed = []
	qu.outcomes = {}
	out.append(qu.load_state() and qu.is_completed(pq) and qu.outcome(pq) == "spare_fen_witch" and qu.later_line(pq) == sl)
	for sid in qu.side_quests():
		out.append(qu.start(sid) and qu.finish(sid) and qu.is_completed(sid) and gm.completed_quests.has(qu.journal_entry(sid)))
	out.append(qu.hint("unknown") == "" and not qu.start("unknown"))
	return out

func item6(g: Node) -> Array:
	var out: Array = []
	var gu = GreyFens.mod("guide")
	var gm = GameManager
	var bl = g.get_node("HUD").get_node_or_null("FenGuideBanterLabel")
	gu.reset()
	gm.active_quests = []
	gm.completed_quests = []
	out.append(not gu.is_recruited() and gu.route_number() == 5 and gu.is_fifth_route() and gu.companion_name() == "Fen Guide" and gu.max_growth() == 2 and gu.recruit_step_count() == 3)
	out.append(gu.start_recruit_quest() and not gu.is_recruited() and gm.active_quests.has("Side: The Fen Guide") and not gu.start_recruit_quest())
	out.append(gu.advance_recruit_quest() and gu.recruit_step() == 1 and gu.advance_recruit_quest() and gu.advance_recruit_quest() and not gu.advance_recruit_quest())
	out.append(gu.complete_recruit_quest() and gu.is_recruited() and gm.completed_quests.has("Side: The Fen Guide") and not gm.active_quests.has("Side: The Fen Guide"))
	out.append(gu.ability_unlocked() and gu.ability_name() == "Reed Step" and gu.ability_id() == "fen_guide_reed_step" and gu.ability_cooldown() > 0.0 and gu.dash_distance() >= 3.0)
	var base: float = gu.ability_cooldown()
	out.append(gu.trigger_ability() and gu.is_dashing() and gu.ability_cooldown_left() > 0.0 and not gu.trigger_ability() and gu.reed_step_dash().length() == 0.0)
	gu.save_state()
	var sc: float = gu.ability_cooldown_left()
	gu.cooldown_left = 0.0
	gu.dash_active = false
	out.append(gu.load_state() and gu.is_recruited() and is_equal_approx(gu.ability_cooldown_left(), sc) and gu.ability_cooldown_left() > 0.0 and not gu.is_dashing())
	out.append(gu.growth_level() == 0 and gu.grow() and gu.growth_level() == 1 and gu.grow() and gu.growth_level() == 2 and not gu.grow() and gu.ability_cooldown() < base and gu.dash_distance() == 4.5)
	gu.cooldown_left = 0.0
	var off: Vector3 = gu.reed_step_dash(Vector3(1, 0, 0))
	out.append(off.x > 3.0 and abs(off.y) < 0.01 and gu.ability_cooldown_left() > 0.0 and bl != null and not bl.visible)
	gu.cooldown_left = 0.0
	gu.loyalty = 0
	out.append(not gu.is_high_loyalty() and gu.enter_room("fens_path") == gu.banter_low("fens_path") and bl != null and bl.visible and bl.text.contains("Fen Guide:"))
	gu.add_loyalty(5)
	out.append(gu.is_high_loyalty() and gu.enter_room("mire_throne") == gu.banter_high("mire_throne") and bl != null and bl.visible and gu.enter_room("not_a_room") == "")
	gu.add_loyalty(99)
	out.append(gu.loyalty_value() == 10)
	for r in gu.banter_rooms():
		out.append(gu.has_banter(r) and gu.banter_low(r) != "" and gu.banter_high(r) != "" and gu.banter_low(r) != gu.banter_high(r))
	return out
