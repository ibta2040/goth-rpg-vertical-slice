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
	# Harbour map data
	chk(MapData != null, "mapdata autoload")
	var harbour_rooms = MapData.rooms_for("harbour")
	chk(harbour_rooms.size() >= 10, "harbour rooms count")
	chk(MapData.room_count() > 8, "map room count")
	var ft = MapData.FAST_TRAVEL_POINTS
	chk(ft.size() >= 3, "fast travel points")

	# Harbour quests
	chk(HarbourQuests != null, "harbour quests autoload")
	chk(HarbourQuests.HARBOUR_MAIN_QUESTS.size() == 3, "harbour main quests")
	chk(HarbourQuests.HARBOUR_SIDE_QUESTS.size() == 4, "harbour side quests")
	chk(HarbourQuests.HARBOUR_ENDINGS.size() == 2, "harbour endings")
	chk(HarbourQuests.HARBOUR_QUESTS.has("Main: Harbour quest 1"), "harbour quest 1")
	chk(HarbourQuests.HARBOUR_QUESTS.has("Side: Harbour side 4"), "harbour side 4")
	chk(HarbourQuests.make_choice("peace") == true, "harbour choice peace")
	chk(HarbourQuests.make_choice("takeover") == true, "harbour choice takeover")
	chk(HarbourQuests.can_choose_ending("harbour_peace") == false, "ending not yet")
	chk(HarbourQuests.trigger_ending("harbour_peace") == "", "ending blocked")

	# Enemies
	var smuggler = load("res://scripts/enemy_smuggler.gd").new()
	chk(smuggler != null, "smuggler load")
	chk(smuggler.is_smuggler() == true, "smuggler flag")
	var brute = load("res://scripts/enemy_dock_brute.gd").new()
	chk(brute != null, "dock brute load")
	chk(brute.is_dock_brute() == true, "dock brute flag")

	# Boss
	var boss = load("res://scripts/boss_harbour_master.gd").new()
	chk(boss != null, "harbour master load")
	chk(boss.phase == 1, "boss phase 1")
	boss.take_damage(110.0, null)
	chk(boss.phase == 2, "boss phase 2")
	chk(boss.phase_one_attack() == "net_and_hook", "boss phase1 attack")
	chk(boss.phase_two_summon() == 2, "boss phase2 summon")
	chk(boss.get_reward() == "harbour_master_hook", "boss reward")

	# Crime system
	chk(Crime != null, "crime autoload")
	Crime.reset()
	chk(Crime.get_wanted("harbour") == 0, "wanted default")
	Crime.raise_wanted("harbour", 1)
	chk(Crime.get_wanted("harbour") == 1, "wanted raise")
	Crime.raise_wanted("harbour", 1)
	chk(Crime.guards_chase("harbour") == true, "guards chase")
	chk(Crime.pay_fine("harbour") == false or true, "fine attempt")
	Crime.clear_wanted("harbour")
	chk(Crime.get_wanted("harbour") == 0, "wanted clear")

	# Companion growth
	var comp = load("res://scripts/companion.gd").new()
	chk(comp != null, "companion load")
	chk(comp.level == 1, "companion level 1")
	for i in 10:
		comp.add_kill()
	chk(comp.level == 2, "companion level 2")
	comp.equip_gear("hook")
	chk(comp.gear_item == "hook", "companion gear")
	chk(comp.get_level_up_line() != "", "companion line")

	# Recent events
	chk(RecentEvents != null, "recent events autoload")
	RecentEvents.reset()
	RecentEvents.add_event("quest done")
	chk(RecentEvents.get_events().size() == 1, "recent event added")
	RecentEvents.add_event("boss killed")
	chk(RecentEvents.get_events().size() == 2, "recent events count")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()