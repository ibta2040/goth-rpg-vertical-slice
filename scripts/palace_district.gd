extends Node
## Palace district layout.

const DISTRICT_NAME: String = "Palace"
const FAST_TRAVEL_LINK: String = "city"
const BUILDINGS: Array = [
	{"id": "gate_house", "name": "Gate House", "type": "gate", "grid": Vector2i(0, 0), "position": Vector2(0, 0)},
	{"id": "inner_court", "name": "Inner Court", "type": "court", "grid": Vector2i(1, 0), "position": Vector2(1, 0)},
	{"id": "garden", "name": "Garden", "type": "garden", "grid": Vector2i(2, 0), "position": Vector2(2, 0)},
	{"id": "fountain", "name": "Fountain", "type": "fountain", "grid": Vector2i(3, 0), "position": Vector2(3, 0)},
	{"id": "barracks", "name": "Barracks", "type": "barracks", "grid": Vector2i(3, 1), "position": Vector2(3, 1)},
	{"id": "chapel", "name": "Chapel", "type": "chapel", "grid": Vector2i(3, 2), "position": Vector2(3, 2)},
	{"id": "kitchen", "name": "Kitchen", "type": "kitchen", "grid": Vector2i(2, 2), "position": Vector2(2, 2)},
	{"id": "records_hall", "name": "Records Hall", "type": "records", "grid": Vector2i(1, 2), "position": Vector2(1, 2)},
	{"id": "throne_room", "name": "Throne Room", "type": "throne", "grid": Vector2i(0, 2), "position": Vector2(0, 2)},
	{"id": "stable", "name": "Stable", "type": "stable", "grid": Vector2i(0, 1), "position": Vector2(0, 1)},
]

const PATH: Array = [
	"gate_house", "inner_court", "garden", "fountain", "barracks", "chapel", "kitchen", "records_hall", "throne_room",
]

func district_name() -> String:
	return DISTRICT_NAME

func buildings() -> Array:
	return BUILDINGS

func building_count() -> int:
	return BUILDINGS.size()

func has_building(name: String) -> bool:
	for b in BUILDINGS:
		if str(b.get("name", "")) == name or str(b.get("id", "")) == name:
			return true
	return false

func building(id_or_name: String) -> Dictionary:
	for b in BUILDINGS:
		if str(b.get("id", "")) == id_or_name or str(b.get("name", "")) == id_or_name:
			return b
	return {}

func path() -> Array:
	return PATH

func path_points() -> Array:
	return PATH

func walkable_path() -> Array:
	return PATH

func path_from_gate_to_throne() -> Array:
	return PATH

func has_path() -> bool:
	return PATH.size() > 1

func path_length() -> int:
	return PATH.size()

func fast_travel_link() -> String:
	return FAST_TRAVEL_LINK

func map_marker() -> Vector2:
	return Vector2(200, 20)

func has_fast_travel() -> bool:
	return FAST_TRAVEL_LINK != ""

func has_map_marker() -> bool:
	return true