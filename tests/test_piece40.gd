extends Node
var passed := 0
var failed := 0
func k(c: bool) -> void:
	if c: passed += 1
	else: failed += 1; print("FAIL check %d" % (passed + failed))
func sweep(mod: Node, items: Array, st: String, fin: String, key: String) -> bool:
	var ok: bool = items.size() > 0
	var fl: Array = mod.get(key) if key!="" else []
	for it in items:
		var id: String = str(it.get("id", "")) if typeof(it)==TYPE_DICTIONARY else str(it)
		if !bool(mod.call(st, id)) || !bool(mod.call(fin, id)) || (key!=""&&!fl.has(id)): ok = false
	return ok

func _ready() -> void:
	var p = PerformanceMode
	var f = PauseSaveFlow
	var t = Tutorial
	var c = CompassStrip
	var b = TradeBarter
	var w = Weather
	var e = EnemyCap
	var l = TravelLinks
	var g = GameManager
	var sh = ShopRestock
	var slots = SaveSlots
	k(p!=null&&f!=null&&t!=null&&c!=null&&b!=null&&l!=null)
	p.reset()
	k(p.has_mode("low")&&p.has_mode("medium")&&p.has_mode("high"))
	k(p.set_mode("low")&&p.current_mode()=="low")
	k(FileAccess.file_exists("user://performance_mode.json"))
	k(p.cap_multiplier()==0.5)
	k(p.shadow_quality()==0)
	k(p.draw_distance()==45.0)
	k(p.particle_count()==24)
	k(e.cap_for("glass_harbour")==4)
	k(p.set_mode("high")&&p.cap_multiplier()==1.25)
	k(p.shadow_quality()==2&&p.draw_distance()==120.0&&p.particle_count()==128)
	k(e.cap_for("glass_harbour")==10)
	k(p.set_mode("medium")&&e.cap_for("sunken_abbey")==10)
	p.set_mode("low")
	p.mode = "high"
	p.applied = false
	k(p.load_mode()&&p.current_mode()=="low"&&p.is_applied()&&e.cap_for("glass_harbour")==4)
	p.set_mode("medium")
	k(f.pause("city_plaza")&&get_tree().paused)
	k(f.resume()&&!get_tree().paused)
	k(f.can_pause("docks")&&f.can_pause("sunken_abbey"))
	k(f.pause("docks")&&f.current_district()=="docks")
	k(f.request_save(2)&&slots.exists(2))
	k(!f.request_save(2)&&f.needs_overwrite_confirm()&&f.pending_overwrite_slot()==2)
	k(f.cancel_overwrite()&&!f.needs_overwrite_confirm())
	k(!f.request_save(2)&&f.confirm_overwrite())
	k(!f.request_save(0)&&!f.request_save(4))
	k(f.request_load(2)&&f.last_loaded_slot==2&&!get_tree().paused)
	k(!f.request_load(3))
	k(str(f.slot_info(2).get("district", ""))=="docks")
	f.reset()
	t.reset()
	k(t.step_count()==7)
	var ok: bool = true
	for x in ["move", "attack", "dodge", "talk", "journal", "map", "shop"]:
		if !t.has_step(x): ok = false
	k(ok)
	k(t.begin("slot_2")&&t.is_active()&&t.current_step()=="move")
	k(!t.complete_step("dodge"))
	ok = true
	for x in t.steps(): ok = ok&&t.complete_step(x)
	k(ok)
	k(t.is_finished()&&!t.is_active()&&FileAccess.file_exists("user://tutorial.json"))
	k(!t.begin("slot_2")&&!t.begin("slot_3"))
	t.reset()
	k(t.load_state()&&t.is_finished()&&!t.begin("slot_2"))
	c.reset()
	c.set_player(Vector3.ZERO, 0.0)
	c.set_tracked_goal("Sunken Abbey", Vector3(0, 0, -100))
	k(c.has_goal()&&c.heading_to_goal()==0.0&&c.goal_side()=="center"&&c.north_offset()==0.0)
	k(c.goal()=="Sunken Abbey"&&c.distance_text()=="100 m")
	k(c.cardinal_for(0.0)=="N"&&c.cardinal_for(90.0)=="E"&&c.cardinal_for(270.0)=="W")
	c.set_tracked_goal("East gate", Vector3(100, 0, 0))
	k(c.bearing_to_goal()==90.0&&c.goal_side()=="right")
	c.set_player(Vector3.ZERO, 90.0)
	k(c.heading_to_goal()==0.0&&c.north_offset()==-90.0)
	c.set_tracked_goal("West gate", Vector3(-100, 0, 0))
	c.set_player(Vector3(-50, 0, 0), 0.0)
	k(c.goal_side()=="left"&&c.strip_text().contains("West gate")&&c.marker_offset()==c.heading_to_goal())
	QuestTracker.set_goal("Tracked test", Vector3(0, 0, -10))
	c.sync_from_tracker()
	k(c.goal()=="Tracked test")
	c.clear_goal()
	k(!c.has_goal()&&c.goal_side()=="none")
	b.reset()
	g.inventory["sword"] = 1
	g.coin = 0
	k(b.sell_price("sword", "city", 0)==18&&b.sell_price("sword", "palace", 0)==27)
	k(!b.can_barter("fence")&&b.can_barter("smith")&&b.can_barter("tavern_keeper"))
	k(!b.barter_check("smith", "sword", 0, 0)&&b.barter_check("smith", "sword", 10, 0)&&b.barter_check("tavern_keeper", "potion", 5, 0))
	k(b.barter_discount()==0.2&&b.barter_total("smith", "sword", "city", 10, 0)==22)
	k(b.sell_item("sword", "city", 0)==18&&g.coin==18&&!g.inventory.has("sword"))
	b.reset()
	k(b.daily_seconds()==86400.0&&b.time_to_restock()==86400.0)
	b.tick_restock(3600.0)
	k(b.time_to_restock()==82800.0)
	k(b.record_barter("smith")&&b.has_bartered("smith")&&!b.record_barter("smith"))
	k(!b.tick_restock(82799.0)&&b.tick_restock(1.0)&&b.restock_day_number()==2&&sh.restock_day==2)
	k(FileAccess.file_exists("user://trade_barter.json"))
	b.tick_restock(1000.0)
	b.record_barter("tavern_keeper")
	b.reset()
	k(b.load_state()&&b.time_to_restock()==85400.0&&b.has_bartered("tavern_keeper"))
	w.set_enabled(true)
	w.set_weather("clear")
	k(w.is_clear()&&w.sky_darkness()==0.0&&w.enemy_speed_multiplier()==1.0)
	w.set_weather("rain")
	k(w.is_rain()&&w.sky_darkness()==0.3)
	k(w.enemy_speed_multiplier() < 1.0&&w.slows_enemies())
	k(w.guard_sight_multiplier()==0.85&&w.movement_multiplier()==0.95)
	w.set_weather("fog")
	k(w.is_fog()&&w.guard_sight_multiplier()==0.5&&w.sight_distance(20.0)==10.0)
	k(w.sky_darkness()==0.2)
	w.set_weather("snow")
	k(w.is_snow()&&w.movement_multiplier()==0.75&&w.slows_movement())
	w.set_weather("storm")
	k(w.is_storm()&&w.sky_darkness()==0.4&&w.guard_sight_multiplier()==0.7)
	k(w.lightning_flash()&&w.is_flashing())
	var strikes: int = w.lightning_strikes
	k(strikes>=1)
	w.tick_weather(0.5)
	k(!w.is_flashing()&&w.flash_alpha()==0.0)
	k(w.lightning_flash()&&w.lightning_strikes==strikes + 1)
	w.set_weather("clear")
	k(!w.lightning_flash()&&w.lightning_strikes==strikes + 1)
	w.set_weather("storm")
	w.lightning_flash()
	w.set_weather("rain")
	k(!w.is_flashing())
	w.set_weather("ash")
	k(w.is_ash()&&w.sky_darkness()==0.25)
	w.set_time(8.0)
	ok = w.weather=="clear"
	w.set_time(14.0)
	ok = ok&&w.weather=="fog"
	w.set_time(20.0)
	k(ok&&w.weather=="rain"&&w.is_night())
	w.advance_time(12.0)
	k(w.time_of_day==8.0&&w.is_clear())
	w.set_enabled(false)
	k(w.weather=="clear"&&!w.lightning_flash())
	w.set_enabled(true)
	k(sweep(UndercityQuests, UndercityQuests.UNDERCITY_MAIN_QUESTS, "start_quest", "finish_quest", "")&&UndercityQuests.main_done())
	k(sweep(HarbourQuests, HarbourQuests.HARBOUR_MAIN_QUESTS, "start_quest", "finish_quest", "")&&HarbourQuests.main_done())
	var ml = MissingLedger
	k(ml.start_quest()&&ml.find_page("market")&&ml.find_page("docks")&&ml.find_page("alley")&&ml.advance_to_part2()&&ml.name_thief("Vane")&&ml.resolve_boss("win")&&ml.is_complete())
	var sweeps: Array = [
		[RivercampQuests, RivercampQuests.main_quests(), "start_main", "finish_main", "finished_main"],
		[Act3Quests, Act3Quests.quests(), "start", "finish", "finished"],
		[PalaceQuests, PalaceQuests.main_quests(), "start_main", "finish_main", "finished"],
		[AshenQuests, AshenQuests.main_quests(), "start_quest", "finish_quest", "finished"],
		[SaltStepsQuests, SaltStepsQuests.main_quests(), "start_quest", "finish_quest", "finished"],
		[KilnQuests, KilnQuests.main_quests(), "start_quest", "finish_quest", "finished"],
		[LanternQuests, LanternQuests.main_quests(), "start_quest", "finish_quest", "finished"],
		[GlassHarbourQuests, GlassHarbourQuests.main_quests(), "start_quest", "finish_quest", "finished"],
		[LastClaim, LastClaim.main_quests(), "start_quest", "finish_quest", "finished"],
		[PrisonQuests, PrisonQuests.MAIN_QUESTS, "start_quest", "finish_quest", "finished"],
	]
	for row in sweeps:
		k(sweep(row[0], row[1], row[2], row[3], row[4]))
	k(l.links().size()>=13&&l.has_link("noble_quarter<->salt_steps"))
	k(l.all_ok()&&l.failed_links().is_empty())
	var ft: bool = FastTravelMenu.place_count()>=10
	for place in FastTravelMenu.places():
		var pid: String = str(place.get("id", ""))
		if pid=="city_plaza": continue
		if !FastTravelMenu.travel_to(pid): ft = false
		if !FastTravelMenu.travel_to("city_plaza"): ft = false
	k(ft)
	k(SaltSteps.travel_from_noble()&&SaltSteps.travel_back())
	k(AshenFoothills.travel_from_salt_steps()&&AshenFoothills.travel_back())
	k(GlassHarbour.travel_from_harbour_quarter()&&GlassHarbour.travel_back())
	k(SunkenAbbey.travel_from_glass_harbour()&&SunkenAbbey.travel_back())
	Sound.shutdown()
	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0: get_tree().quit(1)
	else: get_tree().quit()
