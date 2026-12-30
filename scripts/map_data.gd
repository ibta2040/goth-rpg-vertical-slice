extends Node
## Shared map room data for every district.

const ROOMS: Array = [
	{"name": "Sewers", "district": "undercity", "position": Vector3(30, -6, 0), "size": Vector2(60, 40)},
	{"name": "Prison", "district": "undercity", "position": Vector3(30, -6, 30), "size": Vector2(50, 40)},
	{"name": "PumpRoom", "district": "undercity", "position": Vector3(50, -6, 12), "size": Vector2(16, 12)},
	{"name": "WardenRoom", "district": "undercity", "position": Vector3(12, -6, 18), "size": Vector2(16, 12)},
	{"name": "BossRoom", "district": "undercity", "position": Vector3(48, -6, 42), "size": Vector2(16, 12)},
	{"name": "MarketTemple", "district": "city", "position": Vector3(0, 0, 55), "size": Vector2(60, 44)},
	{"name": "NobleQuarter", "district": "city", "position": Vector3(0, 0, 0), "size": Vector2(80, 80)},
	{"name": "Castle", "district": "city", "position": Vector3(0, 0, -20), "size": Vector2(30, 30)},
	{"name": "HarbourPier", "district": "harbour", "position": Vector3(0, 0, 120), "size": Vector2(20, 60)},
	{"name": "HarbourWarehouse", "district": "harbour", "position": Vector3(20, 0, 120), "size": Vector2(30, 30)},
	{"name": "HarbourCranes", "district": "harbour", "position": Vector3(-20, 0, 120), "size": Vector2(20, 20)},
	{"name": "HarbourTavern", "district": "harbour", "position": Vector3(0, 0, 150), "size": Vector2(16, 12)},
	{"name": "HarbourShop", "district": "harbour", "position": Vector3(20, 0, 150), "size": Vector2(16, 12)},
	{"name": "HarbourOffice", "district": "harbour", "position": Vector3(-20, 0, 150), "size": Vector2(16, 12)},
	{"name": "HarbourHouse1", "district": "harbour", "position": Vector3(0, 0, 170), "size": Vector2(12, 12)},
	{"name": "HarbourHouse2", "district": "harbour", "position": Vector3(20, 0, 170), "size": Vector2(12, 12)},
	{"name": "HarbourHouse3", "district": "harbour", "position": Vector3(-20, 0, 170), "size": Vector2(12, 12)},
	{"name": "HarbourGate", "district": "harbour", "position": Vector3(0, 0, 100), "size": Vector2(10, 10)},
]

const FAST_TRAVEL_POINTS: Array = [
	{"name": "CityDoor", "district": "undercity", "position": Vector3(5, 0, 0)},
	{"name": "SewerLadder", "district": "undercity", "position": Vector3(30, -6, 0)},
	{"name": "HarbourGate", "district": "harbour", "position": Vector3(0, 0, 100)},
]

func room_count() -> int:
	return ROOMS.size()

func rooms_for(district: String) -> Array:
	var result: Array = []
	for room in ROOMS:
		if str(room.get("district", "")) == district:
			result.append(room)
	return result
