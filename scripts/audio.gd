extends "res://scripts/audio_synth.gd"
## Sound autoload. Builds every sound in code at runtime as 16-bit mono
## AudioStreamWAV at 22050 Hz. No audio files are loaded from disk.

const POOL_SIZE: int = 3
const SOUND_NAMES: Array[String] = [
	"city_ambient",
	"night_wind",
	"footstep",
	"sword_hit",
	"sword_block",
	"ui_click",
	"quest_accepted",
	"quest_completed",
	"coin_pickup",
	"door_open",
]

var streams: Dictionary = {}
var ambience_player: AudioStreamPlayer = null
var one_shot_players: Array[AudioStreamPlayer] = []
var _play_order: Array[AudioStreamPlayer] = []
var _night: bool = false
var _built: bool = false
var _last_active_count: int = -1
var _last_completed_count: int = -1
var _hooked_areas: Dictionary = {}
var _hook_scan_timer: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_built()

func _process(delta: float) -> void:
	_sync_night_from_game()
	_sync_quest_sounds()
	_hook_scan_timer -= delta
	if _hook_scan_timer <= 0.0:
		_hook_scan_timer = 0.5
		_hook_door_areas()

func _sync_night_from_game() -> void:
	var tree := get_tree()
	if tree == null:
		return
	var games := tree.get_nodes_in_group("game")
	if games.is_empty():
		return
	var game: Node = games[0]
	if "time_of_day" in game:
		var t: float = float(game.time_of_day)
		var n: bool = t > 0.7 or t < 0.2
		if n != _night:
			set_night(n)

func _sync_quest_sounds() -> void:
	var tree := get_tree()
	if tree == null or not tree.root.has_node("GameManager"):
		return
	var gm: Node = tree.root.get_node("GameManager")
	var active_n: int = gm.active_quests.size()
	var done_n: int = gm.completed_quests.size()
	if _last_active_count < 0:
		_last_active_count = active_n
	if _last_completed_count < 0:
		_last_completed_count = done_n
	if active_n > _last_active_count:
		play("quest_accepted")
	if done_n > _last_completed_count:
		play("quest_completed")
	_last_active_count = active_n
	_last_completed_count = done_n

func _hook_door_areas() -> void:
	var tree := get_tree()
	if tree == null:
		return
	var stack: Array[Node] = []
	if tree.current_scene != null:
		stack.append(tree.current_scene)
	for g in tree.get_nodes_in_group("game"):
		stack.append(g)
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if not is_instance_valid(node):
			continue
		var id: int = node.get_instance_id()
		if node is Area3D and (str(node.name).begins_with("Door_") or str(node.name) == "TavernArea"):
			if not _hooked_areas.has(id):
				_hooked_areas[id] = true
				(node as Area3D).body_entered.connect(_on_door_entered)
		for c in node.get_children():
			stack.append(c)

func _on_door_entered(body: Node) -> void:
	if body != null and body.is_in_group("player"):
		play("door_open")

func ensure_built() -> void:
	if _built:
		return
	_built = true
	_build_streams()
	_build_players()

func is_night() -> bool:
	return _night

## Play a named one-shot sound. The pool has 3 players; if all are busy,
## the oldest one is reused.
func play(sound_name: String) -> void:
	ensure_built()
	if not streams.has(sound_name):
		return
	if one_shot_players.is_empty():
		return
	# Keep only players that are still playing, oldest first.
	var active: Array[AudioStreamPlayer] = []
	for p in _play_order:
		if is_instance_valid(p) and p.playing:
			active.append(p)
	_play_order = active
	var target: AudioStreamPlayer = null
	for p in one_shot_players:
		if not p.playing:
			target = p
			break
	if target == null:
		# All 3 are busy: reuse the oldest.
		target = _play_order.pop_front()
	if target == null:
		target = one_shot_players[0]
	target.stream = streams[sound_name]
	if DisplayServer.get_name() != "headless":
		target.play()
	_play_order.append(target)
	while _play_order.size() > POOL_SIZE:
		_play_order.pop_front()

## Switch the ambience between day (city_ambient) and night (night_wind).
func set_night(is_night_now: bool) -> void:
	ensure_built()
	_night = is_night_now
	_apply_ambience()

func stop_all_one_shots() -> void:
	for p in one_shot_players:
		if p != null and is_instance_valid(p):
			p.stop()
	_play_order.clear()

func stop_all_audio() -> void:
	stop_all_one_shots()
	if ambience_player != null and is_instance_valid(ambience_player):
		ambience_player.stop()

func shutdown() -> void:
	stop_all_audio()
	if ambience_player != null and is_instance_valid(ambience_player):
		ambience_player.stream = null
		if not ambience_player.is_queued_for_deletion():
			ambience_player.free()
	ambience_player = null
	for p in one_shot_players:
		if p != null and is_instance_valid(p):
			p.stream = null
			if not p.is_queued_for_deletion():
				p.free()
	one_shot_players.clear()
	_play_order.clear()
	streams.clear()
	_built = false

func _exit_tree() -> void:
	shutdown()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE or what == NOTIFICATION_EXIT_TREE:
		shutdown()

func _apply_ambience() -> void:
	if ambience_player == null:
		return
	var key: String = "night_wind" if _night else "city_ambient"
	if not streams.has(key):
		return
	var headless: bool = DisplayServer.get_name() == "headless"
	if ambience_player.stream == streams[key] and (ambience_player.playing or headless):
		return
	ambience_player.stream = streams[key]
	if not headless:
		ambience_player.play()

func _build_players() -> void:
	ambience_player = AudioStreamPlayer.new()
	ambience_player.name = "Ambience"
	ambience_player.bus = "Music"
	add_child(ambience_player)
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.name = "OneShot%d" % i
		p.bus = "SFX"
		add_child(p)
		one_shot_players.append(p)
	_apply_ambience()

func _build_streams() -> void:
	streams.clear()
	streams["city_ambient"] = _make_wav(_gen_city_ambient(), true)
	streams["night_wind"] = _make_wav(_gen_night_wind(), true)
	streams["footstep"] = _make_wav(_gen_footstep(), false)
	streams["sword_hit"] = _make_wav(_gen_sword_hit(), false)
	streams["sword_block"] = _make_wav(_gen_sword_block(), false)
	streams["ui_click"] = _make_wav(_gen_ui_click(), false)
	streams["quest_accepted"] = _make_wav(_gen_quest_accepted(), false)
	streams["quest_completed"] = _make_wav(_gen_quest_completed(), false)
	streams["coin_pickup"] = _make_wav(_gen_coin_pickup(), false)
	streams["door_open"] = _make_wav(_gen_door_open(), false)

