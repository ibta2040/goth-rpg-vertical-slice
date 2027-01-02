extends RefCounted
## Piece 44 checks for fen crafting/loot and save migration.

func item7() -> Array:
	var out: Array = []
	var cr = GreyFens.mod("crafting")
	var lo = GreyFens.mod("loot")
	var gm = GameManager
	var iv = gm.inventory
	cr.reset()
	gm.coin = 100
	gm.weapon_bonus = 0
	gm.armor_bonus = 0
	for key in ["bog_scale", "reed_fiber", "witch_hexbag", "sovereigns_reed", "fen_blade", "mire_cloak", "sovereign_guard", "fen_token"]:
		iv.erase(key)
	out.append(cr.tier() == 5 and cr.recipe_count() == 3 and cr.recipes().size() == 3 and cr.vendor_stock_count() == 5 and cr.restock_count() == 5)
	for rid in cr.recipes():
		out.append(cr.has_recipe(rid) and cr.recipe_name(rid) != "" and cr.recipe_uses_fen_drop(rid) and not cr.recipe_cost(rid).is_empty())
	out.append(not cr.can_craft("fen_blade") and not cr.craft("fen_blade") and not cr.can_craft("unknown"))
	iv["bog_scale"] = 4
	iv["reed_fiber"] = 5
	iv["witch_hexbag"] = 2
	iv["sovereigns_reed"] = 1
	out.append(cr.can_craft("fen_blade") and cr.craft("fen_blade") and int(iv.get("fen_blade", 0)) == 1 and int(iv["bog_scale"]) == 2 and int(iv["reed_fiber"]) == 3 and gm.weapon_bonus == 14)
	out.append(cr.craft("mire_cloak") and int(iv.get("mire_cloak", 0)) == 1 and int(iv["reed_fiber"]) == 1 and int(iv["witch_hexbag"]) == 1 and gm.armor_bonus == 12)
	out.append(cr.craft("sovereign_guard") and int(iv.get("sovereign_guard", 0)) == 1 and not iv.has("sovereigns_reed") and not iv.has("bog_scale") and gm.armor_bonus == 30)
	cr.reset()
	gm.coin = 100
	iv.erase("fen_token")
	var sd: int = cr.restock_day_count()
	var fp: int = cr.price("fen_token")
	out.append(cr.vendor_has_token() and cr.in_stock("fen_token") and fp > 0 and cr.has_price("fen_token") and cr.vendor_stock().size() == 5)
	out.append(cr.buy_item("fen_token") and not cr.in_stock("fen_token") and int(iv.get("fen_token", 0)) == 1 and gm.coin == 100 - fp and not cr.buy_item("fen_token"))
	out.append(cr.buy_item("bog_scale") and cr.buy_item("reed_fiber") and cr.buy_item("witch_hexbag") and cr.buy_item("fen_charm") and cr.vendor_stock_count() == 0)
	out.append(cr.restock() == 5 and cr.vendor_stock_count() == 5 and cr.restock_day_count() == sd + 1 and cr.in_stock("fen_token"))
	cr.save_state()
	cr.stock = []
	out.append(cr.load_state() and cr.in_stock("fen_token") and cr.restock_day_count() == sd + 1)
	out.append(lo.enemy_count() == 3 and lo.loot_table().size() == 3 and lo.total_drop_entries() >= 9 and lo.token_is_findable() and lo.token_sources().size() == 3)
	var bd: Array = lo.loot_for("bog_skulker", 0.0)
	var hd: Array = lo.loot_for("fen_witch", 0.99)
	out.append(bd.has("bog_scale") and bd.has("fen_token") and bd.has("reed_fiber") and hd.has("witch_hexbag") and not hd.has("fen_token"))
	iv.erase("bog_scale")
	iv.erase("fen_token")
	var dr: Array = lo.grant_loot("bog_skulker", 0.0)
	var ld: Array = lo.loot_for("reed_stalker", 0.15)
	out.append(dr.has("fen_token") and int(iv.get("fen_token", 0)) == 1 and int(iv.get("bog_scale", 0)) == 1 and ld.has("reed_fiber") and ld.has("fen_token") and ld.has("bog_scale") and not ld.has("fen_charm") and lo.loot_for("unknown", 0.0).is_empty())
	return out

