extends Node
## Fast travel menu: lists known places by name.

const PLACES: Array = [
	{"id": "city_plaza", "name": "City Plaza"},
	{"id": "market_temple", "name": "Market Temple"},
	{"id": "docks", "name": "Harbour Docks"},
	{"id": "noble_quarter", "name": "Noble Quarter"},
	{"id": "undercity", "name": "Undercity"},
	{"id": "kiln_quarter", "name": "Kiln Quarter"},
	{"id": "lantern_row", "name": "Lantern Row"},
	{"id": "salt_steps", "name": "Salt Steps"},
	{"id": "old_mine", "name": "Old Mine"},
	{"id": "ashen_foothills", "name": "Ashen Foothills"},
]

const EXTRA_PLACES: Array = [
	{"id": "glass_harbour", "name": "Glass Harbour"},
	{"id": "sunken_abbey", "name": "Sunken Abbey"},
	{"id": "prison_sewers", "name": "Prison and Sewers"},
	{"id": "white_keep", "name": "The White Keep"},
	{"id": "grey_fens", "name": "The Grey Fens"},
	{"id": "ironhold", "name": "Ironhold"},
]
const ROUTES: Dictionary = {
	"glass_harbour": ["noble_quarter", "sunken_abbey", "prison_sewers", "grey_fens"],
	"sunken_abbey": ["noble_quarter", "glass_harbour", "prison_sewers"],
	"noble_quarter": ["glass_harbour", "sunken_abbey", "prison_sewers", "white_keep", "city_plaza", "salt_steps", "undercity"],
	"undercity": ["prison_sewers", "noble_quarter"],
	"prison_sewers": ["noble_quarter", "undercity", "white_keep", "glass_harbour", "sunken_abbey"],
	"white_keep": ["noble_quarter", "prison_sewers"],
	"city_plaza": ["noble_quarter"],
	"salt_steps": ["noble_quarter"],
	"grey_fens": ["glass_harbour", "rivercamp", "ironhold"],
	"rivercamp": ["grey_fens"],
	"ironhold": ["grey_fens", "old_mine"],
	"old_mine": ["ironhold"],
}

var is_open: bool = false
var selected_id: String = ""

func place_count() -> int:
	return PLACES.size()

func places() -> Array:
	return PLACES.duplicate(true)

func place_names() -> Array:
	var out: Array = []
	for p in PLACES:
		out.append(str(p.get("name", "")))
	return out

func has_place(id: String) -> bool:
	return _find(id) != {}

func _find(id: String) -> Dictionary:
	for p in PLACES:
		if str(p.get("id", "")) == id:
			return p
	return {}

func name_for(id: String) -> String:
	return str(_find(id).get("name", ""))

func id_for_name(name: String) -> String:
	for p in PLACES:
		if str(p.get("name", "")) == name:
			return str(p.get("id", ""))
	return ""

func open() -> bool:
	is_open = true
	return true

func close() -> bool:
	is_open = false
	return true

func toggle() -> bool:
	is_open = not is_open
	return is_open

func is_menu_open() -> bool:
	return is_open

func select(id: String) -> bool:
	if not has_place(id):
		return false
	selected_id = id
	return true

func selected() -> String:
	return selected_id

func selected_name() -> String:
	return name_for(selected_id)

func display_list() -> Array:
	var out: Array = []
	for p in PLACES:
		out.append(str(p.get("name", "")))
	return out

func menu_text() -> String:
	return "\n".join(display_list())

func all_places() -> Array:
	var out: Array = PLACES.duplicate(true)
	out.append_array(EXTRA_PLACES.duplicate(true))
	return out

func all_place_count() -> int:
	return PLACES.size() + EXTRA_PLACES.size()

func _find_extra(id: String) -> Dictionary:
	for p in EXTRA_PLACES:
		if str(p.get("id", "")) == id:
			return p
	return {}

func has_any_place(id: String) -> bool:
	return _find(id) != {} or _find_extra(id) != {}

func name_for_any(id: String) -> String:
	var p: Dictionary = _find(id)
	if p == {}:
		p = _find_extra(id)
	return str(p.get("name", ""))

func routes_from(origin: String) -> Array:
	return ROUTES.get(origin, []).duplicate()

func route_allowed(origin: String, destination: String) -> bool:
	return routes_from(origin).has(destination)

func travel_to_any(id: String) -> bool:
	if not has_any_place(id):
		return false
	selected_id = id
	close()
	return true

func travel_to(id: String) -> bool:
	if not select(id):
		return false
	close()
	return true

func reset() -> void:
	is_open = false
	selected_id = ""
