extends Node
## Piece 42 travel routing, carriage from the map and district arrivals.

const ARRIVALS: Dictionary = {
	"city_plaza": Vector3(0.0, 1.0, 8.0),
	"market_temple": Vector3(10.0, 0.2, -8.0),
	"docks": Vector3(15.0, 1.0, 15.0),
	"noble_quarter": Vector3(100.0, 0.2, 12.0),
	"undercity": Vector3(0.0, 0.2, 60.0),
	"kiln_quarter": Vector3(-25.0, 0.2, 60.0),
	"lantern_row": Vector3(25.0, 0.2, 60.0),
	"salt_steps": Vector3(60.0, 0.2, 60.0),
	"old_mine": Vector3(-60.0, 0.2, 60.0),
	"ashen_foothills": Vector3(80.0, 0.2, 80.0),
	"glass_harbour": Vector3(120.0, 0.2, 60.0),
	"sunken_abbey": Vector3(120.0, 0.2, 90.0),
	"prison_sewers": Vector3(148.0, 0.2, -22.0),
	"white_keep": Vector3(200.0, 0.2, 30.0),
	"grey_fens": Vector3(274.0, 0.2, 48.0),
	"ironhold": Vector3(334.0, 0.2, 48.0),
}

var last_carriage_destination: String = ""
var last_route: String = ""
var last_travel_district: String = ""
var last_origin: String = ""

func arrivals() -> Dictionary:
	return ARRIVALS.duplicate()

func route_allowed(origin: String, destination: String) -> bool:
	return FastTravelMenu.route_allowed(origin, destination)

func travel_menu_from(origin: String) -> Array:
	var out: Array = []
	for dest in FastTravelMenu.routes_from(origin):
		var d: String = str(dest)
		if d == "noble_quarter" or FastTravelMenu.has_any_place(d):
			out.append({"id": d, "name": FastTravelMenu.name_for_any(d)})
	return out

func travel_to(destination: String) -> bool:
	if not FastTravelMenu.has_any_place(destination) or not ARRIVALS.has(destination):
		return false
	FastTravelMenu.travel_to_any(destination)
	last_travel_district = destination
	_move_player(ARRIVALS[destination])
	NobleUiAudio.on_district_entered(destination)
	NobleUiAudio.play_open()
	return true

func travel_from(origin: String, destination: String) -> bool:
	if not route_allowed(origin, destination):
		return false
	last_origin = origin
	if destination == "noble_quarter":
		if origin == "glass_harbour":
			NobleQuarterDistrict.travel_from_glass_harbour()
		elif origin == "sunken_abbey":
			NobleQuarterDistrict.travel_from_sunken_abbey()
	elif destination == "prison_sewers":
		if origin == "noble_quarter":
			PrisonSewerDistrict.travel_from_noble_quarter()
		elif origin == "undercity":
			PrisonSewerDistrict.travel_from_undercity()
	elif destination == "white_keep":
		if origin == "noble_quarter":
			WhiteKeep.travel_from_noble_quarter()
		elif origin == "prison_sewers":
			WhiteKeep.travel_from_prison_gate()
	elif destination == "grey_fens":
		if origin == "glass_harbour":
			GreyFens.travel_from_glass_harbour()
		elif origin == "rivercamp":
			GreyFens.travel_from_rivercamp()
		elif origin == "ironhold":
			GreyFens.travel_from_ironhold()
	elif destination == "ironhold":
		if origin == "grey_fens":
			Ironhold.travel_from_grey_fens()
		elif origin == "old_mine":
			Ironhold.travel_from_old_mine()
	last_route = origin + "->" + destination
	return travel_to(destination)

func use_carriage(destination: String) -> bool:
	if not NobleQuarterDistrict.CARRIAGE_DESTS.has(destination):
		return false
	if GameManager.coin < NobleQuarterDistrict.carriage_cost():
		return false
	if not NobleQuarterDistrict.pay_carriage(destination):
		return false
	last_carriage_destination = destination
	move_to_arrival(destination)
	NobleUiAudio.on_district_entered(destination)
	NobleUiAudio.play_open()
	return true

func move_to_arrival(destination: String) -> bool:
	if not ARRIVALS.has(destination):
		return false
	last_travel_district = destination
	_move_player(ARRIVALS[destination])
	return true

func _move_player(pos: Vector3) -> void:
	var players: Array = get_tree().get_nodes_in_group("player")
	if players.size() > 0 and players[0] is Node3D:
		(players[0] as Node3D).global_position = pos
