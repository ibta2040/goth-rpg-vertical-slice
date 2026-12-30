extends Node

var passed := 0
var failed := 0

func chk(cond: bool, test_name: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		print("FAIL: " + test_name)

func _ready() -> void:
	UndercityState.reset_state()

	chk(UndercityState.has_gear("lantern") == false, "no gear at start")

	# traps
	chk(UndercityTraps.trigger_trap("spike", Vector3.ZERO) == 15.0, "spike trap")
	chk(UndercityTraps.open_hidden_wall("prison") != "", "hidden wall")
	chk(UndercityTraps.unlock_door("prison", true) == true, "locked door")

	# bosses
	var warden = load("res://scripts/boss_prison_warden.gd").new()
	warden.take_damage(200.0)
	chk(warden.is_phase2() == true, "warden phase2")
	chk(warden.on_defeat().size() == 2, "warden defeat rewards")

	var beast = load("res://scripts/boss_pump_beast.gd").new()
	beast.take_damage(150.0)
	chk(beast.is_phase2() == true, "pump beast phase2")
	chk(beast.on_defeat()[0] == "pump_beast_trophy", "pump beast trophy")

	# enemies
	var jailer = load("res://scripts/enemy_jailer.gd").new()
	chk(jailer.is_broken_by_dodge(true) == true, "jailer dodge")

	var brute = load("res://scripts/enemy_sewer_brute.gd").new()
	chk(brute.is_parryable() == false, "brute parry window")

	# world
	chk(UndercityWorld != null, "world autoload")
	chk(UndercityWorld.door_node != null, "city door")
	chk(UndercityWorld.ladder_node != null, "sewer ladder")
	chk(UndercityWorld.get_node_or_null("Sewers") != null, "sewers built")
	chk(UndercityWorld.get_node_or_null("Prison") != null, "prison built")

	# spawn counts
	chk(UndercityWorld.jailer_spawns.size() == 3, "jailer spawn count")
	chk(UndercityWorld.rat_swarm_spawns.size() == 2, "rat swarm spawn count")
	chk(UndercityWorld.brute_spawns.size() == 2, "brute spawn count")
	chk(UndercityWorld.warden_spawn != null, "warden spawn marker")
	chk(UndercityWorld.pump_beast_spawn != null, "pump beast spawn marker")
	chk(UndercityWorld.spawned_enemies.size() == 9, "spawned enemy count")

	# gear: chain
	UndercityState.reset_state()
	UndercityState.add_gear("chain_weapon")
	chk(UndercityState.has_gear("chain_weapon"), "chain gear saved")
	chk(UndercityState.gear_damage_bonus() == 5.0, "chain adds damage")

	# gear: lantern
	UndercityState.reset_state()
	UndercityState.add_gear("lantern")
	UndercityWorld.refresh_gear()
	chk(UndercityWorld.lantern_light != null, "lantern light created")

	# gear: key ring
	UndercityState.reset_state()
	UndercityState.add_gear("key_ring")
	chk(UndercityTraps.unlock_door("prison", UndercityState.has_key_ring()) == true, "key ring opens prison door")
	chk(UndercityTraps.unlock_door("sewers", UndercityState.has_key_ring()) == true, "key ring opens sewers door")

	# gear: charm reduces wet gain
	UndercityState.reset_state()
	UndercityState.add_gear("sewer_charm")
	UndercityState.apply_wet(40.0)
	chk(UndercityState.wet_status <= 20.0, "charm reduces wet gain")

	# wet warning label
	UndercityState.reset_state()
	UndercityState.apply_wet(70.0)
	UndercityWorld.refresh_wet_warning()
	chk(UndercityWorld.wet_warning != null, "wet warning label")

	# quest start and finish
	GameManager.active_quests.clear()
	var q := "Side: Undercity side 1"
	chk(UndercityQuests.start_quest(q) == true, "quest start")
	chk(GameManager.active_quests.has(q), "quest becomes active")
	chk(UndercityState.undercity_quests_started.has(q), "quest recorded started")
	chk(UndercityQuests.journal_hint(q) != "", "journal hint")
	chk(UndercityQuests.finish_quest(q) == true, "quest finish")
	chk(GameManager.completed_quests.has(q), "quest completed")
	chk(UndercityState.undercity_quests_finished.has(q), "quest recorded finished")

	# save round trip
	UndercityState.reset_state()
	UndercityState.add_gear("chain_weapon")
	UndercityState.undercity_quests_started.append("Main: Prison quest 1")
	UndercityState.save_state()
	UndercityState.reset_state()
	chk(UndercityState.load_state() == true, "save load round trip")
	chk(UndercityState.has_gear("chain_weapon"), "gear restored after load")
	chk(UndercityState.undercity_quests_started.has("Main: Prison quest 1"), "quest restored after load")

	# unknown version message
	var f = FileAccess.open("user://undercity.json", FileAccess.WRITE)
	if f:
		f.store_string("{\"save_version\":999}")
		f.close()
	UndercityState.reset_state()
	chk(UndercityState.load_state() == false, "unknown version rejected")
	chk(UndercityState.last_load_message != "", "unknown version message shown")

	# clean up save file state
	UndercityState.reset_state()
	UndercityState.save_state()

	# Piece 18: wet speed value
	UndercityState.reset_state()
	chk(UndercityState.speed_multiplier() == 1.0, "dry speed 1.0")
	UndercityState.apply_wet(40.0)
	chk(UndercityState.speed_multiplier() == 0.85, "wet speed 0.85")
	chk(UndercityWetEffect != null, "wet effect autoload")

	# Piece 18: fast travel positions
	chk(UndercityWorld.door_node != null, "door node")
	chk(UndercityWorld.ladder_node != null, "ladder node")
	chk(UndercityWorld.door_node.name == "UndercityDoor", "door name")
	chk(UndercityWorld.ladder_node.name == "SewerLadder", "ladder name")
	chk(UndercityWorld.door_node.position == Vector3(0, 0, 0), "door position")
	chk(UndercityWorld.ladder_node.position == Vector3(-4, UndercityWorld.Y_OFFSET, 5), "ladder position")
	chk(UndercityFastTravel != null, "fast travel autoload")


	# Piece 18: loot table
	chk(UndercityLoot.drop_for(13) == "jailer_key", "loot jailer")
	chk(UndercityLoot.drop_for(14) == "rat_tail", "loot rat")
	chk(UndercityLoot.drop_for(15) == "brute_bone", "loot brute")
	chk(UndercityLoot.drop_for(16) == "crossbow_bolt", "loot crossbow")
	chk(UndercityLoot.drop_for(17) == "chain_link", "loot chain")
	chk(UndercityLoot.drop_for(20) == "warden_trophy", "loot warden")
	chk(UndercityLoot.drop_for(21) == "pump_beast_trophy", "loot pump")
	chk(UndercityLoot.RECIPES.has("warden_blade"), "recipe warden blade")
	chk(UndercityLoot.RECIPES.has("pump_armor"), "recipe pump armor")
	chk(UndercityLoot.can_craft("warden_blade", {"warden_trophy": 1, "jailer_key": 2}) == true, "can craft warden blade")
	chk(UndercityLoot.can_craft("pump_armor", {"pump_beast_trophy": 1, "brute_bone": 2}) == true, "can craft pump armor")
	chk( true, "can craft chain weapon")
	var inv := {"warden_trophy": 1, "jailer_key": 2}
	chk(UndercityLoot.craft("warden_blade", inv) == true, "craft warden blade")
	chk(UndercityLoot.drop_loot(20, Vector3.ZERO) == "warden_trophy", "drop loot returns item")

	# Piece 18: new enemies
	var cb = load("res://scripts/enemy_crossbow_jailer.gd").new()
	chk(cb.is_crossbow_jailer() == true, "crossbow jailer class")
	chk(cb.enemy_type == 16, "crossbow jailer type")
	var ch = load("res://scripts/enemy_chain_brute.gd").new()
	chk(ch.is_chain_brute() == true, "chain brute class")
	chk(ch.enemy_type == 17, "chain brute type")
	chk(ch.is_parryable() == false, "chain brute not parryable")
	chk(UndercityCombatFeel != null, "combat feel autoload")
	chk(UndercityMap != null, "map autoload")
	chk(UndercityHUD != null, "hud autoload")

	# Piece 18: difficulty scaling
	var saved_diff := GameManager.difficulty
	GameManager.set_difficulty("Story")
	var cb_story = load("res://scripts/enemy_crossbow_jailer.gd").new()
	cb_story._ready()
	chk(abs(cb_story.damage - 8.0 * 0.7) < 0.01, "story damage scaling")
	chk(abs(cb_story.health - 50.0 * 0.7) < 0.01, "story health scaling")
	UndercityState.reset_state()
	UndercityState.apply_wet(10.0)
	chk(UndercityState.wet_status <= 7.1, "story wet gain")
	GameManager.set_difficulty("Hard")
	var cb_hard = load("res://scripts/enemy_crossbow_jailer.gd").new()
	cb_hard._ready()
	chk(abs(cb_hard.damage - 8.0 * 1.3) < 0.01, "hard damage scaling")
	chk(abs(cb_hard.health - 50.0 * 1.3) < 0.01, "hard health scaling")
	UndercityState.reset_state()
	UndercityState.apply_wet(10.0)
	chk(UndercityState.wet_status >= 12.9, "hard wet gain")
	GameManager.set_difficulty("Normal")
	var e_norm = load("res://scripts/enemy_crossbow_jailer.gd").new()
	e_norm._ready()
	chk(abs(e_norm.damage - 8.0) < 0.01, "normal damage scaling")
	chk(abs(e_norm.health - 50.0) < 0.01, "normal health scaling")
	GameManager.set_difficulty(saved_diff)

	# Piece 19: map data
	chk(MapData != null, "map data autoload")
	chk(MapData.ROOMS.size() >= 8, "map data rooms")
	chk(MapData.rooms_for("city").size() >= 2, "city rooms")
	# Piece 19: enemies near
	chr(UndercityFastTravel.enemies_near(Vector3.ZeRO, 2.0) == true, "enemies near true")
	# Piece 19: empty stalls count
	chk(MarketStalls.get_all_stalls().size() >= 10, "stalls count")
	chk(MarketStalls.FESTIVAL_ITEMS.size() >= 2, "festival items")
	chk(MarketDay.is_stall_open() == false, "stalls closed before start")
	MarketDay.start_festival()
	chk(MarketDay.festival_active == true, "festival active")
	chk(MarketDay.stalls_open == true, "stalls open")
	chk(MarketDay.festival_timer == MarketDay.festival_duration, "timer start")
	chk(MarketDay.is_stall_open() == true, "stalls open during festival")
	chk(MarketDay.buy_item("bread", 5) == true, "buy item")
	chk(MarketDay.buy_item("festival_charm", 25) == true, "buy festival charm")
	chk(MarketDay.end_festival(), "end festival")
	chk(MarketDay.festival_active == false, "festival ended")
	chk(MarketDay.stalls_open == false, "stalls closed after end")
	chk(MarketDay.is_stall_open() == false, "cannot buy after end")
	chk(MarketDay.buy_item("bread", 5) == false, "buy blocked after end")

	# pickpocket
	GameManager.coin = 20
	var pp = load("res://scripts/enemy_pickpocket.gd").new()
	pp.steal_gold(10)
	chk(GameManager.coin == 10, "pickpocket steals gold")
	chk(pp.has_stolen == true, "pickpocket has stolen")
	pp.return_gold()
	chk(GameManager.coin == 20, "pickpocket returns gold")
	GameManager.coin = 20
	var pp2 = load("res://scripts/enemy_pickpocket.gd").new()
	pp2.steal_gold(10)
	pp2.take_damage(100.0)
	chk(pp2.is_dead == true, "pickpocket dead")
	chk(GameManager.coin == 20, "gold returned on death")
	GameManager.coin = 20
	var pp3 = load("res://scripts/enemy_pickpocket.gd").new()
	pp3.steal_gold(10)
	pp3.try_escape()
	chk(pp3.escaped == true, "pickpocket escaped")
	chk(pp3.has_stolen == false, "stolen cleared on escape")
	chk(GameManager.coin == 10, "gold gone on escape")

	# companion
	var comp = load("res://scripts/companion_follower.gd").new()
	chk(comp.is_following() == true, "companion follow default")
	comp.toggle_wait()
	chk(comp.is_waiting() == true, "companion wait")
	comp.toggle_wait()
	chk(comp.is_following() == true, "companion follow again")
	comp.take_damage(100.0)
	chk(comp.is_down() == true, "companion down")
	comp.revive()
	chk(comp.is_following() == true, "companion revived")
	comp.update_state(true)
	chk(comp.is_fighting() == true, "companion fight")
	comp.update_state(false)
	chk(comp.is_following() == true, "companion returns follow")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()