func item8() -> Array:
	var out: Array = []
	var sv = GreyFens.mod("save")
	var d = GreyFens.mod("district")
	var qu = GreyFens.mod("quests")
	var gu = GreyFens.mod("guide")
	var bo = GreyFens.mod("boss")
	var cr = GreyFens.mod("crafting")
	out.append(sv.save_version() == 3 and sv.SAVE_VERSION == 3 and sv.needs_migration({"save_version": 2}) and not sv.needs_migration({"save_version": 3}) and sv.game_version() == "v3.7")
	var old: Dictionary = {"save_version": 2, "game_version": "v3.6", "player_name": "Old Hero", "coin": 77, "inventory": {"sword": 1}, "old_field": "keep"}
	var mig: Dictionary = sv.migrate(old)
	out.append(mig["save_version"] == 3 and mig["game_version"] == "v3.7" and mig["player_name"] == "Old Hero" and int(mig["coin"]) == 77 and mig["inventory"].get("sword", 0) == 1 and mig["old_field"] == "keep")
	var defs: Dictionary = sv.default_fields()
	out.append(not defs.is_empty() and defs.size() >= 9 and sv.field_count() == defs.size())
	for key in defs.keys():
		out.append(mig.has(key))
	out.append(not bool(mig["fen_door_open"]) and int(mig["fen_token"]) == 0 and mig["fen_weather"] == "clear" and mig["fen_outcome"] == "" and mig["fen_quests"]["active"].is_empty() and mig["fen_quests"]["completed"].is_empty() and mig["fen_quests"]["outcomes"].is_empty())
	out.append(not bool(mig["fen_guide"]["recruited"]) and int(mig["fen_guide"]["loyalty"]) == 0 and int(mig["fen_guide"]["growth"]) == 0 and float(mig["fen_guide"]["cooldown_left"]) == 0.0 and not bool(mig["mire_sovereign"]["defeated"]) and not bool(mig["mire_sovereign"]["dropped"]) and int(mig["mire_sovereign"]["phase_index"]) == 0)
	out.append(int(mig["fen_crafting"]["tier"]) == 5 and int(mig["fen_crafting"]["restock_day"]) == 1 and mig["fen_crafting"]["stock"].size() == 5 and not bool(mig["fen_loot"]["token_found"]) and int(mig["fen_loot"]["token_drops"]) == 0)
	var bad: Dictionary = {"save_version": 1, "fen_token": "oops", "fen_weather": "meteor", "fen_guide": {"loyalty": 99, "growth": -4, "cooldown_left": -9}, "mire_sovereign": {"phase_index": 99}, "fen_quests": {"completed": "bad", "outcomes": {"the_mire_pact": "bogus"}}}
	var bm: Dictionary = sv.migrate(bad)
	out.append(bm["save_version"] == 3 and int(bm["fen_token"]) == 0 and int(bm["fen_guide"]["loyalty"]) == 10 and int(bm["fen_guide"]["growth"]) == 0 and float(bm["fen_guide"]["cooldown_left"]) == 0.0 and int(bm["mire_sovereign"]["phase_index"]) == 0 and bm["fen_quests"]["completed"].is_empty() and not bm["fen_quests"]["outcomes"].has("the_mire_pact") and bm["fen_weather"] == "clear")
	_write("user://save.json", JSON.stringify(old))
	out.append(sv.migrate_file() and FileAccess.file_exists("user://grey_fens_save.json") and sv.last_save_version() == 3 and FileAccess.file_exists("user://save.json"))
	out.append(sv.load_state() and sv.last_save_version() == 3 and not d.gate_open and d.weather_applied == "clear" and qu.completed.is_empty() and not gu.is_recruited() and not bo.defeated and cr.tier() == 5 and cr.restock_day_count() == 1)
	sv.apply_to_modules(mig)
	out.append(not d.gate_open and d.weather_applied == "clear" and qu.completed.is_empty() and not gu.is_recruited() and not bo.defeated and cr.restock_day_count() == 1)
	_write("user://fen_guide.json", "{\"save_version\":1}")
	gu.reset()
	gu.recruited = true
	out.append(gu.load_state() and not gu.is_recruited() and gu.loyalty_value() == 0 and gu.growth_level() == 0 and gu.ability_cooldown_left() == 0.0)
	_write("user://grey_fens_quests.json", "{\"save_version\":1}")
	out.append(qu.load_state() and qu.completed.is_empty() and qu.active.is_empty() and qu.outcomes.is_empty())
	_write("user://mire_sovereign.json", "{\"save_version\":1}")
	bo.reset()
	bo.health = 1.0
	bo.defeated = true
	out.append(bo.load_state() and bo.health == bo.MAX_HEALTH and not bo.defeated and not bo.dropped)
	_write("user://fen_crafting.json", "{\"save_version\":1}")
	cr.stock = []
	out.append(cr.load_state() and cr.restock_day_count() == 1 and cr.vendor_stock_count() == 5)
	return out

func _write(s: String, t: String) -> void:
	var z = FileAccess.open(s, FileAccess.WRITE)
	z.store_string(t)
	z.close()
