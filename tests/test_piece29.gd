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
	chk(PalaceDistrict != null, "palace district autoload")
	chk(PalaceQuests != null, "palace quests autoload")
	chk(PalaceEnemies != null, "palace enemies autoload")
	chk(RegentBoss != null, "regent boss autoload")
	chk(Endgame != null, "endgame autoload")
	chk(NewGamePlus != null, "new game plus autoload")
	chk(Accessibility != null, "accessibility autoload")

	# District
	chk(PalaceDistrict.district_name() == "Palace", "district name")
	chk(PalaceDistrict.building_count() == 10, "ten buildings")
	chk(PalaceDistrict.has_building("Gate House"), "gate house exists")
	chk(PalaceDistrict.has_building("Throne Room"), "throne room exists")
	chk(PalaceDistrict.has_building("Stable"), "stable exists")
	chk(PalaceDistrict.fast_travel_link() != "", "fast travel link")
	chk(PalaceDistrict.map_marker() != Vector2.ZERO, "map marker")
	chk(PalaceDistrict.has_path(), "walkable path")
	chk(PalaceDistrict.path().size() >= 2, "path has steps")
	chk(str(PalaceDistrict.path()[0]) == "gate_house", "path starts at gate")
	chk(str(PalaceDistrict.path()[PalaceDistrict.path().size() - 1]) == "throne_room", "path ends at throne")
	chk(PalaceDistrict.has_fast_travel(), "has fast travel")
	chk(PalaceDistrict.has_map_marker(), "has map marker")

	# Quests
	chk(PalaceQuests.quests().size() == 4, "four palace quests")
	chk(PalaceQuests.quest_count() == 4, "quest count")
	var q: Dictionary = PalaceQuests.find("palace_invitation")
	chk(q.has("objective"), "quest objective")
	chk(q.has("marker"), "quest marker")
	chk(q.has("reward"), "quest reward")
	chk(PalaceQuests.marker("palace_invitation") != "", "marker value")
	chk(PalaceQuests.objective("palace_invitation") != "", "objective value")
	chk(PalaceQuests.reward("palace_invitation") == 30, "reward value")
	chk(PalaceQuests.start("palace_invitation") == true, "start quest")
	chk(PalaceQuests.finish("palace_invitation") == true, "finish quest")
	chk(PalaceQuests.finish("palace_invitation") == false, "finish once")
	chk(PalaceQuests.is_finished("palace_invitation"), "quest finished")
	chk(PalaceQuests.journal_text().find("Palace main:") >= 0, "journal text")
	var before_coin: int = GameManager.coin
	PalaceQuests.finish("palace_poisoner")
	chk(GameManager.coin == before_coin + 40, "quest reward paid")

	# Enemies
	chk(PalaceEnemies.enemy_types().size() == 2, "two enemy types")
	chk(PalaceEnemies.special_move("palace_guard") == "shield bash", "guard special")
	chk(PalaceEnemies.warning("palace_guard") == "raises shield", "guard warning")
	chk(PalaceEnemies.special_move("court_spy") == "backstab", "spy special")
	chk(PalaceEnemies.warning("court_spy") == "whispers", "spy warning")
	chk(PalaceEnemies.guard_blocks(0.0) == true, "guard blocks front")
	chk(PalaceEnemies.guard_blocks(180.0) == false, "guard open from behind")
	chk(PalaceEnemies.guard_vulnerable(90.0) == true, "guard vulnerable side")
	chk(PalaceEnemies.spy_hidden(10.0) == true, "spy hidden far")
	chk(PalaceEnemies.spy_revealed(2.0) == true, "spy revealed close")
	chk(PalaceEnemies.spy_strike() > 0, "spy strikes once")
	chk(PalaceEnemies.spy_strike() == 0, "spy does not strike twice")
	chk(PalaceEnemies.spy_runs() == true, "spy runs after strike")
	PalaceEnemies.spy_reset()

	# Regent boss
	RegentBoss.start_fight()
	chk(RegentBoss.health == 250.0, "regent health")
	chk(RegentBoss.phase == 1, "regent phase1")
	chk(RegentBoss.current_warning() == "blade sweep", "phase1 warning")
	RegentBoss.take_damage(60.0)
	chk(RegentBoss.phase == 2, "regent phase2")
	chk(RegentBoss.current_warning() == "throne charge", "phase2 warning")
	RegentBoss.take_damage(60.0)
	chk(RegentBoss.phase == 3, "regent phase3")
	chk(RegentBoss.current_warning() == "guard summons", "phase3 warning")
	RegentBoss.take_damage(60.0)
	chk(RegentBoss.phase == 4, "regent phase4")
	chk(RegentBoss.current_warning() == "poison mist", "phase4 warning")
	RegentBoss.take_damage(60.0)
	chk(RegentBoss.phase == 5, "regent phase5")
	chk(RegentBoss.current_warning() == "final decree", "phase5 warning")
	chk(RegentBoss.ally_help("counting_house") == true, "ally helps")
	chk(RegentBoss.ally_helped == true, "ally helped flag")
	chk(RegentBoss.resolve("win") == "win", "regent win")
	chk(RegentBoss.resolve("loss") == "loss", "regent loss")
	chk(RegentBoss.resolve("draw") == "draw", "regent draw")

	# Endgame
	Endgame.trigger("good ending")
	chk(Endgame.closing_screen == true, "closing screen")
	chk(Endgame.credits.size() > 0, "credits page")
	chk(Endgame.ending_saved == true, "ending saved")
	Endgame.continue_game()
	chk(Endgame.continue_open_world == true, "continue open world")
	chk(Endgame.can_continue == true, "can continue")
	Endgame.save_state()
	Endgame.closing_screen = false
	chk(Endgame.load_state() == true, "endgame load")
	chk(Endgame.closing_screen == true, "closing survives load")

	# New game plus
	NewGamePlus.start("good ending", ["sword", "boots"], "veteran")
	chk(NewGamePlus.active == true, "ng plus active")
	chk(NewGamePlus.kept_gear.size() == 2, "ng plus gear")
	chk(NewGamePlus.kept_perk == "veteran", "ng plus perk")
	chk(NewGamePlus.enemy_multiplier > 1.0, "ng plus stronger enemies")
	chk(NewGamePlus.save_slot != "default", "ng plus own save slot")
	chk(NewGamePlus.save_slot == "ngplus", "ng plus slot name")
	NewGamePlus.save_state()
	NewGamePlus.active = false
	chk(NewGamePlus.load_state() == true, "ng plus load")
	chk(NewGamePlus.active == true, "ng plus survives load")

	# Accessibility
	Accessibility.set_text_size(0)
	chk(Accessibility.text_size == 0, "text size small")
	Accessibility.set_text_size(2)
	chk(Accessibility.text_size == 2, "text size large")
	chk(Accessibility.text_sizes() == 3, "three text sizes")
	Accessibility.set_star_pattern(true)
	chk(Accessibility.star_pattern == true, "star pattern on")
	chk(Accessibility.wanted_star_pattern == true, "wanted star pattern on")
	Accessibility.set_hold_to_act(true)
	chk(Accessibility.hold_to_act == true, "hold to act on")
	chk(Accessibility.hold_key == true, "hold key on")
	Accessibility.save_state()
	Accessibility.text_size = 1
	Accessibility.star_pattern = false
	Accessibility.hold_to_act = false
	chk(Accessibility.load_state() == true, "accessibility load")
	chk(Accessibility.text_size == 2, "text size survives load")
	chk(Accessibility.star_pattern == true, "star pattern survives load")
	chk(Accessibility.hold_to_act == true, "hold to act survives load")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()