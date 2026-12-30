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
	chk(TavernCardGame != null, "tavern autoload")
	chk(Fishing != null, "fishing autoload")
	chk(Cooking != null, "cooking autoload")
	chk(CourierBoard != null, "courier autoload")
	chk(CraftingTier2 != null, "crafting autoload")
	chk(StatsScreen != null, "stats autoload")

	# Card rule
	chk(TavernCardGame.winner([10, 2, 3, 4, 5], [9, 2, 3, 4, 5]) == 1, "card high card win")
	chk(TavernCardGame.winner([2, 2, 3, 4, 5], [10, 11, 12, 13, 14]) == 1, "card pair beats high")
	chk(TavernCardGame.winner([5, 5, 3, 4, 2], [6, 6, 3, 4, 2]) == -1, "card higher pair wins")
	chk(TavernCardGame.winner([7, 7, 5, 4, 3], [7, 7, 5, 4, 3]) == 0, "card tie")
	chk(TavernCardGame.opponent_count() == 3, "three opponents")
	chk(TavernCardGame.opponent_bet(0) == 5, "rook bet")
	chk(TavernCardGame.opponent_bet(1) == 10, "mara bet")
	chk(TavernCardGame.opponent_bet(2) == 20, "vane bet")
	var hand: Array = TavernCardGame.deal_hand(7)
	chk(hand.size() == 5, "deal hand size")
	GameManager.coin = 100
	StatsScreen.reset_stats()
	var res: Dictionary = TavernCardGame.play_round(0, [8, 8, 2, 3, 4], [5, 6, 7, 9, 10])
	chk(res.get("result", "") == "win", "card win result")
	chk(res.get("gold_delta", 0) == 5, "card win gold")
	chk(GameManager.coin == 105, "card win coin")
	chk(StatsScreen.get_stats().get("card_wins", 0) == 1, "card win stat")
	GameManager.coin = 100
	var res2: Dictionary = TavernCardGame.play_round(2, [2, 3, 4, 5, 6], [9, 9, 2, 3, 4])
	chk(res2.get("result", "") == "loss", "card loss result")
	chk(res2.get("gold_delta", 0) == -20, "card loss gold")
	chk(GameManager.coin == 80, "card loss coin")

	# Fishing
	Fishing.clear_log()
	Fishing.start_fish()
	chk(Fishing.active == true, "fishing starts")
	Fishing.set_hook_position(0.5)
	chk(Fishing.press() == 0, "fishing catch")
	chk(Fishing.fish_count() == 1, "catch log size")
	chk(Fishing.catch_log.has("mackerel"), "catch log name")
	Fishing.start_fish()
	Fishing.set_hook_position(0.1)
	chk(Fishing.press() == -1, "fishing miss")
	chk(Fishing.escaped_count == 1, "fish escapes")
	chk(Fishing.FISH_TYPES.size() == 4, "four fish types")
	chk(str(Fishing.FISH_TYPES[3].get("rarity", "")) == "legendary", "fish rarity")

	# Cooking
	Fishing.clear_log()
	Fishing.catch_log = ["mackerel", "mackerel", "salmon", "salmon"]
	chk(Cooking.can_cook("grilled_fish") == true, "cook grilled available")
	chk(Cooking.heal_for("grilled_fish") == 20, "grilled heal")
	chk(Cooking.heal_for("grilled_fish") > Cooking.raw_heal("mackerel"), "cooked heals more")
	chk(Cooking.sale_price("grilled_fish") == 12, "grilled sale price")
	chk(Cooking.can_cook("fish_stew") == true, "cook stew available")
	chk(Cooking.heal_for("fish_stew") == 45, "stew heal")
	chk(Cooking.sale_price("fish_stew") == 40, "stew sale price")
	var heal: int = Cooking.cook("grilled_fish")
	chk(heal == 20, "cook returns heal")
	chk(Fishing.fish_count() == 3, "cook consumes fish")

	# Courier
	CourierBoard.refill()
	var jobs: Array = CourierBoard.get_jobs()
	chk(jobs.size() == 3, "courier three jobs")
	chk(CourierBoard.accept("courier_docks") == true, "courier accept")
	GameManager.coin = 100
	chk(CourierBoard.deliver("courier_docks", "docks") == true, "courier deliver")
	chk(GameManager.coin == 115, "courier pay")
	CourierBoard.refill()
	CourierBoard.accept("courier_harbour")
	CourierBoard.tick(1000.0)
	var job_status: String = "open"
	for j in CourierBoard.get_jobs():
		if str(j.get("id", "")) == "courier_harbour":
			job_status = str(j.get("status", ""))
	chk(job_status == "failed", "courier fail")
	CourierBoard.current_day = 1
	CourierBoard.last_refill_day = 1
	CourierBoard.advance_day()
	chk(CourierBoard.get_jobs().size() == 3, "courier refill")

	# Crafting tier 2
	GameManager.inventory = {"iron_ore": 3, "crystal": 1}
	chk(CraftingTier2.can_craft("harbour_chest") == true, "craft harbour available")
	GameManager.armor_bonus = 0
	chk(CraftingTier2.craft("harbour_chest") == true, "craft harbour")
	chk(GameManager.inventory.get("harbour_chest", 0) == 1, "craft gear added")
	chk(GameManager.inventory.get("iron_ore", 0) == 0, "craft consumes ore")
	chk(GameManager.armor_bonus == 8, "chest stat")
	GameManager.inventory = {"iron_ore": 2, "crystal": 2, "mackerel": 2, "herb": 1, "wood": 2}
	chk(CraftingTier2.can_craft("undercity_blade") == true, "craft blade available")
	chk(CraftingTier2.can_craft("fisherman_cloak") == true, "craft cloak available")
	chk(CraftingTier2.can_craft("courier_boots") == true, "craft boots available")
	chk(CraftingTier2.recipe_count() == 4, "four recipes")

	# Stats screen
	StatsScreen.reset_stats()
	StatsScreen.record_kill()
	StatsScreen.record_kill()
	StatsScreen.record_quest_done()
	StatsScreen.record_gold_earned(25)
	StatsScreen.record_fish_caught()
	StatsScreen.record_card_win()
	StatsScreen.record_siege_won()
	StatsScreen.add_play_time(12.5)
	chk(StatsScreen.get_stats().get("kills", 0) == 2, "stats kills")
	chk(StatsScreen.get_stats().get("quests_done", 0) == 1, "stats quests")
	chk(StatsScreen.get_stats().get("gold_earned", 0) == 25, "stats gold")
	chk(StatsScreen.get_stats().get("fish_caught", 0) == 1, "stats fish")
	chk(StatsScreen.get_stats().get("card_wins", 0) == 1, "stats cards")
	chk(StatsScreen.get_stats().get("sieges_won", 0) == 1, "stats sieges")
	chk(StatsScreen.get_stats().get("play_time", 0.0) == 12.5, "stats time")
	StatsScreen.save_stats()
	StatsScreen.kills = 0
	StatsScreen.quests_done = 0
	StatsScreen.gold_earned = 0
	StatsScreen.fish_caught = 0
	StatsScreen.card_wins = 0
	StatsScreen.sieges_won = 0
	StatsScreen.play_time = 0.0
	chk(StatsScreen.load_stats() == true, "stats load")
	chk(StatsScreen.get_stats().get("kills", 0) == 2, "stats survive load")
	chk(StatsScreen.journal_page().length() > 0, "journal page")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()