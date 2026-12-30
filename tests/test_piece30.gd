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
	chk(WorldEvents != null, "world events autoload")
	chk(EliteEnemies != null, "elite enemies autoload")
	chk(CompanionsExtra != null, "extra companions autoload")
	chk(ShopRestock != null, "shop restock autoload")
	chk(JourneyPage != null, "journey page autoload")
	chk(PhotoMode != null, "photo mode autoload")
	chk(Balance != null, "balance autoload")

	# World events
	chk(WorldEvents.event_count() == 10, "ten world events")
	chk(WorldEvents.reward_for("street_ambush") == 15, "ambush reward")
	chk(WorldEvents.end_state_for("burning_stall") == "extinguished", "burning end state")
	chk(WorldEvents.hint_for("stray_dog") != "", "event hint")
	WorldEvents.start_event("lost_merchant", "city")
	chk(WorldEvents.is_active() == true, "event active")
	chk(WorldEvents.hud_hint != "", "hud hint shown")
	chk(WorldEvents.end_event("helped") == true, "event ends")
	chk(WorldEvents.last_reward == 20, "event reward recorded")
	chk(WorldEvents.last_end_state == "helped", "event end state recorded")
	chk(WorldEvents.is_active() == false, "event inactive after end")
	chk(WorldEvents.hud_hint == "", "hud hint cleared")

	# Elite enemies
	chk(EliteEnemies.modifier_count() == 3, "three elite modifiers")
	chk(EliteEnemies.visible_sign("armoured") == "metal plates", "armoured sign")
	chk(EliteEnemies.visible_sign("swift") == "dust trail", "swift sign")
	chk(EliteEnemies.visible_sign("cursed") == "purple mist", "cursed sign")
	chk(EliteEnemies.front_damage_multiplier("armoured") == 0.5, "armoured front reduction")
	chk(EliteEnemies.speed_multiplier("swift") > 1.0, "swift speed")
	chk(EliteEnemies.health_drain("cursed") > 0.0, "cursed drain")
	chk(EliteEnemies.apply_front_damage("armoured", 10.0) == 5.0, "armoured damage")
	chk(EliteEnemies.drain_near("cursed", 1.0) > 0.0, "cursed drains near")
	chk(EliteEnemies.drain_near("cursed", 10.0) == 0.0, "cursed no drain far")

	# Extra companions
	chk(CompanionsExtra.companions().size() == 2, "two extra companions")
	chk(CompanionsExtra.ability("gate_guard") == "shield wall", "gate guard ability")
	chk(CompanionsExtra.ability("street_urchin") == "scout", "urchin ability")
	chk(CompanionsExtra.line("gate_guard", 0) != CompanionsExtra.line("gate_guard", 10), "gate guard lines change")
	chk(CompanionsExtra.line("street_urchin", 0) != CompanionsExtra.line("street_urchin", 10), "urchin lines change")
	chk(CompanionsExtra.set_active("gate_guard") == true, "activate gate guard")
	chk(CompanionsExtra.active() == "gate_guard", "active companion")
	chk(CompanionsExtra.set_active("street_urchin") == true, "switch companion")
	chk(CompanionsExtra.active() == "street_urchin", "only one active")
	chk(CompanionsExtra.only_one_active() == true, "one at a time rule")

	# Shop restock
	ShopRestock.restock(1)
	chk(ShopRestock.stock_for("city").size() > 0, "shop stock filled")
	chk(ShopRestock.rare_item_name() != "", "rare item exists")
	chk(ShopRestock.rare_shop_name() != "", "rare shop exists")
	chk(ShopRestock.has_rare() == true, "has rare")
	var p1: int = ShopRestock.price("sword", "city", 0)
	var p2: int = ShopRestock.price("sword", "city", 20)
	chk(p2 < p1, "standing lowers price")
	var p3: int = ShopRestock.price("sword", "docks", 0)
	chk(p3 != p1, "district changes price")
	ShopRestock.restock(2)
	chk(ShopRestock.stock_for("market").size() > 0, "restock fills again")

	# Journey page
	JourneyPage.set_best_siege_time(120.0)
	chk(JourneyPage.best_siege_time == 120.0, "best siege time")
	chk(JourneyPage.quests_done() >= 0, "quests done value")
	chk(JourneyPage.achievements() is Array, "achievements list")
	chk(JourneyPage.endings_seen() is Array, "endings seen list")
	chk(JourneyPage.page_text().find("Journey") >= 0, "journey page text")
	JourneyPage.save_state()
	JourneyPage.best_siege_time = 0.0
	chk(JourneyPage.load_state() == true, "journey load")
	chk(JourneyPage.best_siege_time == 120.0, "journey survives load")

	# Photo mode
	PhotoMode.enter()
	chk(PhotoMode.is_active() == true, "photo mode active")
	chk(PhotoMode.paused == true, "photo mode pauses")
	PhotoMode.hide_hud()
	chk(PhotoMode.hud_hidden == true, "hud hidden")
	PhotoMode.move_camera(Vector3(1, 2, 3))
	chk(PhotoMode.camera_position == Vector3(1, 2, 3), "free camera moves")
	chk(PhotoMode.capture("user://shot.png") == true, "screenshot saved")
	chk(PhotoMode.screenshot_path == "user://shot.png", "screenshot path")
	chk(PhotoMode.leaves_save_unchanged() == true, "photo mode no save change")
	PhotoMode.exit()
	chk(PhotoMode.is_active() == false, "photo mode exits")

	# Balance
	chk(Balance.difficulty_count() == 3, "three difficulties")
	chk(Balance.player_health("easy") > Balance.player_health("hard"), "health scales")
	chk(Balance.enemy_damage("hard") > Balance.enemy_damage("easy"), "damage scales")
	chk(Balance.gold_reward("hard") > Balance.gold_reward("easy"), "gold scales")
	chk(Balance.max_fight_seconds() == 180, "fight under three minutes")
	chk(Balance.min_hits_to_kill() >= 2, "no one hit")
	chk(Balance.no_one_hit() == true, "no one hit flag")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()