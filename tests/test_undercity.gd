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

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()