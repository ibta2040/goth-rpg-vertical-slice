extends Node
## Sound autoload. Builds every sound in code at runtime as 16-bit mono
## AudioStreamWAV at 22050 Hz. No audio files are loaded from disk.

const SAMPLE_RATE: int = 22050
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
	if DisplayServer.get_name() == "headless":
		return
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
	if DisplayServer.get_name() == "headless":
		return
	var key: String = "night_wind" if _night else "city_ambient"
	if not streams.has(key):
		return
	if ambience_player.stream == streams[key] and ambience_player.playing:
		return
	ambience_player.stream = streams[key]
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

func _make_wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var v: int = int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	else:
		wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return wav

func _blank(duration: float) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(int(round(duration * SAMPLE_RATE)))
	buf.fill(0.0)
	return buf

func _add_tone(buf: PackedFloat32Array, start: float, dur: float, freq: float, amp: float, decay: float = 0.0, sweep_from: float = 0.0, sweep_to: float = 0.0) -> void:
	var sr: float = float(SAMPLE_RATE)
	var i0: int = int(start * sr)
	var n: int = max(1, int(dur * sr))
	var phase: float = 0.0
	for i in n:
		var idx: int = i0 + i
		if idx < 0 or idx >= buf.size():
			break
		var t: float = float(i) / sr
		var f: float = freq
		if sweep_from > 0.0 and sweep_to > 0.0:
			var k: float = float(i) / float(n)
			f = lerpf(sweep_from, sweep_to, k)
		phase += TAU * f / sr
		var env: float = 1.0
		if decay > 0.0:
			env = exp(-t * decay)
		env *= minf(1.0, t / 0.004)
		buf[idx] += sin(phase) * amp * env

func _add_noise(buf: PackedFloat32Array, rng: RandomNumberGenerator, start: float, dur: float, amp: float, decay: float = 0.0, lowpass: float = 0.0) -> void:
	var sr: float = float(SAMPLE_RATE)
	var i0: int = int(start * sr)
	var n: int = max(1, int(dur * sr))
	var y: float = 0.0
	for i in n:
		var idx: int = i0 + i
		if idx < 0 or idx >= buf.size():
			break
		var t: float = float(i) / sr
		var white: float = rng.randf_range(-1.0, 1.0)
		if lowpass > 0.0:
			y = lerpf(y, white, lowpass)
			white = y
		var env: float = 1.0
		if decay > 0.0:
			env = exp(-t * decay)
		env *= minf(1.0, t / 0.004)
		buf[idx] += white * amp * env

func _gen_city_ambient() -> PackedFloat32Array:
	# 2 s loop: low city hum and soft filtered noise.
	var buf := _blank(2.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1101
	_add_tone(buf, 0.0, 2.0, 55.0, 0.10, 0.0)
	_add_tone(buf, 0.0, 2.0, 110.0, 0.05, 0.0)
	_add_tone(buf, 0.0, 2.0, 165.0, 0.025, 0.0)
	_add_noise(buf, rng, 0.0, 2.0, 0.10, 0.0, 0.03)
	return buf

func _gen_night_wind() -> PackedFloat32Array:
	# 2 s loop: low wind with a darker drone.
	var buf := _blank(2.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2202
	_add_tone(buf, 0.0, 2.0, 73.0, 0.08, 0.0)
	_add_tone(buf, 0.0, 2.0, 146.0, 0.035, 0.0)
	_add_noise(buf, rng, 0.0, 2.0, 0.20, 0.0, 0.06)
	_add_noise(buf, rng, 0.0, 2.0, 0.08, 0.0, 0.02)
	return buf

func _gen_footstep() -> PackedFloat32Array:
	# 0.06 s: short thump and a noise tap.
	var buf := _blank(0.06)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3303
	_add_noise(buf, rng, 0.0, 0.06, 0.55, 70.0, 0.35)
	_add_tone(buf, 0.0, 0.055, 95.0, 0.40, 55.0)
	return buf

func _gen_sword_hit() -> PackedFloat32Array:
	# 0.30 s: metal clang with a noise strike.
	var buf := _blank(0.30)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4404
	_add_tone(buf, 0.0, 0.28, 420.0, 0.40, 14.0)
	_add_tone(buf, 0.0, 0.22, 880.0, 0.28, 18.0)
	_add_tone(buf, 0.0, 0.16, 1320.0, 0.18, 24.0)
	_add_noise(buf, rng, 0.0, 0.12, 0.50, 32.0, 0.5)
	return buf

func _gen_sword_block() -> PackedFloat32Array:
	# 0.35 s: bright ring of two blades meeting.
	var buf := _blank(0.35)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5505
	_add_tone(buf, 0.0, 0.35, 950.0, 0.32, 9.0)
	_add_tone(buf, 0.0, 0.30, 1420.0, 0.26, 11.0)
	_add_tone(buf, 0.0, 0.22, 2100.0, 0.14, 16.0)
	_add_noise(buf, rng, 0.0, 0.08, 0.35, 45.0, 0.6)
	return buf

func _gen_ui_click() -> PackedFloat32Array:
	# 0.10 s: short two-tone click.
	var buf := _blank(0.10)
	_add_tone(buf, 0.0, 0.095, 880.0, 0.35, 45.0)
	_add_tone(buf, 0.0, 0.07, 1320.0, 0.20, 55.0)
	return buf

func _gen_quest_accepted() -> PackedFloat32Array:
	# 0.60 s: rising three-note chime.
	var buf := _blank(0.60)
	_add_tone(buf, 0.0, 0.26, 440.0, 0.30, 7.0)
	_add_tone(buf, 0.12, 0.26, 554.37, 0.30, 7.0)
	_add_tone(buf, 0.24, 0.34, 659.25, 0.30, 6.0)
	return buf

func _gen_quest_completed() -> PackedFloat32Array:
	# 0.90 s: four-note fanfare.
	var buf := _blank(0.90)
	_add_tone(buf, 0.0, 0.30, 523.25, 0.28, 6.0)
	_add_tone(buf, 0.12, 0.30, 659.25, 0.28, 6.0)
	_add_tone(buf, 0.24, 0.30, 783.99, 0.28, 6.0)
	_add_tone(buf, 0.36, 0.50, 1046.5, 0.30, 5.0)
	return buf

func _gen_coin_pickup() -> PackedFloat32Array:
	# 0.30 s: two bright coin tones.
	var buf := _blank(0.30)
	_add_tone(buf, 0.0, 0.14, 1568.0, 0.30, 18.0)
	_add_tone(buf, 0.09, 0.20, 2093.0, 0.30, 14.0)
	return buf

func _gen_door_open() -> PackedFloat32Array:
	# 0.70 s: low creak sweep and hinge noise.
	var buf := _blank(0.70)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6606
	_add_tone(buf, 0.0, 0.65, 0.0, 0.26, 3.0, 160.0, 85.0)
	_add_tone(buf, 0.05, 0.55, 0.0, 0.14, 4.0, 240.0, 120.0)
	_add_noise(buf, rng, 0.0, 0.60, 0.22, 4.0, 0.08)
	return buf
