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
	chk(DialogueData != null, "dialogue data autoload")
	chk(DialogueRunner != null, "dialogue runner autoload")
	chk(Achievements != null, "achievements autoload")
	chk(SaveSlots != null, "save slots autoload")
	chk(Difficulty != null, "difficulty autoload")
	chk(Minimap != null, "minimap autoload")
	chk(HudPass != null, "hud pass autoload")

	# Dialogue data
	var ids: Array = DialogueData.conversation_ids()
	chk(ids.size() == 6, "six conversations")
	chk(DialogueData.get_conversation("plaza").has("choices"), "plaza choices")
	chk(DialogueData.get_conversation("plaza").choices.size() == 3, "plaza three choices")
	chk(DialogueData.get_conversation("docks").choices.size() == 2, "docks two choices")
	chk(DialogueData.get_conversation("market").choices.size() == 2, "market two choices")
	chk(DialogueData.get_conversation("noble").choices.size() == 2, "noble two choices")
	chk(DialogueData.get_conversation("canteen").choices.size() == 2, "canteen two choices")
	chk(DialogueData.get_conversation("undercity").choices.size() == 2, "undercity two choices")

	# Dialogue effects
	GameManager.reputation["Vane"] = 0
	Reputation.add_score("city_plaza", -Reputation.get_score("city_plaza"))
	DialogueRunner.apply("plaza", 0)
	chk(Reputation.get_score("city_plaza") == 5, "plaza help reputation")
	DialogueRunner.apply("plaza", 2)
	chk(GameManager.inventory.has("coin_pouch"), "plaza bribe item")
	DialogueRunner.apply("docks", 0)
	chk(Reputation.get_score("docks") == 5, "docks help reputation")
	DialogueRunner.apply("market", 0)
	chk(Reputation.get_score("market_temple") == 2, "market buy reputation")
	chk(GameManager.inventory.has("spice"), "market buy item")
	DialogueRunner.apply("noble", 0)
	chk(Reputation.get_score("noble_quarter") == 5, "noble agree reputation")
	DialogueRunner.apply("canteen", 0)
	chk(GameManager.reputation["Vane"] == 3, "canteen listen reputation")
	DialogueRunner.apply("undercity", 0)
	chk(Reputation.get_score("undercity") == 5, "undercity free reputation")
	chk(GameManager.inventory.has("key"), "undercity free item")
	chk(DialogueRunner.choice_count("plaza") == 3, "choice count")

	# Achievements
	Achievements.unlocked = []
	Achievements.popup_queue = []
	chk(Achievements.unlock("first_quest") == true, "unlock first")
	chk(Achievements.unlock("first_quest") == false, "unlock once only")
	chk(Achievements.is_unlocked("first_quest"), "is unlocked")
	chk(Achievements.pop_popup() != "", "popup once")
	chk(Achievements.pop_popup() == "", "popup consumed")
	GameManager.completed_quests = ["q1"]
	StatsScreen.fish_caught = 10
	StatsScreen.card_wins = 5
	StatsScreen.sieges_won = 1
	GameManager.wanted_level = 0
	GameManager.coin = 200
	GameManager.level = 2
	GameManager.inventory["harbour_chest"] = 1
	MissingLedger.start_quest()
	for p in ["market", "docks", "alley"]:
		MissingLedger.find_page(p)
	MissingLedger.advance_to_part2()
	MissingLedger.name_thief("clerk")
	MissingLedger.resolve_boss("win")
	Achievements.check()
	chk(Achievements.is_unlocked("ten_fish"), "ten fish unlock")
	chk(Achievements.is_unlocked("five_cards"), "five cards unlock")
	chk(Achievements.is_unlocked("siege_win"), "siege win unlock")
	chk(Achievements.is_unlocked("ledger_chain"), "ledger unlock")
	chk(Achievements.is_unlocked("level_up"), "level up unlock")
	chk(Achievements.is_unlocked("gold_hoard"), "gold hoard unlock")
	chk(Achievements.journal_page().find("Achievements:") == 0, "journal page")
	chk(Achievements.ACHIEVEMENTS.size() == 12, "twelve achievements")

	# Save slots
	GameManager.reset_game()
	GameManager.coin = 123
	GameManager.level = 3
	var saved: bool = SaveSlots.save(1, "city_plaza")
	chk(saved == true, "save slot 1")
	chk(SaveSlots.exists(1) == true, "slot exists")
	var info: Dictionary = SaveSlots.info(1)
	chk(info.has("time"), "slot time")
	chk(info.has("district"), "slot district")
	chk(info.get("district", "") == "city_plaza", "slot district value")
	chk(info.get("gold", -1) == 123, "slot gold")
	GameManager.coin = 0
	var loaded: bool = SaveSlots.load(1)
	chk(loaded == true, "load slot 1")
	chk(GameManager.coin == 123, "load restores coin")
	chk(GameManager.level == 3, "load restores level")
	chk(SaveSlots.load(99) == false, "bad slot no crash")
	chk(SaveSlots.info(99).is_empty(), "bad slot info empty")
	# corrupt slot
	var f = FileAccess.open("user://save_slot_2.json", FileAccess.WRITE)
	if f:
		f.store_string("{bad")
		f.close()
	chk(SaveSlots.load(2) == false, "corrupt slot no crash")

	# Difficulty
	chk(Difficulty.set_difficulty("Easy") == true, "set easy")
	chk(Difficulty.enemy_health_multiplier() == 0.8, "easy health")
	chk(Difficulty.enemy_damage_multiplier() == 0.8, "easy damage")
	chk(Difficulty.fine_multiplier() == 0.8, "easy fine")
	chk(Difficulty.reward_multiplier() == 1.2, "easy reward")
	chk(Difficulty.set_difficulty("Normal") == true, "set normal")
	chk(Difficulty.enemy_health_multiplier() == 1.0, "normal health")
	chk(Difficulty.set_difficulty("Hard") == true, "set hard")
	chk(Difficulty.enemy_health_multiplier() == 1.3, "hard health")
	chk(Difficulty.enemy_damage_multiplier() == 1.3, "hard damage")
	chk(Difficulty.fine_multiplier() == 1.2, "hard fine")
	chk(Difficulty.reward_multiplier() == 0.9, "hard reward")
	chk(Difficulty.set_difficulty("Nope") == false, "bad difficulty")
	chk(GameManager.difficulty == "Hard", "difficulty saved")

	# Minimap
	Minimap.set_enabled(true)
	var m: Dictionary = Minimap.markers(Vector2(0, 0), Vector2(10, 0), [Vector2(3, 0), Vector2(8, 0)], [Vector2(5, 0)])
	chk(m.get("enabled", false) == true, "minimap enabled")
	chk(m.get("player", Vector2(-1, -1)) == Vector2(0, 0), "minimap player")
	chk(m.get("quest", Vector2(-1, -1)) == Vector2(10, 0), "minimap quest")
	chk(m.get("shop", Vector2(-1, -1)) == Vector2(3, 0), "minimap nearest shop")
	chk(m.get("guard", Vector2(-1, -1)) == Vector2(5, 0), "minimap nearest guard")
	Minimap.toggle()
	chk(Minimap.enabled == false, "minimap toggle")
	chk(Minimap.markers(Vector2(0, 0), Vector2(0, 0), [], []).get("enabled", true) == false, "minimap off")

	# HUD
	HudPass.set_hidden(false)
	HudPass.update(7, 80.5, 2, "Find page")
	chk(HudPass.is_visible() == true, "hud visible")
	chk(HudPass.hud_text().find("Gold: 7") >= 0, "hud gold")
	chk(HudPass.hud_text().find("Wanted: **") >= 0, "hud wanted")
	chk(HudPass.hud_text().find("Quest: Find page") >= 0, "hud quest hint")
	HudPass.toggle()
	chk(HudPass.hidden == true, "hud hide")
	chk(HudPass.hud_text() == "", "hud hidden text")
	HudPass.set_hidden(false)
	chk(HudPass.is_visible() == true, "hud show")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()