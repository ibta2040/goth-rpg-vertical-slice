extends Node
## Formal duels.

const SAVE_PATH := "user://duel.json"
const SAVE_VERSION := 1
const DUELS: Dictionary = {
	"noble_quarter_duel": {"rival": "Countess Vane", "location": "noble_quarter", "rounds": 3, "no_potions": true, "reward_gold": 25},
	"salt_steps_duel": {"rival": "Pass Raider Chief", "location": "salt_steps", "rounds": 3, "no_potions": true, "reward_gold": 30},
}
const ROUNDS: int = 3

var active_duel: String = ""
var round_wins: int = 0
var round_losses: int = 0
var outcome: String = ""
var completed: Dictionary = {}

func _ready() -> void:
	load_state()

func duel_count() -> int:
	return DUELS.size()

func duels() -> Array:
	return DUELS.keys()

func has_duel(id: String) -> bool:
	return DUELS.has(id)

func rival(id: String) -> String:
	if not DUELS.has(id):
		return ""
	return str(DUELS[id].get("rival", ""))

func location(id: String) -> String:
	if not DUELS.has(id):
		return ""
	return str(DUELS[id].get("location", ""))

func rounds(id: String) -> int:
	if not DUELS.has(id):
		return 0
	return int(DUELS[id].get("rounds", ROUNDS))

func no_potions(id: String) -> bool:
	if not DUELS.has(id):
		return true
	return bool(DUELS[id].get("no_potions", true))

func rules(id: String) -> Dictionary:
	if not DUELS.has(id):
		return {}
	return {"rounds": rounds(id), "no_potions": no_potions(id)}

func start_duel(id: String) -> bool:
	if not DUELS.has(id):
		return false
	if active_duel != "":
		return false
	active_duel = id
	round_wins = 0
	round_losses = 0
	outcome = ""
	return true

func round_win() -> void:
	if active_duel == "":
		return
	round_wins += 1
	_check_result()

func round_loss() -> void:
	if active_duel == "":
		return
	round_losses += 1
	_check_result()

func _check_result() -> void:
	var total: int = round_wins + round_losses
	if total < ROUNDS:
		return
	if round_wins > round_losses:
		outcome = "win"
		GameManager.coin += int(DUELS[active_duel].get("reward_gold", 0))
	else:
		outcome = "loss"
	completed[active_duel] = outcome
	active_duel = ""
	save_state()

func resolve() -> String:
	return outcome

func result() -> String:
	return outcome

func duel_outcome() -> String:
	return outcome

func is_complete() -> bool:
	return outcome != ""

func save_state() -> void:
	var data: Dictionary = {"save_version": SAVE_VERSION, "completed": completed.duplicate(), "outcome": outcome}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return true
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	var raw = d.get("completed", {})
	completed.clear()
	if typeof(raw) == TYPE_DICTIONARY:
		for k in raw.keys():
			completed[str(k)] = str(raw[k])
	outcome = str(d.get("outcome", ""))
	return true

func reset() -> void:
	active_duel = ""
	round_wins = 0
	round_losses = 0
	outcome = ""
	completed.clear()
	save_state()