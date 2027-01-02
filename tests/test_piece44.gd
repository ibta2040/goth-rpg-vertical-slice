extends Node
var p:=0
var f:=0
const W=preload("res://tests/test_piece44_world_checks.gd")
const R=preload("res://tests/test_piece44_progress_checks.gd")
const L=preload("res://tests/test_piece44_late_checks.gd")
func k(c:bool)->void:
	if c:p+=1
	else:f+=1;print("FAIL",p+f)
func n()->void:
	await get_tree().process_frame
func ah(x:Object,l:Array)->void:
	for y in l:k(x.has_method(y))
func _ready()->void:
	await n()
	var gf=GreyFens
	var gm=GameManager
	var iv=gm.inventory
	for m in ["district","weather","enemies","boss","quests","guide","crafting","loot","save"]:k(gf.has_module(m) and gf.mod(m)!=null)
	var d=gf.mod("district")
	var we=gf.mod("weather")
	var bo=gf.mod("boss")
	var qu=gf.mod("quests")
	var gu=gf.mod("guide")
	var cr=gf.mod("crafting")
	d.reset_door();iv.erase("fen_token");gm.active_quests=[];gm.completed_quests=[];gm.coin=0;gm.weapon_bonus=0;gm.armor_bonus=0
	qu.reset();gu.reset();bo.reset();cr.reset();we.restore_previous();Weather.set_weather("clear")
	var g=load("res://scenes/game.tscn").instantiate()
	add_child(g)
	await n();await n();await n()
	k(g.is_in_group("game") and g.has_node("GreyFens") and g.has_node("HUD/FenGuideBanterLabel") and gf.module_count()==9)
	var rooms=["fens_path","reed_maze","sunken_shrine","mud_hut_village","leech_pool","stilt_walk","drowned_chapel","witch_hollow","bog_heart","ferry_landing","old_sluice","mire_throne"]
	var w=W.new()
	var r=R.new()
	var l=L.new()
	for v in w.item1(g,rooms):k(v)
	for v in w.item2():k(v)
	for v in w.item3(g):k(v)
	for v in w.item4(g):k(v)
	d.reset_door()
	iv.erase("fen_token")
	for v in r.item5():k(v)
	for v in r.item6(g):k(v)
	for v in l.item7():k(v)
	for v in l.item8():k(v)
	ah(qu,["quest_count","main_count","side_count","requires_choice","choices","journal_act","later_line","hint"])
	ah(gu,["is_recruited","max_growth","growth_level","ability_unlocked","trigger_ability","ability_cooldown_left","banter_low","banter_high"])
	ah(cr,["tier","recipe_count","recipes","can_craft","craft","vendor_stock","restock","buy_item","price"])
	ah(gf.mod("save"),["save_version","migrate","default_fields","load_state","save_state","apply_to_modules","migrate_file"])
	ah(w,["item1","item2","item3","item4"])
	ah(r,["item5","item6"])
	ah(l,["item7","item8"])
	Sound.shutdown()
	print("passed=%d failed=%d"%[p,f])
	if f>0:get_tree().quit(1)
	else:get_tree().quit()
