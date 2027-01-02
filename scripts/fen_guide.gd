extends Node
## Piece 44 Fen Guide companion, fifth companion route. Recruit quest, Reed Step
## short dash with saved cooldown, two growth levels and 12-room loyalty banter.

const COMPANION_ID: String = "fen_guide"
const COMPANION_NAME: String = "Fen Guide"
const RECRUIT_QUEST_NAME: String = "Side: The Fen Guide"
const RECRUIT_STEPS: Array = [
	"Find the Fen Guide at the mud hut village",
	"Gather reeds in the reed maze",
	"Meet the Fen Guide at the ferry landing",
]
const ABILITY_NAME: String = "Reed Step"
const ABILITY_ID: String = "fen_guide_reed_step"
const MAX_GROWTH: int = 2
const LOYALTY_HIGH: int = 5
const MAX_LOYALTY: int = 10
const BASE_COOLDOWN: float = 14.0
const BASE_DASH: float = 3.5
const DASH_TIME: float = 0.25
const SAVE_PATH: String = "user://fen_guide.json"
const B = preload("res://scripts/fen_guide_banter.gd")

var recruited: bool = false
var loyalty: int = 0
var growth: int = 0
var cooldown_left: float = 0.0
var dash_active: bool = false
var dash_timer: float = 0.0
var dash_facing: Vector3 = Vector3.FORWARD
var quest_active: bool = false
var quest_step: int = 0
var quest_completed: bool = false
var attached_games: Dictionary = {}
var hud_labels: Dictionary = {}

func _ready() -> void:
	load_state()

func attach(game: Node) -> void:
	if game == null or attached_games.has(game.get_instance_id()):
		return
	attached_games[game.get_instance_id()] = true
	var hud = game.get_node_or_null("HUD")
	if hud == null:
		return
	if not hud.has_node("FenGuideBanterLabel"):
		var lbl := Label.new()
		lbl.name = "FenGuideBanterLabel"
		lbl.visible = false
		lbl.position = Vector2(380, 36)
		hud.add_child(lbl)
		hud_labels[game.get_instance_id()] = lbl

func tick(delta: float) -> void:
	if cooldown_left > 0.0:
		cooldown_left = max(0.0, cooldown_left - max(0.0, delta))
		if cooldown_left <= 0.0:
			save_state()
	if dash_active:
		dash_timer = max(0.0, dash_timer - max(0.0, delta))
		if dash_timer <= 0.0:
			dash_active = false

func companion_id() -> String:
	return COMPANION_ID

func companion_name() -> String:
	return COMPANION_NAME

func route_number() -> int:
	return 5

func is_fifth_route() -> bool:
	return true

func is_recruited() -> bool:
	return recruited

func recruit_step_count() -> int:
	return RECRUIT_STEPS.size()

func recruit_step() -> int:
	return quest_step

func start_recruit_quest() -> bool:
	if recruited or quest_active:
		return false
	quest_active = true
	quest_step = 0
	if not GameManager.active_quests.has(RECRUIT_QUEST_NAME):
		GameManager.active_quests.append(RECRUIT_QUEST_NAME)
	save_state()
	return true

func advance_recruit_quest() -> bool:
	if not quest_active or quest_step >= RECRUIT_STEPS.size():
		return false
	quest_step += 1
	save_state()
	return true

func complete_recruit_quest() -> bool:
	if not quest_active or recruited:
		return false
	quest_step = RECRUIT_STEPS.size()
	recruited = true
	quest_active = false
	quest_completed = true
	GameManager.active_quests.erase(RECRUIT_QUEST_NAME)
	if not GameManager.completed_quests.has(RECRUIT_QUEST_NAME):
		GameManager.completed_quests.append(RECRUIT_QUEST_NAME)
	save_state()
	return true

func max_growth() -> int:
	return MAX_GROWTH

func growth_level() -> int:
	return growth

func grow() -> bool:
	if not recruited or growth >= MAX_GROWTH:
		return false
	growth += 1
	save_state()
	return true

func loyalty_value() -> int:
	return loyalty

