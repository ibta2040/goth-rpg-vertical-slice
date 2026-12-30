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
	# map data
	chk(MapData != null, "map data autoload")
	chk(MapData.ROOMS.size() >= 8, "map data rooms")
	chk(MapData.rooms_for("undercity").size() >= 5, "undercity rooms")
	chk(MapData.rooms_for("city").size() >= 3, "city rooms")
	for room in MapData.ROOMS:
		chk(room.has("name") and room.has("district") and room.has("position") and room.has("size"), "room keys")

	# stalls
	chk(MarketStalls.STALLS.size() >= 10, "stall count")
	for stall in MarketStalls.STALLS:
		chk(stall.has("name") and stall.has("price") and stall.has("item"), "stall keys")
		chk(int(stall.get("price", 0)) > 0, "stall price")
	chk(MarketStalls.FESTIVAL_ITEMS.size() == 2, "festival items count")
	chk(MarketStalls.FESTIVAL_ITEMS.has("festival_charm"), "festival charm listed")
	chk(MarketStalls.FESTIVAL_ITEMS.has("festival_blade"), "festival blade listed")

	# festival timer
	MarketDay.end_festival()
	GameManager.coin = 50
	chk(MarketDay.is_stall_open() == false, "stalls closed before start")
	MarketDay.start_festival()
	chk(MarketDay.festival_active == true, "festival active")
	chk(MarketDay.stalls_open == true, "stalls open")
	chk(MarketDay.festival_timer == MarketDay.festival_duration, "timer start")
	chk(MarketDay.is_stall_open() == true, "stalls open during festival")
	chk(MarketDay.buy_item("bread", 5) == true, "buy item")
	chk(GameManager.coin == 45, "coin spent")
	chk(MarketDay.buy_item("festival_charm", 25) == true, "buy festival charm")
	chk(MarketDay.has_festival_item("festival_charm"), "festival item owned")
	MarketDay.end_festival()
	chk(MarketDay.festival_active == false, "festival ended")
	chk(MarketDay.stalls_open == false, "stalls closed after end")
	chk(MarketDay.is_stall_open() == false, "cannot buy after end")
	chk(MarketDay.buy_item("bread", 5) == false, "buy blocked after end")

	# pickpocket
	GameManager.coin = 20
	var pp = load("res://scripts/enemy_pickpocket.gd").new()
	pp.steal_gold(10)
	chk(GameManager.coin == 10, "pickpocket steals gold")
	chk(pp.has_stolen == true, "pickpocket has stolen")
	pp.return_gold()
	chk(GameManager.coin == 20, "pickpocket returns gold")
	GameManager.coin = 20
	var pp2 = load("res://scripts/enemy_pickpocket.gd").new()
	pp2.steal_gold(10)
	pp2.take_damage(100.0)
	chk(pp2.is_dead == true, "pickpocket dead")
	chk(GameManager.coin == 20, "gold returned on death")
	GameManager.coin = 20
	var pp3 = load("res://scripts/enemy_pickpocket.gd").new()
	pp3.steal_gold(10)
	pp3.try_escape()
	chk(pp3.escaped == true, "pickpocket escaped")
	chk(pp3.has_stolen == false, "stolen cleared on escape")
	chk(GameManager.coin == 10, "gold gone on escape")

	# companion
	var comp = load("res://scripts/companion_follower.gd").new()
	chk(comp.is_following() == true, "companion follow default")
	comp.toggle_wait()
	chk(comp.is_waiting() == true, "companion wait")
	comp.toggle_wait()
	chk(comp.is_following() == true, "companion follow again")
	comp.take_damage(100.0)
	chk(comp.is_down() == true, "companion down")
	comp.revive()
	chk(comp.is_following() == true, "companion revived")
	comp.update_state(true)
	chk(comp.is_fighting() == true, "companion fight")
	comp.update_state(false)
	chk(comp.is_fighting() == true, "companion stays fight when not waiting")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()
