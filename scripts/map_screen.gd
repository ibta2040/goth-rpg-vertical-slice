extends Node
## Piece 42 map screen: district icons, travel buttons, carriage and boss arena.

const ICONS: Dictionary = {
	"city_plaza": "PLAZA",
	"market_temple": "TEMPLE",
	"docks": "DOCKS",
	"noble_quarter": "NOBLE",
	"undercity": "UNDER",
	"kiln_quarter": "KILN",
	"lantern_row": "LANTERN",
	"salt_steps": "SALT",
	"old_mine": "MINE",
	"ashen_foothills": "ASHEN",
	"glass_harbour": "GLASS",
	"sunken_abbey": "ABBEY",
	"prison_sewers": "PRISON",
	"white_keep": "KEEP",
	"grey_fens": "FENS",
	"ironhold": "IRON",
}

var current_district: String = "city_plaza"
var last_traveled: String = ""
var attached_huds: Dictionary = {}

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_scan")

func _scan() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		_attach(g)

func _on_node_added(node: Node) -> void:
	if node is Node3D:
		call_deferred("_try_attach", node)

func _try_attach(node: Node) -> void:
	if is_instance_valid(node) and node.is_inside_tree() and node.is_in_group("game"):
		_attach(node)

func _attach(game: Node) -> void:
	var hud = game.get_node_or_null("HUD")
	if hud == null:
		return
	if attached_huds.has(hud.get_instance_id()):
		return
	attached_huds[hud.get_instance_id()] = true
	if hud.has_node("Piece42MapScreen"):
		return
	_build(hud, game)

func icon_for(id: String) -> String:
	return str(ICONS.get(id, "MAP"))

func _build(hud: Node, game: Node) -> void:
	var screen := Control.new()
	screen.name = "Piece42MapScreen"
	screen.visible = false
	screen.process_mode = Node.PROCESS_MODE_ALWAYS
	screen.position = Vector2(160, 60)
	screen.size = Vector2(920, 600)
	hud.add_child(screen)
	var bg := ColorRect.new()
	bg.name = "MapBackground"
	bg.color = Color(0.06, 0.07, 0.1, 0.92)
	bg.size = Vector2(920, 600)
	screen.add_child(bg)
	var title := Label.new()
	title.name = "MapTitle"
	title.text = "Map"
	title.position = Vector2(16, 10)
	screen.add_child(title)
	var marker := Label.new()
	marker.name = "TrackedMarker"
	marker.position = Vector2(180, 10)
	marker.text = JournalMapPass.marker_text()
	screen.add_child(marker)
	var grid := GridContainer.new()
	grid.name = "DistrictIcons"
	grid.columns = 4
	grid.position = Vector2(16, 44)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	screen.add_child(grid)
	for p in FastTravelMenu.all_places():
		var id: String = str(p.get("id", ""))
		var nm: String = str(p.get("name", id))
		var btn := Button.new()
		btn.name = "TravelBtn_" + id
		btn.text = icon_for(id) + " " + nm
		btn.tooltip_text = "Travel to " + nm
		btn.custom_minimum_size = Vector2(205, 34)
		btn.set_meta("district_id", id)
		btn.set_meta("is_icon", true)
		btn.pressed.connect(_on_travel_pressed.bind(id))
		grid.add_child(btn)
	var routes_lbl := Label.new()
	routes_lbl.name = "RoutesTitle"
	routes_lbl.text = "Travel routes"
	routes_lbl.position = Vector2(16, 295)
	screen.add_child(routes_lbl)
	var routes_row := HBoxContainer.new()
	routes_row.name = "RoutesRow"
	routes_row.position = Vector2(16, 320)
	screen.add_child(routes_row)
	for pair in [["glass_harbour", "noble_quarter"], ["sunken_abbey", "noble_quarter"], ["noble_quarter", "prison_sewers"], ["undercity", "prison_sewers"], ["noble_quarter", "white_keep"], ["prison_sewers", "white_keep"], ["glass_harbour", "grey_fens"], ["grey_fens", "glass_harbour"]]:
		var origin: String = str(pair[0])
		var dest: String = str(pair[1])
		var rbtn := Button.new()
		rbtn.name = "RouteBtn_%s_%s" % [origin, dest]
		rbtn.text = "%s -> %s" % [FastTravelMenu.name_for_any(origin), FastTravelMenu.name_for_any(dest)]
		rbtn.tooltip_text = "Travel from %s to %s" % [FastTravelMenu.name_for_any(origin), FastTravelMenu.name_for_any(dest)]
		rbtn.pressed.connect(_on_route_pressed.bind(origin, dest))
		routes_row.add_child(rbtn)
	var car_lbl := Label.new()
	car_lbl.name = "CarriageTitle"
	car_lbl.text = "Carriage (%d gold)" % NobleQuarterDistrict.carriage_cost()
	car_lbl.position = Vector2(16, 366)
	screen.add_child(car_lbl)
	var car_row := HBoxContainer.new()
	car_row.name = "CarriageRow"
	car_row.position = Vector2(16, 392)
	screen.add_child(car_row)
	for dest in NobleQuarterDistrict.CARRIAGE_DESTS:
		var cbtn := Button.new()
		cbtn.name = "CarriageBtn_" + str(dest)
		cbtn.text = "Carriage: %s" % FastTravelMenu.name_for_any(str(dest))
		cbtn.tooltip_text = "Pay %d gold for the carriage to %s" % [NobleQuarterDistrict.carriage_cost(), FastTravelMenu.name_for_any(str(dest))]
		cbtn.pressed.connect(_on_carriage_pressed.bind(str(dest)))
		car_row.add_child(cbtn)
	var arena_btn := Button.new()
	arena_btn.name = "BossArenaBtn"
	arena_btn.text = "Counting House: Master of Coin arena"
	arena_btn.tooltip_text = "Enter the counting house vault arena and face the Master of Coin"
	arena_btn.position = Vector2(16, 440)
	arena_btn.pressed.connect(_on_arena_pressed)
	screen.add_child(arena_btn)
	var close_btn := Button.new()
	close_btn.name = "CloseMapBtn"
	close_btn.text = "Close Map"
	close_btn.tooltip_text = "Close the map screen"
	close_btn.position = Vector2(16, 484)
	close_btn.pressed.connect(_on_close_pressed)
	screen.add_child(close_btn)

