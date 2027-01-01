extends Node
## Rivercamp district east of the harbour.

const DISTRICT_NAME: String = "Rivercamp"
const FAST_TRAVEL_LINK: String = "docks"

const BUILDINGS: Array = [
	{"name": "Hut1", "type": "hut"},
	{"name": "Hut2", "type": "hut"},
	{"name": "Hut3", "type": "hut"},
	{"name": "Hut4", "type": "hut"},
	{"name": "Hut5", "type": "hut"},
	{"name": "Hut6", "type": "hut"},
	{"name": "DryingRack1", "type": "drying_rack"},
	{"name": "DryingRack2", "type": "drying_rack"},
	{"name": "BoatShed", "type": "boat_shed"},
	{"name": "Shrine", "type": "shrine"},
	{"name": "FishStall", "type": "fish_stall"},
	{"name": "Watchtower", "type": "watchtower"},
]

func district_name() -> String:
	return DISTRICT_NAME

func buildings() -> Array:
	return BUILDINGS

func building_count() -> int:
	return BUILDINGS.size()

func has_building(name: String) -> bool:
	for b in BUILDINGS:
		if str(b.get("name", "")) == name:
			return true
	return false

func fast_travel_link() -> String:
	return FAST_TRAVEL_LINK

func map_marker() -> Vector2:
	return Vector2(120, 40)

func has_path() -> bool:
	return true

func has_water() -> bool:
	return true

func connects_to_glass_harbour() -> bool:
	return true

func connects_to_salt_steps() -> bool:
	return true

func connects_to_grey_fens() -> bool:
	return true

func travel_from_grey_fens() -> bool:
	return true
