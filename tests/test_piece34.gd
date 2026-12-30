extends Node
var passed := 0
var failed := 0
func chk(cond: bool, test_name: String) -> void:
	if cond: passed += 1
	else:
		failed += 1
		print("FAIL: " + test_name)
func _ready() -> void:
	chk(LanternWorld != null, "lantern world autoload")
	chk(LanternQuests != null, "lantern quests autoload")
	chk(LanternEnemies != null, "lantern enemies autoload")
	chk(LanternBroker != null, "lantern broker autoload")
	chk(GuildContracts != null, "guild contracts autoload")
	chk(BlindedStatus != null, "blinded status autoload")
	chk(MarketDay != null, "market day autoload")
	chk(LanternWorld.room_count() == 6, "six lantern rooms")
	for r in ["gate_arch","lamp_market","spice_row","money_changers","puppet_stage","back_alley"]:
		chk(LanternWorld.has_room(r), "room " + r)
	chk(LanternWorld.connects_to_plaza() and LanternWorld.connects_to_kiln(), "lantern travel doors")
	chk(LanternQuests.quest_count() == 8, "eight lantern quests")
	chk(LanternQuests.main_count() == 4, "four main quests")
	chk(LanternQuests.side_count() == 4, "four side quests")
	for q in ["Main: Lantern gate","Main: Lamp market lights","Main: Spice row secrets","Main: Broker's bargain"]:
		chk(LanternQuests.has_quest(q), "quest " + q)
		chk(LanternQuests.is_main(q), "main " + q)
	for q in ["Side: Lamp thief hunt","Side: Spice delivery","Side: Money changer's debt","Side: Puppet show"]:
		chk(LanternQuests.is_side(q), "side " + q)
	chk(LanternQuests.is_choice_quest("Main: Broker's bargain"), "choice quest")
	chk(LanternQuests.make_choice("spare"), "choice spare")
	chk(LanternQuests.choice_outcome() == "spare", "choice outcome")
	chk(LanternQuests.is_timed_quest("Side: Spice delivery"), "timed delivery")
	chk(LanternQuests.time_limit("Side: Spice delivery") > 0.0, "delivery time")
	chk(LanternEnemies.enemy_count() == 2, "two enemies")
	chk(LanternEnemies.has_enemy("lamp_thief"), "lamp thief")
	chk(LanternEnemies.has_enemy("row_enforcer"), "row enforcer")
	chk(LanternEnemies.steals_gold("lamp_thief"), "thief steals")
	chk(LanternEnemies.shield("row_enforcer"), "enforcer shield")
	chk(LanternEnemies.calls_help("row_enforcer"), "enforcer calls help")
	chk(LanternEnemies.elite_count() == 2, "two elites")
	LanternBroker.reset()
	chk(LanternBroker.phase_count() == 3, "broker phases")
	LanternBroker.take_damage(110.0)
	chk(LanternBroker.is_phase_two(), "broker phase two")
	chk(LanternBroker.smoke(), "broker smoke")
	chk(LanternBroker.blinds_hud(), "broker blinds hud")
	LanternBroker.take_damage(110.0)
	chk(LanternBroker.is_phase_three(), "broker phase three")
	chk(LanternBroker.buy_guards().size() == 2, "broker guards")
	chk(LanternBroker.unique_drop_item() != "", "broker drop")
	chk(LanternBroker.on_defeat().has(LanternBroker.unique_drop_item()), "broker defeat drop")
	chk(GuildContracts.contract_count() == 3, "three contracts")
	chk(GuildContracts.types().size() == 3, "contract types")
	var cid = GuildContracts.available_contracts()[0]["id"]
	chk(GuildContracts.accept(cid), "accept contract")
	chk(GuildContracts.complete(cid), "complete contract")
	chk(GuildContracts.save_state().has("reputation"), "contract save")
	BlindedStatus.apply_blind(40.0)
	chk(BlindedStatus.is_blinded(), "blinded")
	chk(BlindedStatus.hides_health_bars(), "hides bars")
	chk(BlindedStatus.dims_screen_edges(), "dims edges")
	chk(BlindedStatus.clear_by_moving(), "clear moving")
	MarketDay.end_market_day()
	chk(MarketDay.prices_drop_by_fifth(), "prices drop")
	chk(MarketDay.three_new_vendors(), "three vendors")
	MarketDay.start_market_day()
	chk(MarketDay.is_market_day(), "market day active")
	chk(MarketDay.festival_quest_unlocked, "festival quest")
	chk(MarketDay.price_multiplier() == 0.8, "price multiplier")
	chk(MarketDay.save_state().has("market_day_active"), "market day save")
	var old_save = {"coin": 11, "main_quest_step": 2}
	var sf = FileAccess.open("user://save.json", FileAccess.WRITE)
	if sf:
		sf.store_string(JSON.stringify(old_save))
		sf.close()
	GameManager.reset_game()
	chk(GameManager.load_game(), "old save loads")
	chk(GameManager.coin == 11, "old save coin")
	chk(GameManager.main_quest_step == 2, "old save step")
	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()