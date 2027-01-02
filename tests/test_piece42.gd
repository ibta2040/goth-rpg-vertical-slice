extends Node
var passed:=0
var failed:=0
func k(c:bool)->void:
	if c:passed+=1
	else:failed+=1;print("FAIL %d"%(passed+failed))
func st()->void:
	await get_tree().process_frame
func key(c:int)->void:
	var e=InputEventKey.new();e.keycode=c;e.pressed=true;get_viewport().push_input(e)
func b(n:Node,p:String)->Button:
	return n.get_node(p) as Button
func pr(n:Node,p:String)->void:
	b(n,p).pressed.emit()
func near(p:Vector3)->bool:
	return (get_tree().get_first_node_in_group("player") as Node3D).global_position.distance_to(p)<0.5
func hasall(n:Node,a:Array)->bool:
	for x in a:
		if not n.has_node(x):return false
	return true
func ah(n:Node,a:Array)->void:
	for x in a:k(n.has_method(x))
func _ready()->void:
	await st()
	var g=GameManager
	for x in ["NobleQuarterDistrict","NobleFestival","HouseWarAct","NobleEnemies","MasterOfCoin","CompanionUpgrades","JournalMapPass","NobleWiring","NobleTravel","CompanionUpgradeScreen","JournalMapUi","MapScreen","PrisonSewerDistrict","PrisonSewerEnemies","NobleUiAudio"]:
		k(get_node_or_null("/root/"+x)!=null)
	var game=load("res://scenes/game.tscn").instantiate()
	add_child(game)
	await st();await st();await st()
	var pl=game.get_node("Player")
	var hud=game.get_node("HUD")
	var pm=game.get_node("PauseMenu")
	var q=NobleQuarterDistrict
	var nw=NobleWiring
	var nt=NobleTravel
	var au=NobleUiAudio
	var ft=FastTravelMenu
	var cu=CompanionUpgrades
	var pe=PrisonSewerEnemies
	var psd=PrisonSewerDistrict
	var mo=MasterOfCoin
	var m=hud.get_node_or_null("Piece42MapScreen")
	var icons=m.get_node("DistrictIcons")
	var cs=pm.get_node_or_null("CompanionScreen")
	var tip=au.button_tooltip_ok
	k(game.is_in_group("game") and m!=null and not m.visible and cs!=null and not cs.visible)
	var qn=game.get_node("NobleQuarterDistrict")
	var bc=0
	for ch in qn.get_children():
		if ch.is_in_group("noble_buildings"):bc+=1
	k(bc==12)
	for bn in ["TownhouseA","TownhouseB","TownhouseC","CountingHouse","BathHouse","GardenSquare","Chapel","Stable","WatchPost","WineCellar","Tailor","GateHouse"]:
		k(qn.has_node(bn))
	ah(nw,["district_spawn_table","in_spawn_table","boss_rotation","select_boss"])
	ah(psd,["room_count","has_room","entrance_count","open_gate"])
	ah(pe,["has_enemy","has_elite","gaoler_swing_damage","swarm_on_death"])
	ah(au,["music_for","play_click","on_district_entered"])
	k(ft.place_count()==10 and ft.all_place_count()==16 and ft.has_any_place("glass_harbour") and ft.has_any_place("sunken_abbey") and ft.has_any_place("prison_sewers"))
	k(icons.get_child_count()==ft.all_place_count())
	var iok=true
	for x in icons.get_children():
		if not (x is Button) or x.tooltip_text.strip_edges()=="" or not x.has_meta("district_id"):iok=false
	k(iok)
	pr(icons,"TravelBtn_noble_quarter")
	k(not m.visible and nt.last_travel_district=="noble_quarter" and near(nt.ARRIVALS["noble_quarter"]))
	for o in ["glass_harbour","sunken_abbey"]:
		m.visible=true;pr(m,"RoutesRow/RouteBtn_%s_noble_quarter"%o)
		k(nt.last_route==o+"->noble_quarter" and q.last_travel==o)
	g.coin=20;m.visible=true;pr(m,"CarriageRow/CarriageBtn_glass_harbour")
	k(g.coin==5 and nt.last_carriage_destination=="glass_harbour" and near(nt.ARRIVALS["glass_harbour"]))
	key(KEY_M);await st()
	var mv=m.visible
	key(KEY_M);await st()
	k(mv and not m.visible)
	k(nw.district_spawn_table("noble_quarter").size()==3 and nw.district_spawn_table("prison_sewers").size()==2 and game.has_node("Enemy_duelist"))
	for id in ["duelist","poisoner","herald"]:
		k(nw.in_spawn_table("noble_quarter",id) and game.has_node("NobleSpawn_"+id) and NobleEnemies.has_elite(id) and NobleEnemies.elite_sign(id)!="")
	k(nw.boss_rotation().has("Master of Coin") and nw.rotate_boss()=="Prison Warden" and nw.select_boss("Master of Coin"))
	m.visible=true;pr(m,"BossArenaBtn")
	var ar=game.get_node(nw.arena_node_path())
	var bo=ar.get_node_or_null("MasterOfCoinBoss")
	k(bo!=null and not m.visible and near(ar.global_position+Vector3(0,1,4)) and bo.get_meta("boss_name")=="Master of Coin")
	for d in [80.0,80.0,80.0,100.0]:mo.take_damage(d)
	k(mo.defeated and mo.unique_drop_item()=="masters_ledger")
	k(hasall(pm,["Panel/CompanionsBtn","Panel/JournalBtn","Panel/MapBtn"]) and tip.call(pm))
	pr(pm,"Panel/CompanionsBtn");k(cs.visible and tip.call(cs))
	for cid in cu.COMPANIONS:
		k(hasall(cs,["AbilityBtn_"+cid,"RelicBtn_%s_1"%cid,"RelicBtn_%s_2"%cid,"RelicBtn_%s_3"%cid]))
	cu.reset();g.coin=200;pr(cs,"AbilityBtn_lyra")
	k(g.coin==160 and cu.is_unlocked("lyra") and FileAccess.file_exists("user://companion_upgrades.json"))
	for x in [[1,135,1,"bronze"],[2,85,2,"silver"],[3,85,2,"silver"]]:
		pr(cs,"RelicBtn_lyra_%d"%x[0]);k(g.coin==x[1] and cu.gear_tier("lyra")==x[2] and cu.tier_name("lyra")==x[3])
	g.coin=200;pr(cs,"RelicBtn_lyra_3")
	k(g.coin==100 and cu.gear_tier("lyra")==3 and cu.gear_bonus("lyra")==18)
	g.coin=40;k(CompanionUpgradeScreen.buy_ability("rivercamp") and g.coin==0 and cu.is_unlocked("rivercamp"))
	cu.reset();k(not cu.is_unlocked("lyra") and cu.load_state() and cu.is_unlocked("lyra") and cu.gear_tier("lyra")==3)
	pr(cs,"CloseCompanionsBtn");k(not cs.visible)
	var jp=hud.get_node_or_null("Piece42Journal")
	k(jp!=null and not jp.visible and tip.call(hud) and tip.call(jp))
	g.active_quests=["Main: Noble quest 1","Main: Prison quest 1","Main: Sunken Abbey"];g.completed_quests=[]
	pr(pm,"Panel/JournalBtn")
	var jt=jp.get_node("JournalText").text
	k(jp.visible and JournalMapUi.is_journal_open() and jt.contains("Main: Prison quest 1"))
	pr(jp,"CloseJournalBtn");k(not jp.visible)
	key(KEY_J);await st()
	var jo=jp.visible
	key(KEY_J);await st()
	k(jo and not jp.visible and not JournalMapUi.is_journal_open())
	pr(pm,"Panel/MapBtn");k(m.visible);MapScreen.close()
	var banner=hud.get_node_or_null("FestivalBanner")
	k(banner!=null and not banner.visible)
	NobleFestival.reset();NobleFestival.tick(NobleFestival.DAY_LENGTH);await st()
	k(NobleFestival.day==2 and banner.visible and banner.text.contains("MARKET DAY"))
	NobleFestival.close_festival();await st()
	var ps=game.get_node_or_null("PrisonSewers")
	k(ps!=null and psd.room_count()==10)
	for rn in ["CellBlock","Yard","WardensOffice","Kitchens","DrainMouth","SewerTunnelA","SewerTunnelB","SewerTunnelC","Cistern","SluiceGate"]:
		k(psd.has_room(rn) and ps.has_node(rn))
	var rc=0
	for ch in ps.get_children():
		if ch.is_in_group("prison_sewer_rooms"):rc+=1
	k(rc==10 and psd.entrance_count()==2 and hasall(ps,["NobleGate","UndercityGate"]))
	k(psd.connects_to_noble_quarter() and psd.connects_to_undercity() and psd.travel_from_noble_quarter() and psd.travel_from_undercity())
	var gate=psd.gate_node(game)
	k(gate!=null and psd.gate_is_locked(game))
	g.inventory.erase("sewer_gate_key")
	k(not psd.has_gate_key() and not psd.open_gate(game))
	g.inventory["sewer_gate_key"]=1
	k(psd.open_gate(game) and not psd.gate_is_locked(game))
	m.visible=true;pr(icons,"TravelBtn_prison_sewers")
	k(nt.last_travel_district=="prison_sewers" and near(nt.ARRIVALS["prison_sewers"]))
	k(pe.enemy_count()==2 and pe.has_enemy("gaoler") and pe.has_enemy("sewer_swarm"))
	for eid in ["gaoler","sewer_swarm"]:
		k(pe.has_elite(eid) and pe.elite_sign(eid)!="")
	var gs=pe.stats("gaoler")
	k(float(gs["health"])>100 and float(gs["damage"])>15 and pe.gaoler_is_slow(gs["speed"]) and pe.gaoler_swing_damage(10.0,true)>10.0)
	var sw=pe.make_swarm()
	k(pe.swarm_on_death(sw)>0 and int(sw["split_left"])==0 and pe.swarm_on_death(sw)==0 and not bool(sw["alive"]))
	k(hasall(game,["PrisonSpawn_gaoler","PrisonSpawn_sewer_swarm"]))
	k(pe.boss_name()=="Tunnel Warden" and pe.boss_arena_path()=="PrisonSewers/Cistern/CisternArena" and pe.arena_exists_in(game))
	g.inventory.erase("sewer_gate_key");pe.reset();var pd=pe.defeat_mini_boss()
	k(pd.get("drop","")=="sewer_gate_key" and int(g.inventory.get("sewer_gate_key",0))==1)
	k(au.music_for("noble_quarter")=="city_ambient" and au.music_for("prison_sewers")=="night_wind")
	au.click_calls=0;au.open_calls=0;au.play_click();au.play_open()
	k(au.click_calls==1 and au.open_calls==1)
	for n in [m,pm,cs,jp,hud]:
		k(tip.call(n))
	k(au.missing_tooltips(pm).is_empty())
	Sound.shutdown()
	print("passed=%d failed=%d"%[passed,failed])
	if failed>0:get_tree().quit(1)
	else:get_tree().quit()