func add_loyalty(amount: int) -> int:
	loyalty = clampi(loyalty + amount, 0, MAX_LOYALTY)
	save_state()
	return loyalty

func is_high_loyalty() -> bool:
	return loyalty >= LOYALTY_HIGH

func ability_unlocked() -> bool:
	return recruited

func ability_name() -> String:
	return ABILITY_NAME

func ability_id() -> String:
	return ABILITY_ID

func ability_cooldown() -> float:
	return maxf(2.0, BASE_COOLDOWN - float(growth) * 2.0)

func ability_cooldown_left() -> float:
	return cooldown_left

func dash_distance() -> float:
	return BASE_DASH + float(growth) * 0.5

func short_dash_distance() -> float:
	return dash_distance()

func is_dashing() -> bool:
	return dash_active

func dash_offset(facing: Vector3 = Vector3.FORWARD) -> Vector3:
	var dir: Vector3 = facing
	if dir.length() < 0.001:
		dir = Vector3.FORWARD
	return dir.normalized() * dash_distance()

func trigger_ability() -> bool:
	if not ability_unlocked() or cooldown_left > 0.0:
		return false
	cooldown_left = ability_cooldown()
	dash_active = true
	dash_timer = DASH_TIME
	save_state()
	return true

func reed_step_dash(facing: Vector3 = Vector3.FORWARD) -> Vector3:
	if not trigger_ability():
		return Vector3.ZERO
	dash_facing = facing if facing.length() > 0.001 else Vector3.FORWARD
	return dash_offset(dash_facing)

func banter_rooms() -> Array:
	return B.ROOMS.duplicate()

func has_banter(room_id: String) -> bool:
	return B.ROOMS.has(room_id)

func _room_index(room_id: String) -> int:
	return B.ROOMS.find(room_id)

func banter_low(room_id: String) -> String:
	var idx: int = _room_index(room_id)
	if idx < 0:
		return ""
	return str(B.LOW_LINES[idx])

func banter_high(room_id: String) -> String:
	var idx: int = _room_index(room_id)
	if idx < 0:
		return ""
	return str(B.HIGH_LINES[idx])

func enter_room(room_id: String) -> String:
	if not recruited or not has_banter(room_id):
		return ""
	var line: String = banter_high(room_id) if is_high_loyalty() else banter_low(room_id)
	for key in hud_labels.keys():
		var lbl = hud_labels[key]
		if is_instance_valid(lbl):
			lbl.text = "Fen Guide: " + line
			lbl.visible = true
	return line

func reset() -> void:
	if GameManager != null:
		GameManager.active_quests.erase(RECRUIT_QUEST_NAME)
	recruited = false
	loyalty = 0
	growth = 0
	cooldown_left = 0.0
	dash_active = false
	dash_timer = 0.0
	dash_facing = Vector3.FORWARD
	quest_active = false
	quest_step = 0
	quest_completed = false
	for key in hud_labels.keys():
		var lbl = hud_labels[key]
		if is_instance_valid(lbl):
			lbl.visible = false

func save_state() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	var data: Dictionary = {
		"save_version": 1,
		"recruited": recruited,
		"loyalty": loyalty,
		"growth": growth,
		"cooldown_left": cooldown_left,
		"quest_active": quest_active,
		"quest_step": quest_step,
		"quest_completed": quest_completed,
	}
	f.store_string(JSON.stringify(data))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	apply_saved(json.data)
	return true

func apply_saved(d: Dictionary) -> void:
	recruited = bool(d.get("recruited", false))
	loyalty = clampi(int(d.get("loyalty", 0)), 0, MAX_LOYALTY)
	growth = clampi(int(d.get("growth", 0)), 0, MAX_GROWTH)
	cooldown_left = maxf(0.0, float(d.get("cooldown_left", 0.0)))
	quest_active = bool(d.get("quest_active", false))
	quest_step = clampi(int(d.get("quest_step", 0)), 0, RECRUIT_STEPS.size())
	quest_completed = bool(d.get("quest_completed", false))
	dash_active = false
	dash_timer = 0.0

func reset_state() -> void:
	reset()
	save_state()
