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
	chk(Prison != null, "prison autoload")
	chk(Sewers != null, "sewers autoload")
	chk(PrisonQuests != null, "prison quests autoload")
	chk(PrisonEnemies != null, "prison enemies autoload")
	chk(Turnkey != null, "turnkey autoload")
	chk(EscapeHeat != null, "escape heat autoload")

	# Prison rooms
	chk(Prison.room_count() == 6, "six prison rooms")
	chk(Prison.rooms().size() == 6, "prison room list size")
	for room_name in ["yard", "cell_block", "guard_room", "wardens_office", "laundry", "roof_walk"]:
		chk(Prison.has_room(room_name), "has prison room " + room_name)
	chk(Prison.path().size() == 6, "prison walkable path")
	chk(Prison.walkable_path().size() == 6, "prison path alias")
	chk(Prison.room_position("yard") != Vector3.ZERO, "prison room position")
	chk(Prison.fast_travel_target() != "", "prison fast travel link")
	chk(Prison.map_marker_name() != "", "prison map marker")
	chk(Prison.district() != "", "prison district name")
	chk(Prison.connects_to_noble_quarter() == true, "prison connects noble quarter")
	chk(Prison.connects_to_undercity() == true, "prison connects undercity")

	# Sewers
	chk(Sewers.tunnel_count() == 3, "three sewer tunnels")
	for tunnel_name in ["wet_tunnel", "junction", "outfall"]:
		chk(Sewers.has_tunnel(tunnel_name), "has sewer tunnel " + tunnel_name)
	chk(Sewers.linked_tunnels().size() == 3, "linked tunnels")
	chk(Sewers.path().size() == 3, "sewer path")
	chk(Sewers.fast_travel_target() != "", "sewer fast travel link")
	chk(Sewers.map_marker_name() != "", "sewer map marker")
	chk(Sewers.district() != "", "sewer district name")
	chk(Sewers.water_slow_amount() > 0.0, "water slows player")
	chk(Sewers.speed_multiplier() < 1.0, "water speed multiplier")
	chk(Sewers.grate_count() == 2, "two drain grates")
	for grate_name in ["drain_grate_a", "drain_grate_b"]:
		chk(Sewers.has_grate(grate_name), "has grate " + grate_name)
	chk(Sewers.is_grate_open("drain_grate_a") == false, "grate closed before lever")
	Sewers.pull_lever()
	chk(Sewers.lever_state() == true, "lever pulled")
	chk(Sewers.is_grate_open("drain_grate_a") == true, "grate opens after lever")
	chk(Sewers.is_grate_open("drain_grate_b") == true, "second grate opens")
	Sewers.reset_lever()

	# Prison quests
	chk(PrisonQuests.quest_count() == 8, "eight prison quests")
	chk(PrisonQuests.main_count() == 4, "four main quests")
	chk(PrisonQuests.side_count() == 4, "four side quests")
	for quest_name in ["Main: Prison visiting day", "Main: Cell with a name", "Main: Message unseen", "Main: Laundry drain escape"]:
		chk(PrisonQuests.has_quest(quest_name), "has quest " + quest_name)
		chk(PrisonQuests.is_main(quest_name), "main quest " + quest_name)
		chk(PrisonQuests.fail_step_index(quest_name) > 0, "fail step " + quest_name)
		chk(PrisonQuests.start_quest(quest_name) == true, "start quest " + quest_name)
		chk(PrisonQuests.current_step(quest_name) >= 1, "quest step " + quest_name)
		chk(PrisonQuests.fail_quest(quest_name, PrisonQuests.fail_step_index(quest_name)) == true, "fail quest step " + quest_name)
		chk(PrisonQuests.is_failed(quest_name), "quest failed " + quest_name)
		chk(PrisonQuests.end_state(quest_name) == "failed", "failed end state " + quest_name)
	PrisonQuests.reset()
	for quest_name in ["Main: Prison visiting day", "Main: Cell with a name", "Main: Message unseen", "Main: Laundry drain escape"]:
		PrisonQuests.start_quest(quest_name)
		chk(PrisonQuests.finish_quest(quest_name) == true, "finish quest " + quest_name)
		chk(PrisonQuests.end_state(quest_name) != "failed", "clear end state " + quest_name)

	# Side quests and rewards
	for quest_name in ["Side: Guard whistle", "Side: Quiet prisoner", "Side: Smuggled letter", "Side: Sewer rat ring"]:
		chk(PrisonQuests.is_side(quest_name), "side quest " + quest_name)
		chk(PrisonQuests.reward_gold(quest_name) >= 0, "reward gold " + quest_name)
		chk(PrisonQuests.reward_item(quest_name) != "", "reward item " + quest_name)
		chk(PrisonQuests.journal_entry(quest_name) != "", "journal entry " + quest_name)
	chk(PrisonQuests.reward_gold("Side: Guard whistle") == 15, "whistle gold")
	chk(PrisonQuests.reward_gold("Side: Sewer rat ring") == 20, "rat ring gold")
	chk(PrisonQuests.reward_item("Side: Guard whistle") == "whistle", "whistle item")
	chk(PrisonQuests.reward_item("Side: Sewer rat ring") == "ring", "ring item")

	# Prison enemies
	chk(PrisonEnemies.enemy_count() == 2, "two prison enemy types")
	chk(PrisonEnemies.has_enemy("prison_trustee"), "has trustee")
	chk(PrisonEnemies.has_enemy("sewer_crawler"), "has crawler")
	chk(PrisonEnemies.is_fast("prison_trustee") == true, "trustee fast")
	chk(PrisonEnemies.throws_chain("prison_trustee") == true, "trustee throws chain")
	chk(PrisonEnemies.weak_at_range("prison_trustee") == true, "trustee weak at range")
	chk(PrisonEnemies.speed("prison_trustee") > PrisonEnemies.speed("sewer_crawler"), "trustee faster")
	chk(PrisonEnemies.hides_in_water("sewer_crawler") == true, "crawler hides in water")
	chk(PrisonEnemies.hits_hard_once("sewer_crawler") == true, "crawler hits hard once")
	chk(PrisonEnemies.damage("sewer_crawler") > PrisonEnemies.damage("prison_trustee"), "crawler hits harder")
	chk(PrisonEnemies.elite_count() == 2, "two elites")
	chk(PrisonEnemies.has_elite("prison_trustee"), "trustee elite")
	chk(PrisonEnemies.has_elite("sewer_crawler"), "crawler elite")
	chk(PrisonEnemies.elite_modifier("prison_trustee") == "swift", "trustee elite modifier")
	chk(PrisonEnemies.elite_modifier("sewer_crawler") == "armoured", "crawler elite modifier")
	chk(EliteEnemies.modifiers().has(PrisonEnemies.elite_modifier("prison_trustee")), "trustee modifier known")
	chk(EliteEnemies.modifiers().has(PrisonEnemies.elite_modifier("sewer_crawler")), "crawler modifier known")

	# Turnkey
	Turnkey.reset()
	chk(Turnkey.phase_count() == 2, "turnkey phases")
	chk(Turnkey.current_phase() == 1, "turnkey phase one")
	Turnkey.take_damage(100.0)
	chk(Turnkey.current_phase() == 2, "turnkey phase two")
	chk(Turnkey.is_phase_two() == true, "turnkey phase two flag")
	chk(Turnkey.lock_door() == true, "turnkey locks door")
	chk(Turnkey.is_door_locked() == true, "door locked")
	var trustees: Array = Turnkey.summon_trustees()
	chk(trustees.size() == 2, "turnkey summons two")
	chk(Turnkey.summoned_trustees().size() == 2, "summoned trustees")
	chk(Turnkey.drop_keys() == true, "turnkey drops keys")
	chk(Turnkey.keys_are_dropped() == true, "keys dropped")
	chk(Turnkey.on_defeat().size() >= 1, "turnkey defeat rewards")

	# Escape heat
	EscapeHeat.reset()
	chk(EscapeHeat.heat_value() == 0.0, "heat starts zero")
	chk(EscapeHeat.stage() == "calm", "calm stage")
	chk(EscapeHeat.is_calm() == true, "calm flag")
	EscapeHeat.seen_in_restricted_room()
	EscapeHeat.seen_in_restricted_room()
	EscapeHeat.seen_in_restricted_room()
	chk(EscapeHeat.heat_value() > 0.0, "heat rises")
	chk(EscapeHeat.stage() == "watched" or EscapeHeat.stage() == "hunted", "heat stage changes")
	EscapeHeat.add_heat(100.0)
	chk(EscapeHeat.is_hunted() == true, "hunted stage")
	chk(EscapeHeat.stages().size() == 3, "three heat stages")
	chk(EscapeHeat.hiding_spot_count() == 2, "two hiding spots")
	for spot in ["laundry", "roof_walk"]:
		chk(EscapeHeat.has_hiding_spot(spot), "has hiding spot " + spot)
	EscapeHeat.reset()
	EscapeHeat.add_heat(80.0)
	chk(EscapeHeat.hide_in("laundry") == true, "hide in laundry")
	chk(EscapeHeat.heat_value() < 80.0, "hiding lowers heat")
	chk(EscapeHeat.hide_in("roof_walk") == true, "hide on roof walk")
	chk(EscapeHeat.hunt_timeout() == "yard", "hunted throws to yard")
	chk(EscapeHeat.heat_value() == 0.0, "heat reset after timeout")

	# Old saves still load
	var old_save = {"coin": 11, "main_quest_step": 2}
	var sf = FileAccess.open("user://save.json", FileAccess.WRITE)
	if sf:
		sf.store_string(JSON.stringify(old_save))
		sf.close()
	GameManager.reset_game()
	chk(GameManager.load_game() == true, "old save loads")
	chk(GameManager.coin == 11, "old save coin")
	chk(GameManager.main_quest_step == 2, "old save quest step")

	Sound.shutdown()
	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()
