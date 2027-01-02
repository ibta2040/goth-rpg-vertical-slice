extends RefCounted
## Piece 44 checks for the Grey Fens world: district, weather, enemies and boss.

func item1(g: Node, rooms: Array) -> Array:
	var out: Array = []
	var gf = GreyFens
	var d = gf.mod("district")
	var iv = GameManager.inventory
	var root: Node = g.get_node("GreyFens")
	out.append(root.is_in_group("grey_fens"))
	out.append(gf.room_count() == 12 and gf.entrance_count() == 2 and d.entrance_count() == 2)
	var rc: int = 0
	for ch in root.get_children():
		if ch.is_in_group("grey_fens_rooms"):
			rc += 1
	out.append(rc == 12)
	for r in rooms:
		out.append(d.has_room(r) and root.has_node(r))
		out.append(d.water_tint_for(r) == d.WATER_COLOR)
		out.append(root.get_node(r).has_node("GreenWater"))
	for e in ["GlassHarbourFerry", "RivercampLeechPath"]:
		out.append(d.has_entrance(e) and root.has_node(e))
	out.append(d.water_tint().g > d.water_tint().r)
	out.append(gf.music_hook() == "grey_fens_mire" and d.music_for("grey_fens") == "grey_fens_mire" and d.music_for("noble_quarter") == "")
	out.append(d.connects_to_glass_harbour() and GlassHarbour.connects_to_grey_fens() and d.connects_to_rivercamp() and Rivercamp.connects_to_grey_fens())
	for pr in [["glass_harbour", "grey_fens"], ["grey_fens", "glass_harbour"], ["rivercamp", "grey_fens"], ["grey_fens", "rivercamp"]]:
		out.append(FastTravelMenu.route_allowed(pr[0], pr[1]))
	out.append(TravelLinks.all_ok() and TravelLinks.link_count() == 19 and TravelLinks.has_link("glass_harbour<->grey_fens") and TravelLinks.has_link("rivercamp<->grey_fens"))
	out.append(FastTravelMenu.has_any_place("grey_fens") and NobleTravel.ARRIVALS.has("grey_fens") and MapScreen.icon_for("grey_fens") == "FENS")
	out.append(gf.travel_from_glass_harbour() and d.last_travel == "glass_harbour" and d.weather_applied == "mire_mist")
	out.append(gf.travel_from_rivercamp() and d.last_travel == "rivercamp")
	out.append(gf.travel_door_to("glass_harbour") and d.last_travel == "glass_harbour" and not gf.travel_door_to("noble_quarter"))
	var td = d.travel_door_node(g)
	out.append(td != null and td.get_meta("destinations").has("glass_harbour") and td.get_meta("destinations").has("rivercamp"))
	out.append(gf.travel_back("rivercamp") and d.last_travel == "rivercamp")
	iv.erase("fen_token")
	var gate = d.door_node(g)
	out.append(gate != null and d.door_is_locked(g) and not d.has_fen_token() and not gf.open_fen_gate(g) and d.door_is_locked(g))
	out.append(gf.grant_fen_token() and d.has_fen_token() and gf.open_fen_gate(g) and not d.door_is_locked(g) and gate.get_meta("locked") == false and gate.get_node("DoorShape").disabled)
	return out

func item2() -> Array:
	var out: Array = []
	var we = GreyFens.mod("weather")
	Weather.set_weather("clear")
	out.append(Weather.weather_kinds().has("mire_mist") and we.weather_kind() == "mire_mist")
	Weather.set_weather("mire_mist")
	out.append(Weather.is_mire_mist() and Weather.guard_sight_multiplier() == 0.4 and Weather.sight_distance(10.0) == 4.0)
	out.append(Weather.player_speed_multiplier() == 0.7 and Weather.slows_movement() and we.shortens_sight() and we.slows_player() and Weather.light_level() == 0.55 and we.mist_density() > 0.5)
	for x in [["rain", 0.85, 0.95], ["fog", 0.5, 1.0], ["snow", 0.9, 0.75], ["ash", 0.8, 1.0], ["storm", 0.7, 1.0], ["clear", 1.0, 1.0]]:
		Weather.set_weather(x[0])
		out.append(Weather.guard_sight_multiplier() == x[1] and Weather.player_speed_multiplier() == x[2])
	Weather.set_weather("clear")
	out.append(we.apply_mist() and Weather.is_mire_mist() and we.is_mist_active())
	out.append(we.restore_previous() == "clear" and Weather.is_clear() and not we.is_mist_active())
	out.append(not bool(we.look_for_room("noble_quarter")["green_water"]) and we.look_for_room("noble_quarter")["weather"] == "clear")
	for r in we.FEN_ROOMS:
		out.append(we.is_fen_room(r) and bool(we.look_for_room(r)["green_water"]) and bool(we.look_for_room(r)["mist"]))
	return out

