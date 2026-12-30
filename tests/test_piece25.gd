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
	chk(MissingLedger != null, "missing ledger autoload")
	chk(BossCollector != null, "boss autoload")
	chk(Weather != null, "weather autoload")
	chk(Stealth != null, "stealth autoload")
	chk(QuestLog != null, "quest log autoload")
	chk(ActSummary != null, "act summary autoload")

	# Quest data and parts
	chk(MissingLedger.QUEST_STEPS.has("part1"), "quest step data")
	chk(MissingLedger.QUEST_STEPS["part1"].has("id"), "step id")
	chk(MissingLedger.QUEST_STEPS["part1"].has("title"), "step title")
	chk(MissingLedger.QUEST_STEPS["part1"].has("target"), "step target")
	chk(MissingLedger.QUEST_STEPS["part1"].has("reward"), "step reward")
	chk(MissingLedger.step_reward("part1") == 25, "part1 reward")
	chk(MissingLedger.step_reward("part2") == 30, "part2 reward")
	chk(MissingLedger.step_reward("part3") == 50, "part3 reward")

	MissingLedger.start_quest()
	chk(MissingLedger.current_part == "part1", "part1 starts")
	chk(MissingLedger.find_page("market") == true, "find market page")
	chk(MissingLedger.find_page("docks") == true, "find docks page")
	chk(MissingLedger.find_page("alley") == true, "find alley page")
	chk(MissingLedger.part1_done() == true, "part1 done")
	chk(MissingLedger.find_page("market") == false, "duplicate page rejected")
	GameManager.coin = 100
	var ok2: bool = MissingLedger.advance_to_part2()
	chk(ok2 == true, "advance part2")
	chk(MissingLedger.current_part == "part2", "part2 current")
	chk(GameManager.coin == 125, "part1 reward paid")
	chk(MissingLedger.name_thief("clerk") == true, "name thief")
	chk(MissingLedger.current_part == "part3", "part3 current")
	chk(GameManager.coin == 155, "part2 reward paid")
	chk(MissingLedger.resolve_boss("win") == true, "boss win")
	chk(MissingLedger.is_complete() == true, "quest complete")
	chk(MissingLedger.boss_result == "win", "boss result")
	chk(GameManager.coin == 205, "part3 reward paid")

	# Boss phases
	BossCollector.start_fight()
	chk(BossCollector.health == 100.0, "boss health")
	chk(BossCollector.phase == 1, "boss phase1")
	chk(BossCollector.current_telegraph() == "cane swing", "phase1 telegraph")
	chk(BossCollector.cane_swing() == "slow cane swing", "cane swing")
	BossCollector.take_damage(25.0)
	chk(BossCollector.phase == 2, "boss phase2")
	chk(BossCollector.current_telegraph() == "coin throw warning", "phase2 telegraph")
	chk(BossCollector.coin_throw_warning() == 1.5, "coin warning time")
	chk(BossCollector.coin_throw_land() == 10, "coin land damage")
	BossCollector.take_damage(40.0)
	chk(BossCollector.guards_called == true, "guards called")
	chk(BossCollector.call_guards() == 2, "two guards")
	chk(BossCollector.phase == 3, "boss phase3")
	chk(BossCollector.current_telegraph() == "guard call", "phase3 telegraph")
	chk(BossCollector.resolve("win") == "win", "boss resolve win")
	chk(BossCollector.resolve("loss") == "loss", "boss resolve loss")
	chk(BossCollector.resolve("draw") == "draw", "boss resolve draw")

	# Weather
	Weather.set_enabled(true)
	Weather.set_time(8.0)
	chk(Weather.weather == "clear", "morning clear")
	Weather.set_time(14.0)
	chk(Weather.weather == "fog", "afternoon fog")
	Weather.set_time(20.0)
	chk(Weather.weather == "rain", "night rain")
	chk(Weather.light_level() == 0.7, "rain dims light")
	chk(Weather.guard_sight_multiplier() == 0.85, "rain slows sight")
	Weather.set_enabled(false)
	Weather.set_time(20.0)
	chk(Weather.weather == "clear", "weather off")

	# Stealth
	Stealth.reset()
	chk(Stealth.in_any_cone(Vector2(2, 0)) == true, "in cone")
	chk(Stealth.in_any_cone(Vector2(100, 100)) == false, "out of cone")
	chk(Stealth.on_hidden_path(Vector2(5, 5)) == true, "hidden path")
	chk(Stealth.on_hidden_path(Vector2(0, 0)) == false, "not hidden path")
	Stealth.tick(1.0, Vector2(2, 0), false)
	chk(Stealth.suspicion == 40.0, "suspicion fills")
	Stealth.tick(1.0, Vector2(2, 0), true)
	chk(Stealth.suspicion == 20.0, "suspicion drains while hiding")
	Stealth.suspicion = 99.0
	Stealth.tick(0.1, Vector2(2, 0), false)
	chk(Stealth.guards_sent == 1, "full suspicion sends guard")

	# Quest log
	MissingLedger.start_quest()
	MissingLedger.find_page("market")
	var objs: Array = QuestLog.active_objectives()
	chk(objs.size() >= 2, "quest log objectives")
	var found_market: bool = false
	for o in objs:
		if str(o.get("text", "")) == "Find page in market" and bool(o.get("done", false)):
			found_market = true
	chk(found_market, "quest log checked market")
	var log_text: String = QuestLog.text()
	chk(log_text.find("Active quest:") >= 0, "quest log has active")
	chk(log_text.find("[x] Find page in market") >= 0, "quest log text checked")

	# Act summary
	ActSummary.reset()
	ActSummary.show_summary(50)
	chk(ActSummary.completed == true, "act completed")
	chk(ActSummary.reward_paid == 50, "act reward")
	chk(ActSummary.summary_text().find("Reward paid: 50") >= 0, "act summary text")
	chk(ActSummary.visible == true, "act visible")
	ActSummary.completed = false
	ActSummary.reward_paid = 0
	ActSummary.visible = false
	chk(ActSummary.load_state() == true, "act load")
	chk(ActSummary.completed == true, "act survives load")
	chk(ActSummary.reward_paid == 50, "act reward survives load")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()