func screen_for_game() -> Control:
	var game = NobleWiring.current_game()
	if game == null:
		return null
	var hud = game.get_node_or_null("HUD")
	if hud == null:
		return null
	return hud.get_node_or_null("Piece42MapScreen") as Control

func is_map_open() -> bool:
	var s: Control = screen_for_game()
	return s != null and s.visible

func open() -> bool:
	var s: Control = screen_for_game()
	if s == null:
		return false
	s.visible = true
	refresh_marker()
	NobleUiAudio.play_open()
	return true

func close() -> bool:
	var s: Control = screen_for_game()
	if s == null:
		return false
	s.visible = false
	return true

func toggle_map() -> bool:
	if is_map_open():
		close()
		return false
	open()
	return is_map_open()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		if screen_for_game() != null:
			toggle_map()
			get_viewport().set_input_as_handled()

func refresh_marker() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		var s = g.get_node_or_null("HUD/Piece42MapScreen")
		if s == null:
			continue
		var lbl = s.get_node_or_null("TrackedMarker")
		if lbl != null:
			var txt: String = JournalMapPass.marker_text()
			if txt == "":
				txt = "No tracked quest"
			lbl.text = txt

func travel_to(id: String) -> bool:
	if not FastTravelMenu.has_any_place(id):
		return false
	var prev: String = current_district
	if not NobleTravel.travel_to(id):
		return false
	current_district = id
	last_traveled = id
	if id == "prison_sewers":
		if prev == "undercity":
			PrisonSewerDistrict.travel_from_undercity()
		else:
			PrisonSewerDistrict.travel_from_noble_quarter()
	elif id == "white_keep":
		if prev == "prison_sewers":
			WhiteKeep.travel_from_prison_gate()
		else:
			WhiteKeep.travel_from_noble_quarter()
	elif id == "grey_fens":
		GreyFens.travel_from_glass_harbour()
	elif id == "ironhold":
		Ironhold.travel_from_grey_fens()
	close()
	return true

func _on_travel_pressed(id: String) -> void:
	NobleUiAudio.play_click()
	travel_to(id)

func _on_route_pressed(origin: String, dest: String) -> void:
	NobleUiAudio.play_click()
	if NobleTravel.travel_from(origin, dest):
		current_district = dest
		last_traveled = dest
		close()

func _on_carriage_pressed(dest: String) -> void:
	NobleUiAudio.play_click()
	if NobleTravel.use_carriage(dest):
		current_district = dest
		last_traveled = dest
		close()

func _on_arena_pressed() -> void:
	NobleUiAudio.play_click()
	var game = NobleWiring.current_game()
	if NobleWiring.enter_boss_arena(game):
		current_district = "noble_quarter"
		close()

func _on_close_pressed() -> void:
	NobleUiAudio.play_click()
	close()