func item3(g: Node) -> Array:
	var out: Array = []
	var en = GreyFens.mod("enemies")
	var lo = GreyFens.mod("loot")
	out.append(en.enemy_count() == 3 and en.enemies().size() == 3 and en.spawn_room_count() == 12 and en.spawn_table().size() == 12 and en.total_spawn_entries() >= 24)
	for id in ["bog_skulker", "reed_stalker", "fen_witch"]:
		out.append(en.has_enemy(id) and en.enemy_name(id) != "" and not en.stats(id).is_empty())
		out.append(en.has_elite(id) and en.elite_modifier(id) != "" and en.elite_sign(id) != "")
		var st: Dictionary = en.stats(id)
		var es: Dictionary = en.elite_stats(id)
		out.append(es.get("elite", false) and float(es["health"]) > float(st["health"]) and float(es["damage"]) > float(st["damage"]) and es["sign"] != "")
		out.append(g.has_node("FenSpawn_" + id) and g.has_node("FenElite_" + id) and bool(g.get_node("FenElite_" + id).get_meta("elite")))
		out.append(lo.has_loot(id) and lo.guaranteed_drops(id).size() > 0 and lo.chance_drops(id).size() > 0 and lo.drop_count(id) >= 3 and lo.uses_fen_drops(id) and lo.token_source(id))
	out.append(en.witch_is_ranged() and en.witch_attack_range() >= 6.0 and en.witch_hex_only() and en.witch_hex_damage() == 0.0)
	var hx: Dictionary = en.make_witch_hex()
	out.append(hx["kind"] == "slow_hex" and float(hx["damage"]) == 0.0 and float(hx["slow"]) < 1.0 and en.hex_affects(3.0) and not en.hex_affects(20.0))
	out.append(en.tick_witch_hex(hx, 1.0, true) == en.HEX_SLOW and en.tick_witch_hex(hx, 1.0, false) == 0.0 and float(hx["time_left"]) < en.HEX_DURATION and float(hx["time_left"]) >= 0.0)
	return out

func item4(g: Node) -> Array:
	var out: Array = []
	var bo = GreyFens.mod("boss")
	var iv = GameManager.inventory
	var nw = NobleWiring
	bo.reset()
	iv.erase("sovereigns_reed")
	out.append(bo.phase_count() == 3 and bo.phases().size() == 3 and bo.current_phase() == "reed_veil" and bo.telegraph_count() == 3)
	for ph in ["reed_veil", "tide_of_mire", "sovereign_wrath"]:
		out.append(bo.has_telegraph(ph) and not bo.phase_telegraph(ph).is_empty() and float(bo.phase_telegraph(ph)["windup"]) > 0.0)
	out.append(bo.arena_exists_in(g) and bo.boss_node(g) != null and bo.boss_node(g).get_meta("boss_name") == "The Mire Sovereign" and bo.boss_node(g).get_meta("drop") == "sovereigns_reed" and bo.boss_node(g).get_meta("phase_count") == 3 and bo.unique_drop_item() == bo.UNIQUE_DROP)
	out.append(nw.boss_rotation().has("The Mire Sovereign") and nw.rotation_count() == 14 and nw.boss_rotation().has("Master of Coin") and nw.boss_rotation().has("Court Herald") and nw.boss_rotation().has("Abbot of Tides") and nw.rotate_boss() == "Prison Warden")
	out.append(bo.start() and bo.telegraph_active and not bo.active_telegraph().is_empty() and bo.active_telegraph()["name"] == "Reed Sweep")
	var h0: Dictionary = bo.tick_telegraph(1.3)
	out.append(not h0.is_empty() and h0["phase"] == "reed_veil" and h0["damage"] == 18.0 and not bo.telegraph_active)
	out.append(bo.take_damage(140.0) == 1 and bo.current_phase() == "tide_of_mire" and bo.telegraph_active and bo.telegraphs_played >= 2)
	out.append(bo.take_damage(140.0) == 2 and bo.current_phase() == "sovereign_wrath" and bo.enrage_multiplier() > 1.0 and bo.outgoing_damage(10.0) > 10.0)
	var h2: Dictionary = bo.tick_telegraph(2.0)
	out.append(not h2.is_empty() and h2["phase"] == "sovereign_wrath" and float(h2["damage"]) > 34.0)
	bo.take_damage(500.0)
	var dr: Dictionary = bo.on_defeat()
	out.append(bo.defeated and dr.get("drop", "") == "sovereigns_reed" and int(iv.get("sovereigns_reed", 0)) == 1 and bo.on_defeat().get("drop", "") == "sovereigns_reed" and int(iv.get("sovereigns_reed", 0)) == 1)
	return out
