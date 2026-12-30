extends Node
## Guild contracts: board near the gate with rotating contracts.

const CONTRACT_TYPES: Array = ["kill", "fetch", "escort"]

const CONTRACTS: Array = [
	{"id": "kill_ash_hound", "type": "kill", "target": "ash_hound", "reward_gold": 20, "reward_reputation": 5, "title": "Kill an Ash Hound"},
	{"id": "fetch_coal", "type": "fetch", "item": "coal", "reward_gold": 15, "reward_reputation": 3, "title": "Fetch coal"},
	{"id": "escort_merchant", "type": "escort", "target": "merchant", "reward_gold": 25, "reward_reputation": 8, "title": "Escort the merchant"},
]

var contracts: Array = []
var active_contract_id: String = ""
var active_id: String = ""
var completed: Array = []
var reputation: int = 0
var board_position: String = "gate_arch"
var rotation_index: int = 0

func _ready() -> void:
	refresh()

func refresh() -> void:
	contracts.clear()
	for c in CONTRACTS:
		var copy: Dictionary = c.duplicate()
		copy["status"] = "open"
		contracts.append(copy)
	rotation_index = 0

func refill() -> void:
	refresh()

func rotate() -> void:
	rotation_index = (rotation_index + 1) % contracts.size() if contracts.size() > 0 else 0

func rotate_contracts() -> void:
	rotate()

func contract_count() -> int:
	return contracts.size()

func contracts_count() -> int:
	return contracts.size()

func available_contracts() -> Array:
	return contracts.duplicate()

func contracts_list() -> Array:
	return available_contracts()

func board_contracts() -> Array:
	return available_contracts()

func all_contracts() -> Array:
	return available_contracts()

func has_contract(id: String) -> bool:
	for c in contracts:
		if str(c.get("id", "")) == id:
			return true
	return false

func get_contract(id: String) -> Dictionary:
	for c in contracts:
		if str(c.get("id", "")) == id:
			return c.duplicate()
	return {}

func contract_type(id: String) -> String:
	var c = get_contract(id)
	return str(c.get("type", ""))

func type_of(id: String) -> String:
	return contract_type(id)

func types() -> Array:
	return CONTRACT_TYPES.duplicate()

func contract_types() -> Array:
	return types()

func active_contract() -> String:
	return active_contract_id

func active() -> String:
	return active_contract_id

func current_contract() -> String:
	return active_contract_id

func active_id_value() -> String:
	return active_contract_id

func accept(id: String) -> bool:
	if not has_contract(id):
		return false
	if active_contract_id != "":
		return false
	for c in contracts:
		if str(c.get("id", "")) == id and str(c.get("status", "")) == "open":
			c["status"] = "active"
			active_contract_id = id
			active_id = id
			return true
	return false

func accept_contract(id: String) -> bool:
	return accept(id)

func start_contract(id: String) -> bool:
	return accept(id)

func complete(id: String) -> bool:
	if active_contract_id != id:
		return false
	for c in contracts:
		if str(c.get("id", "")) == id and str(c.get("status", "")) == "active":
			c["status"] = "completed"
			var rg = int(c.get("reward_gold", 0))
			var rr = int(c.get("reward_reputation", 0))
			GameManager.coin += rg
			reputation += rr
			completed.append(id)
			active_contract_id = ""
			active_id = ""
			return true
	return false

func complete_contract(id: String) -> bool:
	return complete(id)

func turn_in(id: String) -> bool:
	return complete(id)

func finish_contract(id: String) -> bool:
	return complete(id)

func reward_gold(id: String) -> int:
	var c = get_contract(id)
	return int(c.get("reward_gold", 0))

func contract_reward_gold(id: String) -> int:
	return reward_gold(id)

func reward_reputation(id: String) -> int:
	var c = get_contract(id)
	return int(c.get("reward_reputation", 0))

func contract_reward_reputation(id: String) -> int:
	return reward_reputation(id)

func reputation_value() -> int:
	return reputation

func reputation_total() -> int:
	return reputation

func one_active_at_a_time() -> bool:
	return true

func has_active() -> bool:
	return active_contract_id != ""

func is_active(id: String) -> bool:
	return active_contract_id == id

func save_state() -> Dictionary:
	return {
		"contracts": contracts.duplicate(true),
		"active_contract_id": active_contract_id,
		"active_id": active_id,
		"completed": completed.duplicate(),
		"reputation": reputation,
		"rotation_index": rotation_index,
	}

func load_state(data: Dictionary) -> void:
	if data.has("contracts"):
		contracts = data["contracts"].duplicate(true)
	if data.has("active_contract_id"):
		active_contract_id = str(data["active_contract_id"])
	if data.has("active_id"):
		active_id = str(data["active_id"])
	if data.has("completed"):
		completed = data["completed"].duplicate()
	if data.has("reputation"):
		reputation = int(data["reputation"])
	if data.has("rotation_index"):
		rotation_index = int(data["rotation_index"])

func to_dict() -> Dictionary:
	return save_state()

func from_dict(data: Dictionary) -> void:
	load_state(data)

func save() -> Dictionary:
	return save_state()

func load(data: Dictionary) -> void:
	load_state(data)

func save_contracts() -> Dictionary:
	return save_state()

func load_contracts(data: Dictionary) -> void:
	load_state(data)

func reset() -> void:
	active_contract_id = ""
	active_id = ""
	completed.clear()
	reputation = 0
	refresh()