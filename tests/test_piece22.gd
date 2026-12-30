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
	# Harbour world
	chk(HarbourWorld != null, "harbour world autoload")
	chk(HarbourWorld.get_node_or_null("Harbour") != null, "harbour built")
	var harbour = HarbourWorld.get_node_or_null("Harbour")
	chk(harbour != null and harbour.get_node_or_null("Warehouse") != null, "warehouse node")
	chk(harbour != null and harbour.get_node_or_null("Warehouse/WarehouseInside") != null, "warehouse inside")
	var crane_count := 0
	if harbour:
		for c in harbour.get_children():
			if str(c.name).begins_with("Crane"):
				crane_count += 1
	chk(crane_count == 2, "two cranes")
	chk(HarbourWorld.door_to_docks != null, "door to docks")
	chk(HarbourWorld.door_to_harbour != null, "door to harbour")
	chk(HarbourWorld.return_point != null, "return point")
	chk(HarbourWorld.map_marker != null, "map marker")
	chk(HarbourWorld.npc_node != null, "harbour npc")
	chk(HarbourWorld.quest_marker != null, "quest marker")
	chk(HarbourWorld.smuggler_spawns.size() >= 1, "smuggler spawn")
	chk(HarbourWorld.brute_spawns.size() >= 1, "brute spawn")

	# Travel both ways
	var p := Node3D.new()
	add_child(p)
	HarbourWorld.teleport_player_to_harbour(p)
	chk(p.position == HarbourWorld.HARBOUR_CENTER, "travel to harbour")
	HarbourWorld.teleport_player_to_docks(p)
	chk(p.position == HarbourWorld.DOCKS_CENTER, "travel to docks")

	# Quest wiring end to end
	GameManager.active_quests.clear()
	GameManager.completed_quests.clear()
	var main_q := "Main: Harbour quest 1"
	chk(HarbourWorld.start_quest_from_npc(main_q) == true, "start main quest")
	chk(GameManager.active_quests.has(main_q), "main quest active")
	chk(HarbourWorld.reach_marker(main_q) == true, "reach main marker")
	chk(GameManager.completed_quests.has(main_q), "main quest done")
	var side_q := "Side: Harbour side 1"
	chk(HarbourWorld.start_quest_from_npc(side_q) == true, "start side quest")
	chk(HarbourWorld.reach_marker(side_q) == true, "reach side marker")
	chk(GameManager.completed_quests.has(side_q), "side quest done")

	# Enemy spawns and cleanup
	chk(HarbourWorld.spawned_enemies.size() >= 2, "harbour enemy count")
	var kept := EnemyManager.clear_far_enemies(Vector3(10000, 0, 10000), HarbourWorld.spawned_enemies)
	chk(kept.size() == 0, "cleanup removes far enemies")
	chk(EnemyManager.can_spawn("harbour", 0) == true, "can spawn harbour")
	chk(EnemyManager.cap_for("harbour") >= 8, "harbour cap")

	# Guard chase
	chk(WantedGuard != null, "wanted guard autoload")
	Crime.reset()
	Crime.raise_wanted("harbour", 2)
	chk(WantedGuard.spawn_guard("harbour") == true, "guard spawns")
	chk(WantedGuard.guard_node != null, "guard node exists")
	p.position = Vector3(10, 0, 0)
	var before := WantedGuard.guard_node.global_position
	WantedGuard.move_guard_toward(p)
	chk(WantedGuard.guard_node.global_position != before, "guard moves")
	Crime.clear_wanted("harbour")
	WantedGuard.update("harbour")
	chk(WantedGuard.guard_node == null, "guard removed")

	# Companion gear
	var comp = load("res://scripts/companion.gd").new()
	var dmg_before: float = comp.attack_damage
	comp.apply_gear("hook")
	chk(comp.gear_item == "hook", "companion gear set")
	chk(comp.attack_damage > dmg_before, "companion gear stat applied")

	# Harbour sound hooks
	chk(Sound != null, "sound autoload")
	chk(Sound.streams.has("door_open"), "door sound exists")
	chk(Sound.streams.has("city_ambient"), "ambient sound exists")
	chk(HarbourWorld.has_method("play_ambience"), "harbour ambience method")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()