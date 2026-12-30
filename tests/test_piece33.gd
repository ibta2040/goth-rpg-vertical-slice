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
	chk(KilnWorld != null, "kiln world autoload")
	chk(Kiln != null, "kiln alias")
	chk(KilnQuests != null, "kiln quests autoload")
	chk(KilnEnemies != null, "kiln enemies autoload")
	chk(KilnmasterVul != null, "kilnmaster autoload")
	chk(CraftingTier3 != null, "crafting tier 3 autoload")
	chk(BurnStatus != null, "burn status autoload")
	chk(Burn != null, "burn alias")

	# Kiln world rooms
	chk(KilnWorld.room_count() == 5, "five kiln rooms")
	chk(KilnWorld.rooms().size() == 5, "kiln room list size")
	for room_name in ["ash_yard", "mould_room", "firing_floor", "coal_store", "overseer_office"]:
		chk(KilnWorld.has_room(room_name), "has kiln room " + room_name)
	chk(KilnWorld.path().size() == 5, "kiln walkable path")
	chk(KilnWorld.walkable_path().size() == 5, "kiln path alias")
	for room_name in ["ash_yard", "mould_room", "firing_floor", "coal_store", "overseer_office"]:
		chk(KilnWorld.room_position(room_name) != Vector3.ZERO, "kiln room position " + room_name)
	chk(KilnWorld.fast_travel_target() != "", "kiln fast travel link")
	chk(KilnWorld.map_marker_name() != "", "kiln map marker")
	chk(KilnWorld.district() != "", "kiln district name")
	chk(KilnWorld.connects_to_plaza() == true, "kiln connects plaza")
	chk(KilnWorld.connects_to_city() == true, "kiln connects city")

	# Kiln quests
	chk(KilnQuests.quest_count() == 7, "seven kiln quests")
	chk(KilnQuests.main_count() == 4, "four kiln main quests")
	chk(KilnQuests.side_count() == 3, "three kiln side quests")
	for quest_name in ["Main: Fire in the kiln", "Main: Mould and metal", "Main: Coal run", "Main: Kilnmaster's choice"]:
		chk(KilnQuests.has_quest(quest_name), "has quest " + quest_name)
		chk(KilnQuests.is_main(quest_name), "main quest " + quest_name)
		chk(KilnQuests.fail_step_index(quest_name) > 0, "fail step " + quest_name)
		chk(KilnQuests.start_quest(quest_name) == true, "start quest " + quest_name)
		chk(KilnQuests.current_step(quest_name) >= 1, "quest step " + quest_name)
		chk(KilnQuests.fail_quest(quest_name, KilnQuests.fail_step_index(quest_name)) == true, "fail quest step " + quest_name)
		chk(KilnQuests.is_failed(quest_name), "quest failed " + quest_name)
		chk(KilnQuests.end_state(quest_name) == "failed", "failed end state " + quest_name)
	KilnQuests.reset()
	for quest_name in ["Main: Fire in the kiln", "Main: Mould and metal", "Main: Coal run", "Main: Kilnmaster's choice"]:
		KilnQuests.start_quest(quest_name)
		chk(KilnQuests.finish_quest(quest_name) == true, "finish quest " + quest_name)
		chk(KilnQuests.end_state(quest_name) != "failed", "clear end state " + quest_name)

	for quest_name in ["Side: Ash hound hunt", "Side: Coal delivery", "Side: Overseer's ledger"]:
		chk(KilnQuests.is_side(quest_name), "side quest " + quest_name)
		chk(KilnQuests.reward_gold(quest_name) >= 0, "reward gold " + quest_name)
		chk(KilnQuests.reward_item(quest_name) != "", "reward item " + quest_name)
		chk(KilnQuests.journal_entry(quest_name) != "", "journal entry " + quest_name)
	chk(KilnQuests.reward_gold("Side: Ash hound hunt") == 12, "hound hunt gold")
	chk(KilnQuests.reward_item("Side: Coal delivery") == "coal", "coal delivery item")

	# Choice quest
	chk(KilnQuests.is_choice_quest("Main: Kilnmaster's choice"), "choice quest flag")
	chk(KilnQuests.make_choice("spare") == true, "make spare choice")
	chk(KilnQuests.choice_outcome() == "spare", "spare outcome")
	KilnQuests.reset()
	chk(KilnQuests.make_choice("slay") == true, "make slay choice")
	chk(KilnQuests.choice_outcome() == "slay", "slay outcome")
	chk(KilnQuests.two_outcomes().size() == 2, "two outcomes")

	# Kiln enemies
	chk(KilnEnemies.enemy_count() == 2, "two kiln enemy types")
	chk(KilnEnemies.has_enemy("ash_hound"), "has ash hound")
	chk(KilnEnemies.has_enemy("kiln_smith"), "has kiln smith")
	chk(KilnEnemies.is_fast("ash_hound") == true, "ash hound fast")
	chk(KilnEnemies.lunges("ash_hound") == true, "ash hound lunges")
	chk(KilnEnemies.heavy("kiln_smith") == true, "kiln smith heavy")
	chk(KilnEnemies.speed("ash_hound") > KilnEnemies.speed("kiln_smith"), "hound faster than smith")
	chk(KilnEnemies.damage("kiln_smith") > 0.0, "smith damage")
	chk(KilnEnemies.lunge_damage("ash_hound") > KilnEnemies.damage("ash_hound"), "lunge hits harder")
	chk(KilnEnemies.hammer_damage("kiln_smith") > KilnEnemies.damage("kiln_smith"), "hammer hits harder")
	chk(KilnEnemies.elite_count() == 2, "two kiln elites")
	chk(KilnEnemies.has_elite("ash_hound"), "hound elite")
	chk(KilnEnemies.has_elite("kiln_smith"), "smith elite")
	chk(KilnEnemies.elite_modifier("ash_hound") == "swift", "hound elite modifier")
	chk(KilnEnemies.elite_modifier("kiln_smith") == "armoured", "smith elite modifier")
	chk(EliteEnemies.modifiers().has(KilnEnemies.elite_modifier("ash_hound")), "hound modifier known")
	chk(EliteEnemies.modifiers().has(KilnEnemies.elite_modifier("kiln_smith")), "smith modifier known")

	# Kilnmaster Vul
	KilnmasterVul.reset()
	chk(KilnmasterVul.phase_count() == 3, "vul phases")
	chk(KilnmasterVul.current_phase() == 1, "vul phase one")
	KilnmasterVul.take_damage(110.0)
	chk(KilnmasterVul.current_phase() == 2, "vul phase two")
	chk(KilnmasterVul.is_phase_two() == true, "vul phase two flag")
	chk(KilnmasterVul.coal_burst() > 0.0, "vul coal burst")
	chk(KilnmasterVul.has_burning_patch() == true, "vul burning patch")
	KilnmasterVul.take_damage(110.0)
	chk(KilnmasterVul.current_phase() == 3, "vul phase three")
	chk(KilnmasterVul.is_phase_three() == true, "vul phase three flag")
	var hounds: Array = KilnmasterVul.summon_ash_hounds()
	chk(hounds.size() == 2, "vul summons two hounds")
	chk(KilnmasterVul.summoned_count() == 2, "vul summoned count")
	chk(KilnmasterVul.unique_drop_item() != "", "vul unique drop")
	chk(KilnmasterVul.on_defeat().size() >= 1, "vul defeat rewards")
	chk(KilnmasterVul.on_defeat().has(KilnmasterVul.unique_drop_item()), "vul drop in rewards")

	# Crafting tier 3
	chk(CraftingTier3.recipe_count() == 3, "three tier3 recipes")
	for r in ["kiln_blade", "ash_armor", "firing_tool"]:
		chk(CraftingTier3.has_recipe(r), "has recipe " + r)
	chk(CraftingTier3.needs_coal("kiln_blade"), "blade needs coal")
	chk(CraftingTier3.needs_coal("ash_armor"), "armor needs coal")
	chk(CraftingTier3.needs_coal("firing_tool"), "tool needs coal")
	chk(CraftingTier3.coal_recipes().size() == 3, "all coal recipes")
	chk(CraftingTier3.vendor_stock().size() >= 3, "vendor stock")
	chk(CraftingTier3.vendor_items() == CraftingTier3.vendor_stock(), "vendor alias")
	chk(CraftingTier3.kiln_vendor_stock().size() >= 3, "kiln vendor stock")

	# Burn status
	chk(BurnStatus.burn_value() == 0.0, "burn starts zero")
	chk(BurnStatus.is_burning() == false, "not burning start")
	BurnStatus.apply_burn(40.0)
	chk(BurnStatus.burn_value() > 0.0, "burn rises")
	chk(BurnStatus.is_burning() == true, "burning flag")
	chk(BurnStatus.tick(1.0) >= 0.0, "burn tick")
	chk(BurnStatus.clear_by_water() == true, "clear by water")
	chk(BurnStatus.burn_value() == 0.0, "burn cleared by water")
	BurnStatus.apply_burn(30.0)
	chk(BurnStatus.roll_in_ash_yard() == true, "roll in ash yard")
	chk(BurnStatus.burn_value() == 0.0, "burn cleared by rolling")
	BurnStatus.reset()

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