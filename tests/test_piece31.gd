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
	chk(OldMine != null, "old mine autoload")
	chk(MineTraps != null, "mine traps autoload")
	chk(MineForeman != null, "mine foreman autoload")
	chk(LootTables != null, "loot tables autoload")
	chk(ControllerSupport != null, "controller support autoload")
	chk(MineStrings != null, "mine strings autoload")
	chk(ProjectilePool != null, "projectile pool autoload")
	chk(EnemyCap != null, "enemy cap autoload")

	# Old Mine
	chk(OldMine.room_count() == 6, "six mine rooms")
	chk(OldMine.rooms().size() == 6, "room list size")
	for room_name in ["entrance", "tunnel", "lift_room", "flooded_shaft", "hoard_room", "foremans_hall"]:
		chk(OldMine.has_room(room_name), "has room " + room_name)
	chk(OldMine.path().size() == 6, "walkable path")
	chk(OldMine.walkable_path().size() == 6, "path alias")
	chk(OldMine.room_position("entrance") != Vector3.ZERO, "room position")
	chk(OldMine.fast_travel_target() != "", "fast travel link")
	chk(OldMine.map_marker_name() != "", "map marker")
	chk(OldMine.connect_to_undercity() == true, "connects to undercity")

	# Mine traps
	chk(MineTraps.trap_count() == 3, "three mine traps")
	for trap_name in ["spike_floor", "falling_rock", "gas_vent"]:
		chk(MineTraps.has_trap(trap_name), "has trap " + trap_name)
		chk(MineTraps.warning(trap_name) != "", "trap warning " + trap_name)
		chk(MineTraps.damage(trap_name) > 0.0, "trap damage " + trap_name)
		chk(MineTraps.can_disarm(trap_name), "trap can disarm " + trap_name)
		chk(MineTraps.disarm(trap_name, 0.1) == false, "short hold fails " + trap_name)
		chk(MineTraps.disarm(trap_name, 2.0) == true, "hold disarms " + trap_name)
		chk(MineTraps.is_disarmed(trap_name), "trap disarmed " + trap_name)

	# Mine Foreman
	MineForeman.reset()
	chk(MineForeman.phase_count() == 2, "foreman phases")
	chk(MineForeman.current_phase() == 1, "foreman phase one")
	MineForeman.take_damage(60.0)
	chk(MineForeman.current_phase() == 2, "foreman phase two")
	chk(MineForeman.is_phase_two() == true, "foreman phase two flag")
	chk(MineForeman.summon_count() == 2, "foreman summons two")
	var summons: Array = MineForeman.summon_miners()
	chk(summons.size() == 2, "summon list size")
	chk(MineForeman.summoned_miners().size() == 2, "summoned miners")

	# Loot tables
	chk(LootTables.rarities().has("common"), "common rarity")
	chk(LootTables.rarities().has("fine"), "fine rarity")
	chk(LootTables.rarities().has("rare"), "rare rarity")
	chk(LootTables.rarity("iron_ore") == "common", "iron ore common")
	chk(LootTables.rarity("gold_nugget") == "rare", "gold nugget rare")
	chk(LootTables.drop_chance("miner") > 0.0, "miner drop chance")
	chk(LootTables.drop_chance("bat") > 0.0, "bat drop chance")
	chk(LootTables.drop_chance("foreman") >= 1.0, "foreman drop chance")
	var chest_one: Array = LootTables.chest_for_day(1)
	var chest_two: Array = LootTables.chest_for_day(2)
	chk(chest_one.size() > 0, "daily chest contents")
	chk(chest_two.size() > 0, "second day chest")
	chk(str(chest_one) != str(chest_two), "chest rerolls by day")

	# Controller support
	chk(ControllerSupport.action_count() >= 10, "controller actions")
	chk(ControllerSupport.gamepad_button("jump") != "", "gamepad button")
	chk(ControllerSupport.button_hint("jump", true) != ControllerSupport.button_hint("jump", false), "button hints switch")
	ControllerSupport.set_using_gamepad(true)
	chk(ControllerSupport.using_gamepad() == true, "using gamepad")
	chk(ControllerSupport.hints(true) is Dictionary, "controller hints dictionary")
	chk(ControllerSupport.hints(true).size() == ControllerSupport.action_count(), "hint count")

	# Mine strings
	chk(MineStrings.string_count() >= 10, "mine strings count")
	chk(MineStrings.has("room_entrance"), "mine string key")
	chk(MineStrings.value("room_entrance") != "room_entrance", "mine string value")

	# Projectile pool
	var projectile: Dictionary = ProjectilePool.acquire()
	chk(projectile != null, "acquire projectile")
	ProjectilePool.release(projectile)
	var projectile_two: Dictionary = ProjectilePool.acquire()
	chk(ProjectilePool.reused_count() >= 1, "projectile reused")
	chk(ProjectilePool.created_count() >= 1, "projectile created")
	chk(ProjectilePool.pool_size() >= 0, "projectile pool size")

	# Enemy cap
	chk(EnemyCap.max_active() > 0, "enemy cap max")
	chk(EnemyCap.can_spawn("city_plaza", 0) == true, "can spawn at zero")
	chk(EnemyCap.can_spawn("city_plaza", 100) == false, "cap blocks spawn")
	var capped: Array = EnemyCap.cap_active([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14])
	chk(capped.size() <= EnemyCap.max_active(), "active enemies capped")

	# Strings check: new source files should not hold raw display strings.
	var new_files: Array = [
		"res://scripts/old_mine.gd",
		"res://scripts/mine_traps.gd",
		"res://scripts/mine_foreman.gd",
		"res://scripts/loot_tables.gd",
		"res://scripts/controller_support.gd",
		"res://scripts/projectile_pool.gd",
		"res://scripts/enemy_cap.gd",
	]
	for file_path in new_files:
		var f = FileAccess.open(file_path, FileAccess.READ)
		if f == null:
			chk(false, "open " + file_path)
			continue
		var text: String = f.get_as_text()
		f.close()
		var has_raw: bool = false
		for line in text.split("\n"):
			var in_string: bool = false
			var current: String = ""
			for ch in line:
				if ch == "\"":
					if in_string:
						if current.find(" ") >= 0:
							has_raw = true
						current = ""
						in_string = false
					else:
						in_string = true
						current = ""
				elif in_string:
					current += ch
		chk(not has_raw, "no raw display string in " + file_path)

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()
