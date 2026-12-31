extends Node
var passed:=0
var failed:=0
func k(c:bool)->void:
	if c:passed+=1
	else:failed+=1;print("FAIL check %d"%(passed+failed))
func _ready()->void:
	var g=GameManager
	var q=preload("res://scripts/noble_quarter_district.gd").new()
	var f=preload("res://scripts/noble_festival.gd").new()
	var w=preload("res://scripts/house_war_act.gd").new()
	var n=preload("res://scripts/noble_enemies.gd").new()
	var m=preload("res://scripts/master_of_coin.gd").new()
	var c=preload("res://scripts/companion_upgrades.gd").new()
	var j=preload("res://scripts/journal_map_pass.gd").new()
	add_child(q);add_child(f);add_child(w);add_child(n);add_child(m);add_child(c);add_child(j)
	var nd:=Node3D.new();add_child(nd)
	k(q.building_count()==12)
	k(q.townhouse_count()==3 and q.names_of_kind("townhouse").size()==3)
	var bn:Array=q.building_names()
	for b in ["TownhouseA","TownhouseB","TownhouseC","CountingHouse","BathHouse","GardenSquare","Chapel","Stable","WatchPost","WineCellar","Tailor","GateHouse"]:
		k(bn.has(b))
	k(q.build(nd) and nd.has_node("NobleQuarter"))
	var bc:=0
	for ch in nd.get_node("NobleQuarter").get_children():
		if ch.is_in_group("noble_buildings"):bc+=1
	k(bc==12)
	k(q.entrance_count()==3)
	for e in ["CityGate","HarbourGate","AbbeyGate"]:
		k(q.has_entrance(e))
	k(nd.has_node("NobleQuarter/CountingHouse/VaultArena"))
	k(q.connects_to_glass_harbour() and q.connects_to_sunken_abbey())
	k(q.travel_from_glass_harbour() and q.last_travel=="glass_harbour")
	k(q.travel_from_sunken_abbey() and q.last_travel=="sunken_abbey")
	k(q.connects_to_salt_steps() and q.connects_to_prison())
	k(q.carriage_cost()==15)
	g.coin=40
	k(q.pay_carriage("glass_harbour") and g.coin==25)
	k(not q.pay_carriage("nowhere"))
	g.coin=0
	k(not q.pay_carriage("sunken_abbey"))
	g.coin=15
	k(q.pay_carriage("sunken_abbey") and g.coin==0)
	f.reset()
	k(not f.is_open() and f.day==1)
	k(f.stall_count()==20 and f.stalls().size()==20 and f.has_stall("Ribbon Stall"))
	k(f.game_count()==4)
	g.coin=100
	f.tick(f.DAY_LENGTH)
	k(f.day==2 and f.is_open() and f.market_day_number(2))
	k(f.price_multiplier()<1.0 and f.discounted_price(100)==75 and f.discounted_price(10)<10)
	var gok:=true
	for gid in f.games():
		var before:int=f.rewards_earned().size()
		if not f.play_game(gid) or f.rewards_earned().size()!=before+1:gok=false
		if not f.games_played_list().has(gid) or f.reward_for(gid)=="":gok=false
	k(gok)
	k(not f.play_game("ring_toss") and not f.play_game("nope"))
	f.close_festival()
	k(not f.is_open() and not f.play_game("ring_toss"))
	f.tick(1.0)
	k(not f.is_open() and f.day==2 and f.next_market_day()==4)
	f.tick(f.DAY_LENGTH*2.0)
	k(f.day==4 and f.is_open())
	k(FileAccess.file_exists("user://noble_festival.json"))
	f.save_state()
	var sd:int=f.day
	f.reset()
	k(f.games_played_list().is_empty() and f.load_state() and f.day==sd and f.is_open())
	w.reset()
	k(w.main_count()==5 and w.side_count()==5 and w.quest_count()==10)
	k(w.RIVAL_HOUSES.size()==2 and w.RIVAL_HOUSES.has("house_vane") and w.RIVAL_HOUSES.has("house_krell"))
	k(not w.finish_quest("Main: House War 1"))
	var aok:=true
	for wq in w.main_quests()+w.side_quests():
		if w.objective(wq)=="":aok=false
		if not w.start_quest(wq):aok=false
		if w.start_quest(wq):aok=false
		if not w.finish_quest(wq):aok=false
	k(aok)
	k(not w.finish_quest("Side: House War 1"))
	k(w.old_endings_working())
	k(w.ending_line(w.new_ending())!="" and w.new_ending()=="house_war_accord")
	k(w.can_choose_ending(w.new_ending()))
	k(w.choose_ending(w.new_ending()) and g.ending_choice=="house_war_accord")
	k(not w.choose_ending("nope"))
	w.reset()
	k(not w.can_choose_ending(w.new_ending()))
	var mb:float=w.shop_multiplier("house_vane")
	w.gain_standing("house_vane",10)
	k(w.house_standing("house_vane")==10)
	k(w.shop_multiplier("house_vane")==0.85 and w.shop_multiplier("house_vane")<mb)
	k(w.shop_price("house_vane",100)==85)
	w.gain_standing("house_vane",-20)
	k(w.shop_multiplier("house_vane")==1.15 and w.shop_price("house_vane",100)==115)
	k(w.house_for("Main: House War 1")=="house_vane" and w.house_for("Main: House War 2")=="house_krell")
	k(n.enemy_count()==3)
	for eid in ["duelist","poisoner","herald"]:
		k(n.has_enemy(eid))
		k(float(n.stats(eid).get("health",0.0))>0.0)
		k(n.has_elite(eid))
		k(EliteEnemies.modifiers().has(n.elite_modifier(eid)))
		k(n.elite_sign(eid)!="")
	k(n.duelist_parries(0.6) and not n.duelist_parries(0.2))
	k(n.duelist_punish_damage(10.0,true)>10.0 and n.duelist_punish_damage(10.0,false)==10.0)
	var cl:Dictionary=n.make_poison_cloud()
	k(float(cl.get("radius",0.0))==4.0 and float(cl.get("dps",0.0))>0.0 and n.cloud_active(cl))
	k(n.tick_poison_cloud(cl,1.0,true)>0.0)
	k(n.tick_poison_cloud(cl,1.0,false)==0.0)
	n.tick_poison_cloud(cl,10.0,true)
	k(not n.cloud_active(cl))
	k(n.herald_in_aura(3.0) and not n.herald_in_aura(10.0))
	k(n.herald_damage(10.0,3.0)>10.0 and n.herald_damage(10.0,10.0)==10.0)
	k(n.herald_speed(3.0,3.0)>3.0)
	k(n.enemy_type_id("duelist")==11 and n.enemy_type_id("poisoner")==8)
	m.reset()
	k(m.phase_count()==4 and m.phases()==["coin_toss","debt_collectors","vault_lock","last_ledger"])
	k(m.start() and m.current_phase()=="coin_toss" and m.health==300.0)
	k(m.coin_toss() and m.coin_toss_used)
	m.take_damage(80.0)
	k(m.current_phase()=="debt_collectors" and m.debt_collector_count()==2)
	m.take_damage(80.0)
	k(m.current_phase()=="vault_lock" and m.vault_is_locked())
	m.take_damage(80.0)
	k(m.current_phase()=="last_ledger" and m.last_ledger_multiplier()>1.0)
	k(not m.coin_toss())
	k(m.unique_drop_item()=="masters_ledger")
	k(m.arena_in_counting_house() and m.arena_path()=="NobleQuarter/CountingHouse/VaultArena")
	m.take_damage(100.0)
	k(m.defeated)
	g.inventory.erase("masters_ledger")
	var dr:Dictionary=m.on_defeat()
	k(dr.get("drop","")=="masters_ledger" and int(g.inventory.get("masters_ledger",0))==1)
	k(m.save_state() and FileAccess.file_exists("user://master_of_coin.json"))
	c.reset()
	k(c.companion_count()==4 and c.companions().size()==4)
	k(c.gear_slot_count()==1 and c.max_gear_tier()==3 and c.tier_names().size()==3)
	for cid in c.companions():
		k(c.new_ability(cid)!="")
		k(c.gear_slot(cid)==c.GEAR_SLOT)
		k(c.unlock_ability(cid) and c.is_unlocked(cid))
		k(c.ability_power(cid)>0.0 and c.ability_cooldown(cid)>0.0 and not c.unlock_ability(cid))
		k(c.gear_tier(cid)==0 and c.gear_bonus(cid)==0)
		var uok:bool=c.upgrade_gear(cid) and c.gear_tier(cid)==1
		uok=uok and c.upgrade_gear(cid) and c.gear_tier(cid)==2
		uok=uok and c.upgrade_gear(cid) and c.gear_tier(cid)==3
		uok=uok and not c.upgrade_gear(cid) and c.gear_tier(cid)==3
		k(uok and c.gear_bonus(cid)==int(c.TIER_BONUSES[3]))
	k(FileAccess.file_exists("user://companion_upgrades.json"))
	c.reset()
	k(not c.is_unlocked("lyra") and c.load_state() and c.is_unlocked("lyra"))
	k(c.gear_tier("lyra")==3 and c.gear_bonus("lyra")==18)
	k(j.acts().size()==4 and j.act_count()==4)
	k(j.act_for("Main: Noble quest 1")==j.ACTS[0])
	k(j.act_for("Main: Prison quest 1")==j.ACTS[1])
	k(j.act_for("Main: Glass Harbour 1")==j.ACTS[2])
	k(j.act_for("Main: Last Claim")==j.ACTS[3])
	var gr:Dictionary=j.group_by_act(["Main: Noble quest 1","Side: House War 1","Main: Prison quest 1","Main: Sunken Abbey"])
	k(gr.size()==3 and gr[j.ACTS[0]].size()==2)
	k(j.act_has_quests(gr,j.ACTS[0]) and not j.act_has_quests(gr,j.ACTS[2]))
	QuestTracker.set_goal("Tracked test",Vector3(20,0,-40))
	var mk:Dictionary=j.tracked_marker()
	k(bool(mk.get("visible",false)) and str(mk.get("quest",""))=="Tracked test")
	k(mk.get("position",Vector2.ZERO)==Vector2(5,-10))
	k(j.marker_text().contains("Tracked test"))
	QuestTracker.set_goal("")
	k(not bool(j.tracked_marker().get("visible",true)))
	QuestTracker.reset()
	k(j.icon_count()==FastTravelMenu.place_count() and j.every_district_has_icon())
	var ic:Array=j.district_icons()
	k(ic.size()==FastTravelMenu.place_count() and str(ic[3].get("icon",""))!="")
	var tok:=true
	for p in FastTravelMenu.places():
		if not j.travel_button(str(p.get("id",""))):tok=false
	k(tok and FastTravelMenu.travel_to("city_plaza"))
	k(j.travel_all_districts())
	Sound.shutdown()
	print("passed=%d failed=%d"%[passed,failed])
	if failed>0:get_tree().quit(1)
	else:get_tree().quit()
