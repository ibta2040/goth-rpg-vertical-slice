extends Node
var p:=0
var f:=0
func k(c:bool)->void:
	if c:p+=1
	else:f+=1;print("FAIL",p+f)
func n()->void:
	await get_tree().process_frame
func b(x:Node,s:String)->void:
	(x.get_node(s) as Button).pressed.emit()
func ah(x:Object,l:Array)->void:
	for y in l:k(x.has_method(y))
func w(s:String,t:String)->void:
	var z=FileAccess.open(s,FileAccess.WRITE)
	z.store_string(t);z.close()
func _ready()->void:
	await n()
	var wk=WhiteKeep
	var wkn="white_keep"
	var gm=GameManager
	var iv=gm.inventory
	for m in ["district","intrigue","quests","enemies","boss","scribe","ui"]:k(wk.has_module(m) and wk.mod(m)!=null)
	var d=wk.mod("district")
	var ci=wk.mod("intrigue")
	var qu=wk.mod("quests")
	var en=wk.mod("enemies")
	var bo=wk.mod("boss")
	var sc=wk.mod("scribe")
	var ft=FastTravelMenu
	var nw=NobleWiring
	d.reset_door();iv.erase("keep_pass");gm.active_quests=[];gm.completed_quests=[];gm.coin=0
	ci.reset_state();qu.reset();sc.reset();bo.reset()
	var g=load("res://scenes/game.tscn").instantiate()
	add_child(g)
	await n();await n();await n()
	var h=g.get_node("HUD")
	var bl=h.get_node("CompanionBanterLabel")
	var cl=h.get_node("CourtDecreePanel/CourtConsequenceLabel")
	var bn=g.get_node("WhiteKeep")
	k(bn.is_in_group("white_keep"))
	var rooms=["GreatGate","LongHall","CouncilChamber","Kitchens","Courtyard","RoyalLibrary","Solar","ServantStair","ThroneRoom"]
	for r in rooms:k(d.has_room(r) and bn.has_node(r))
	var rc=0
	for ch in bn.get_children():
		if ch.is_in_group("white_keep_rooms"):rc+=1
	k(rc==9)
	for e in ["NobleBridge","PrisonGate"]:k(d.has_entrance(e) and bn.has_node(e))
	ah(d,["room_count","has_room"])
	k(not d.has_keep_pass() and d.door_node(g)!=null and d.door_is_locked(g) and not d.open_door(g))
	k(d.grant_keep_pass() and d.has_keep_pass() and d.open_door(g) and not d.door_is_locked(g))
	k(wk.music_hook()=="white_keep_court" and d.music_for(wkn)=="white_keep_court" and d.music_for("noble_quarter")=="")
	k(wk.travel_from_noble_quarter() and d.last_travel=="noble_quarter" and d.weather_applied=="fog")
	k(wk.travel_from_prison_gate() and d.last_travel=="prison_sewers" and d.weather_applied=="fog")
	for pr in [["noble_quarter",wkn],[wkn,"noble_quarter"],["prison_sewers",wkn],[wkn,"prison_sewers"]]:k(ft.route_allowed(pr[0],pr[1]))
	k(ci.decree_count()==3 and ci.decrees().size()==3)
	for id in ["tax_cut","grain_store","road_levy"]:k(ci.has_decree(id) and ci.decree_name(id)!="" and ci.effect_text(id)!="")
	k(h.has_node("DecreeDeskBtn") and h.has_node("CourtDecreePanel/DecreeStatus"))
	b(h,"DecreeDeskBtn");k(h.get_node("CourtDecreePanel").visible)
	b(h,"CourtDecreePanel/DecreeBtn_tax_cut")
	k(ci.current()=="tax_cut" and ci.gold_income()==13 and not ci.choose_decree("road_levy"))
	JournalMapUi.refresh_journal();k(ci.journal_line().contains("Tax Cut") and JournalMapUi.journal_text().contains("Court decree: Tax Cut"))
	ci.advance_week()
	k(ci.week==2 and ci.choose_decree("grain_store") and ci.district_price()==16)
	ci.advance_week()
	k(ci.has_consequence("grain_store") and not ci.has_consequence("tax_cut") and ci.consequence_visible() and ci.current_consequence_line().contains("grain store") and cl.visible)
	k(ci.choose_decree("road_levy") and ci.travel_speed()==1.25)
	ci.reset_state();k(ci.load_state() and ci.current()=="road_levy" and ci.week==3)
	ah(ci,["decree_count","decrees","gold_income","journal_line"])
	k(qu.quest_count()==7 and qu.main_count()==4 and qu.side_count()==3)
	for id in qu.quests():k(qu.has_quest(id) and qu.start_text(id)!="" and qu.step_count(id)>=3 and not qu.reward(id).is_empty())
	var aq="audience_at_the_gate"
	k(qu.start(aq) and qu.is_active(aq) and gm.active_quests.has("Main: Audience at the Gate") and qu.advance(aq) and qu.step_index(aq)==1 and not qu.complete(aq))
	gm.coin=0;iv.erase("court_seal")
	k(qu.finish(aq) and qu.is_completed(aq) and gm.coin==25 and int(iv.get("court_seal",0))==1)
	var wq="weighing_the_court"
	k(qu.requires_choice(wq) and qu.choices(wq).size()==2 and qu.start(wq))
	var sv="support_lady_vane"
	gm.coin=0;k(qu.finish(wq,sv) and qu.outcome(wq)==sv and gm.coin==45 and iv.has("vanes_charter") and qu.outcome_line(wq).contains("Lady Vane"))
	qu.save_state();qu.active={};qu.completed=[];qu.outcomes={}
	k(qu.load_state() and qu.is_completed(wq) and qu.outcome(wq)=="support_lady_vane" and not qu.start(wq))
	ah(qu,["quest_count","quests","requires_choice","choices"])
	k(en.enemy_count()==2 and en.has_enemy("court_swordsman") and en.has_enemy("whisperer"))
	for id in ["court_swordsman","whisperer"]:
		k(en.has_elite(id) and en.elite_is_valid(id) and en.elite_sign(id)!="" and en.elite_modifier(id)!="")
		k(en.elite_stats(id).has("elite") and float(en.elite_stats(id)["health"])>float(en.stats(id)["health"]) and g.has_node("WhiteSpawn_"+id))
	k(en.swordsman_parries(0.5) and not en.swordsman_parries(0.2))
	var wd=en.make_whisper_debuff()
	k(en.whisper_affects(3.0) and not en.whisper_affects(9.0) and en.tick_whisper(wd,1.0,true)==en.WHISPER_SLOW)
	k(nw.boss_rotation().has("Court Herald") and nw.has_boss("Court Herald") and en.boss_has_herald() and nw.rotation_count()==14)
	ah(en,["enemy_count","has_enemy","has_elite","elite_sign"])
	k(bo.phase_count()==3 and bo.phases().size()==3 and bo.phases().has("shield_oath"))
	var bnode=bo.boss_node(g)
	k(bo.arena_exists_in(g) and bnode!=null and bnode.get_meta("boss_name")=="Lord Protector")
	bo.reset();iv.erase("protectors_crest")
	k(bo.take_damage(160.0)==1 and bo.current_phase()=="crown_blades" and not bo.shield_is_active() and bo.blades_are_active())
	k(bo.take_damage(130.0)==2 and bo.current_phase()=="last_stand" and bo.enrage_multiplier>1.0)
	bo.take_damage(500.0);var dr=bo.on_defeat()
	k(bo.defeated and dr.get("drop","")=="protectors_crest" and bo.unique_drop_item()=="protectors_crest" and int(iv.get("protectors_crest",0))==1)
	ah(bo,["phase_count","boss_node","unique_drop_item"])
	k(not sc.is_recruited() and sc.max_growth()==2 and sc.recruit_step_count()==3)
	sc.reset();gm.coin=0;iv.erase("scribes_quill")
	k(sc.start_recruit_quest() and sc.advance_recruit_quest() and sc.complete_recruit_quest() and sc.is_recruited() and gm.completed_quests.has("Side: Ink and Ledger"))
	k(sc.ability_unlocked() and sc.trigger_ability() and sc.ability_cooldown_left()>0 and not sc.trigger_ability())
	k(sc.growth_level()==0 and sc.grow() and sc.growth_level()==1 and sc.grow() and sc.growth_level()==2 and not sc.grow())
	for r in sc.banter_rooms():
		var lo=sc.banter_low(r);var hi=sc.banter_high(r)
		k(sc.has_banter(r) and lo!="" and hi!="" and lo!=hi)
	var cc="CouncilChamber"
	sc.add_loyalty(5);k(sc.is_high_loyalty() and sc.enter_room(cc)==sc.banter_high(cc) and bl.visible)
	ah(sc,["is_recruited","max_growth","growth_level"])
	k(TravelLinks.all_ok() and TravelLinks.link_count()==19 and TravelLinks.has_link("white_keep<->noble_quarter") and TravelLinks.has_link("white_keep<->prison_gate"))
	var sym=true
	for o in ft.ROUTES:
		for dst in ft.routes_from(o):sym=sym and ft.route_allowed(dst,o)
	k(sym)
	var allok=true
	for pl in ft.all_places():
		var id=str(pl.get("id",""))
		allok=allok and ft.has_any_place(id) and NobleTravel.ARRIVALS.has(id)
	k(allok and ft.all_place_count()==16)
	var lv="{\"save_version\":1}"
	w("user://court_intrigue.json","{\"game_version\":\"v3.5\"}")
	ci.reset_state();k(ci.load_state() and ci.week==1 and ci.current()=="" and not ci.consequence_visible())
	w("user://scribe_companion.json",lv)
	sc.reset();sc.recruited=true;k(sc.load_state() and not sc.is_recruited() and sc.loyalty==0 and sc.growth_level()==0)
	w("user://white_keep_quests.json",lv)
	k(qu.load_state() and qu.completed.is_empty() and qu.active.is_empty())
	w("user://white_keep_door.json",lv)
	d.reset_door();d._load_door();k(not d.door_open)
	w("user://lord_protector.json",lv)
	bo.reset();bo.health=1.0;bo.defeated=true;k(bo.load_state() and bo.health==bo.MAX_HEALTH and not bo.defeated and not bo.dropped)
	w("user://save.json","{\"save_version\":2,\"game_version\":\"v3.5\",\"inventory\":{\"sword\":1}}")
	k(gm.load_game() and int(gm.inventory.get("sword",0))==1 and int(gm.inventory.get("keep_pass",0))==0)
	Sound.shutdown()
	print("passed=%d failed=%d"%[p,f])
	if f>0:get_tree().quit(1)
	else:get_tree().quit()
