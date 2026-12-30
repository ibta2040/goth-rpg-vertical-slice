extends Node
## Bounty board tier 2: five named bounties with repeat counts and rank.

const SAVE_PATH := "user://bounty_board_tier2.json"
const SAVE_VERSION := 1
const BOUNTIES: Array = [
	{"id": "cinder_hound", "name": "Hunt Cinder Hound", "target": "Cinder Hound", "reward_gold": 30, "required_repeats": 2},
	{"id": "ash_wraith", "name": "Silence Ash Wraith", "target": "Ash Wraith", "reward_gold": 55, "required_repeats": 3},
	{"id": "pass_raiders", "name": "Break the Pass Raiders", "target": "Pass Raider", "reward_gold": 85, "required_repeats": 4},
	{"id": "lava_vent", "name": "Clear the Lava Vent", "target": "Lava Vent", "reward_gold": 120, "required_repeats": 5},
	{"id": "matriarch_guard", "name": "Cull the Matriarch Guard", "target": "Ashen Guard", "reward_gold": 170, "required_repeats": 6},
]
const RANKS: Array = ["Bronze", "Silver", "Gold", "Platinum", "Master"]

var progress: Dictionary = {}
var completed: Array = []
var rank_points: int = 0

func _ready() -> void:
	load_state()

func bounty_count() -> int:
	return BOUNTIES.size()

func bounties() -> Array:
	return BOUNTIES.duplicate(true)

func bounty_ids() -> Array:
	var out: Array = []
	for b in BOUNTIES:
		out.append(str(b.get("id", "")))
	return out

func has_bounty(id: String) -> bool:
	return _find(id) != {}

func _find(id: String) -> Dictionary:
	for b in BOUNTIES:
		if str(b.get("id", "")) == id:
			return b
	return {}

func bounty_name(id: String) -> String:
	return str(_find(id).get("name", ""))

func target_name(id: String) -> String:
	return str(_find(id).get("target", ""))

func reward_gold(id: String) -> int:
	return int(_find(id).get("reward_gold", 0))

func required_repeats(id: String) -> int:
	return int(_find(id).get("required_repeats", 0))

func rewards_escalate() -> bool:
	var last: int = -1
	for b in BOUNTIES:
		var gold: int = int(b.get("reward_gold", 0))
		if gold <= last:
			return false
		last = gold
	return true

func progress_for(id: String) -> int:
	return int(progress.get(id, 0))

func is_complete(id: String) -> bool:
	return completed.has(id)

func record_repeat(id: String) -> bool:
	if not has_bounty(id):
		return false
	if is_complete(id):
		return false
	progress[id] = progress_for(id) + 1
	if progress_for(id) >= required_repeats(id):
		completed.append(id)
		rank_points += 1
	save_state()
	return true

func record_kill(id: String) -> bool:
	return record_repeat(id)

func claim(id: String) -> bool:
	if not is_complete(id):
		return false
	GameManager.coin += reward_gold(id)
	return true

func rank() -> int:
	return clamp(rank_points, 0, RANKS.size() - 1)

func rank_label() -> String:
	return str(RANKS[rank()])

func visual_rank() -> String:
	return "Rank: " + rank_label()

func board_rank() -> String:
	return rank_label()

func save_state() -> Dictionary:
	var data: Dictionary = {
		"save_version": SAVE_VERSION,
		"progress": progress.duplicate(),
		"completed": completed.duplicate(),
		"rank_points": rank_points,
		"board": GuildContracts.save_state() if GuildContracts else {},
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
	return data

func load_state(data: Dictionary = {}) -> bool:
	var d: Dictionary = data
	if d.is_empty() and FileAccess.file_exists(SAVE_PATH):
		var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if not f:
			return false
		var txt: String = f.get_as_text()
		f.close()
		var json = JSON.new()
		if json.parse(txt) != OK:
			return false
		var parsed = json.data
		if typeof(parsed) != TYPE_DICTIONARY:
			return false
		d = parsed
	if d.is_empty():
		return true
	var raw_progress = d.get("progress", {})
	progress.clear()
	if typeof(raw_progress) == TYPE_DICTIONARY:
		for k in raw_progress.keys():
			progress[str(k)] = int(raw_progress[k])
	completed.clear()
	var raw_completed = d.get("completed", [])
	if typeof(raw_completed) == TYPE_ARRAY:
		for c in raw_completed:
			completed.append(str(c))
	rank_points = int(d.get("rank_points", rank_points))
	return true

func save_board_state() -> Dictionary:
	return save_state()

func load_board_state(data: Dictionary) -> bool:
	return load_state(data)

func reset() -> void:
	progress.clear()
	completed.clear()
	rank_points = 0
	save_state()