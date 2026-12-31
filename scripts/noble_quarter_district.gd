extends Node
## Noble Quarter district pass: 12 buildings, three entrances, district travel
## links and a paid carriage service.

const DISTRICT_NAME: String = "NobleQuarter"
const CARRIAGE_COST: int = 15
const ENTRANCES: Array = ["CityGate", "HarbourGate", "AbbeyGate"]
const CARRIAGE_DESTS: Array = ["glass_harbour", "sunken_abbey", "salt_steps", "city_plaza"]
const BUILDINGS: Array = [
	{"name": "TownhouseA", "kind": "townhouse", "size": Vector3(6, 4, 5), "enterable": false},
	{"name": "TownhouseB", "kind": "townhouse", "size": Vector3(6, 4, 5), "enterable": false},
	{"name": "TownhouseC", "kind": "townhouse", "size": Vector3(6, 4, 5), "enterable": false},
	{"name": "CountingHouse", "kind": "counting_house", "size": Vector3(9, 5, 7), "enterable": true},
	{"name": "BathHouse", "kind": "bath_house", "size": Vector3(8, 4, 6), "enterable": true},
	{"name": "GardenSquare", "kind": "garden_square", "size": Vector3(10, 1, 10), "enterable": false},
	{"name": "Chapel", "kind": "chapel", "size": Vector3(8, 6, 6), "enterable": true},
	{"name": "Stable", "kind": "stable", "size": Vector3(8, 4, 6), "enterable": false},
	{"name": "WatchPost", "kind": "watch_post", "size": Vector3(5, 5, 5), "enterable": false},
	{"name": "WineCellar", "kind": "wine_cellar", "size": Vector3(7, 3, 6), "enterable": false},
	{"name": "Tailor", "kind": "tailor", "size": Vector3(6, 4, 5), "enterable": true},
	{"name": "GateHouse", "kind": "gatehouse", "size": Vector3(7, 5, 5), "enterable": false},
]

var built: bool = false
var last_travel: String = ""
var carriage_rides: int = 0
var entrances_built: Array = []

func building_count() -> int:
	return BUILDINGS.size()

func building_names() -> Array:
	var out: Array = []
	for b in BUILDINGS:
		out.append(str(b["name"]))
	return out

func has_building(bname: String) -> bool:
	return building_names().has(bname)

func building_kind(bname: String) -> String:
	for b in BUILDINGS:
		if str(b["name"]) == bname:
			return str(b["kind"])
	return ""

func names_of_kind(kind: String) -> Array:
	var out: Array = []
	for b in BUILDINGS:
		if str(b["kind"]) == kind:
			out.append(str(b["name"]))
	return out

func townhouse_count() -> int:
	return names_of_kind("townhouse").size()

func entrance_count() -> int:
	return ENTRANCES.size()

func has_entrance(ename: String) -> bool:
	return ENTRANCES.has(ename)

func _make_visual(parent: Node, bname: String, pos: Vector3, size: Vector3, enterable: bool) -> void:
	var body := StaticBody3D.new()
	body.name = bname
	body.position = pos
	body.add_to_group("noble_buildings")
	body.set_meta("enterable", enterable)
	body.set_meta("kind", building_kind(bname))
	parent.add_child(body)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = Vector3(0, size.y * 0.5, 0)
	body.add_child(col)
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.56, 0.48) if enterable else Color(0.5, 0.46, 0.42)
	mi.material_override = mat
	mi.position = Vector3(0, size.y * 0.5, 0)
	body.add_child(mi)
	if bname == "CountingHouse":
		var arena := Node3D.new()
		arena.name = "VaultArena"
		arena.set_meta("boss", "Master of Coin")
		body.add_child(arena)

func build(game: Node, root_name: String = DISTRICT_NAME, origin: Vector3 = Vector3.ZERO) -> bool:
	if game == null:
		return false
	if game.has_node(root_name):
		return false
	var district := Node3D.new()
	district.name = root_name
	district.position = origin
	district.add_to_group("noble_quarter")
	game.add_child(district)
	for i in BUILDINGS.size():
		var spec: Dictionary = BUILDINGS[i]
		var pos := Vector3(-60.0 + i * 10.0, 0.0, 0.0)
		_make_visual(district, str(spec["name"]), pos, spec["size"], bool(spec["enterable"]))
	entrances_built.clear()
	for ename in ENTRANCES:
		var area := Area3D.new()
		area.name = ename
		area.add_to_group("noble_entrances")
		district.add_child(area)
		entrances_built.append(ename)
	built = true
	return true

func connects_to_glass_harbour() -> bool:
	return true

func connects_to_sunken_abbey() -> bool:
	return true

func connects_to_salt_steps() -> bool:
	return true

func connects_to_prison() -> bool:
	return true

func travel_from_glass_harbour() -> bool:
	last_travel = "glass_harbour"
	return true

func travel_from_sunken_abbey() -> bool:
	last_travel = "sunken_abbey"
	return true

func travel_back() -> bool:
	last_travel = "city_plaza"
	return true

func carriage_cost() -> int:
	return CARRIAGE_COST

func carriage_destinations() -> Array:
	return CARRIAGE_DESTS.duplicate()

func pay_carriage(dest: String) -> bool:
	if not CARRIAGE_DESTS.has(dest):
		return false
	if GameManager.coin < CARRIAGE_COST:
		return false
	GameManager.coin -= CARRIAGE_COST
	carriage_rides += 1
	last_travel = dest
	return true
