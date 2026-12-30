extends Node
## Siege night: waves of enemies at the city plaza gate.

const SAVE_PATH := "user://siege_night.json"
const SAVE_VERSION := 1
const WAVE_SIZES: Array = [3, 5, 7]
const BARRICADE_COSTS: Array = [10, 20, 30]
const BARRICADE_HITS: Array = [3, 3, 3]
const HELPER_CAP: int = 4
const UNIQUE_GEAR := "siege_cloak"
const CITY_REP_GAIN := 10
const CITY_REP_LOSS := 10
const WIN_GOLD := 50
const LOSS_GOLD := 25

var siege_active: bool = false
var siege_result: String = ""
var current_wave: int = 0
var waves_total: int = 3
var enemies_remaining: int = 0
var gate_health: int = 10
var dark_mode: bool = false
var gate_glow: Node = null
var barricades: Array = []
var helpers: Array = []
var last_load_message: String = ""
var game_week: int = 1
var last_siege_week: int = 0
var night_siege_active: bool = false
var wave_number: int = 0
var breather_timer: float = 0.0
var breather_duration: float = 5.0
var in_breather: bool = false
var night_siege_reward_gold: int = 75

func _ready() -> void:
	load_state()

func reset_state() -> void:
	siege_active = false
	siege_result = ""
	current_wave = 0
	enemies_remaining = 0
	gate_health = 10
	game_week = 1
	last_siege_week = 0
	night_siege_active = false
	wave_number = 0
	breather_timer = 0.0
	in_breather = false
	dark_mode = false
	if gate_glow and is_instance_valid(gate_glow):
		gate_glow.queue_free()
	gate_glow = null
	barricades.clear()
	for i in range(3):
		barricades.append({"cost": BARRICADE_COSTS[i], "hits": BARRICADE_HITS[i], "max_hits": BARRICADE_HITS[i], "built": false})
	helpers.clear()
	save_state()

func start_siege() -> bool:
	if siege_active:
		return false
	siege_active = true
	siege_result = ""
	current_wave = 0
	enemies_remaining = 0
	gate_health = 10
	dark_mode = true
	_make_glow()
	play_battle_music()
	_start_next_wave()
	_add_helper("wanted_guard")
	_add_helper("harbour_npc")
	if RecentEvents:
		RecentEvents.add_event("Siege started at the city gate.")
	save_state()
	return true

func start_at_hour(hour: float) -> bool:
	if hour >= 20.0 or hour <= 4.0:
		return start_siege()
	return false

func _start_next_wave() -> void:
	if current_wave >= waves_total:
		_finish("win")
		return
	current_wave += 1
	if current_wave - 1 < WAVE_SIZES.size():
		enemies_remaining = WAVE_SIZES[current_wave - 1]
	else:
		enemies_remaining = current_wave + 2
	if RecentEvents:
		RecentEvents.add_event("Siege wave %d: %d enemies." % [current_wave, enemies_remaining])

func enemy_defeated() -> void:
	if not siege_active:
		return
	enemies_remaining = max(0, enemies_remaining - 1)
	if enemies_remaining <= 0:
		_start_next_wave()

func apply_gate_damage(amount: int = 1) -> void:
	if not siege_active:
		return
	gate_health = max(0, gate_health - amount)
	if gate_health <= 0:
		_finish("loss")

func _finish(result: String) -> void:
	if not siege_active:
		return
	siege_active = false
	siege_result = result
	dark_mode = false
	if gate_glow and is_instance_valid(gate_glow):
		gate_glow.queue_free()
	gate_glow = null
	if result == "win":
		GameManager.coin += WIN_GOLD
		GameManager.inventory[UNIQUE_GEAR] = int(GameManager.inventory.get(UNIQUE_GEAR, 0)) + 1
		Reputation.add_score("city_plaza", CITY_REP_GAIN)
	elif result == "loss":
		GameManager.coin = max(0, GameManager.coin - LOSS_GOLD)
		Reputation.add_score("city_plaza", -CITY_REP_LOSS)
	if RecentEvents:
		RecentEvents.add_event("Siege ended: " + result)
	save_state()

func end_siege(result: String) -> void:
	if result == "win" or result == "loss" or result == "draw":
		_finish(result)

func _make_glow() -> void:
	if gate_glow and is_instance_valid(gate_glow):
		return
	var light := OmniLight3D.new()
	light.name = "SiegeGateGlow"
	light.light_color = Color(1.0, 0.1, 0.1)
	light.omni_range = 12.0
	add_child(light)
	gate_glow = light

func play_battle_music() -> void:
	_play_battle_music()

func _play_battle_music() -> void:
	if Sound and Sound.has_method("play") and Sound.streams.has("battle_music"):
		Sound.play("battle_music")

func choose_target(candidates: Array) -> Variant:
	for c in candidates:
		if c == null:
			continue
		if helpers.has(c):
			continue
		if c is Node and str(c.name).begins_with("Helper"):
			continue
		var is_enemy := false
		if c is Dictionary:
			is_enemy = bool(c.get("is_enemy", false))
		elif c is Node:
			if c is Node and c.has_method("is_enemy"):
				is_enemy = bool(c.call("is_enemy"))
			elif "is_enemy" in c:
				is_enemy = bool(c.is_enemy)
			elif c.is_in_group("enemies"):
				is_enemy = true
			elif str(c.name).to_lower().find("enemy") >= 0:
				is_enemy = true
		if is_enemy:
			return c
	if candidates.size() > 0:
		return candidates[0]
	return null

func _add_helper(id: String) -> bool:
	if helpers.size() >= HELPER_CAP:
		return false
	if helpers.has(id):
		return true
	helpers.append(id)
	return true

func recruit_helpers() -> int:
	_add_helper("wanted_guard")
	for i in range(3):
		_add_helper("harbour_npc_%d" % i)
	return helpers.size()

func helper_count() -> int:
	return helpers.size()

func build_barricade(index: int) -> bool:
	if index < 0 or index >= barricades.size():
		return false
	var b: Dictionary = barricades[index]
	if bool(b.get("built", false)):
		return false
	var cost: int = int(b.get("cost", 0))
	if GameManager.coin < cost:
		return false
	GameManager.coin -= cost
	b["built"] = true
	barricades[index] = b
	save_state()
	return true

func damage_barricade(index: int, amount: int = 1) -> bool:
	if index < 0 or index >= barricades.size():
		return false
	var b: Dictionary = barricades[index]
	if not bool(b.get("built", false)):
		return false
	var hits: int = int(b.get("hits", 0)) - amount
	b["hits"] = max(0, hits)
	barricades[index] = b
	if int(b.get("hits", 0)) <= 0:
		b["built"] = false
		barricades[index] = b
	save_state()
	return int(b.get("hits", 0)) <= 0

func barricade_hits(index: int) -> int:
	if index < 0 or index >= barricades.size():
		return 0
	return int(barricades[index].get("hits", 0))

func save_state() -> void:
	var data = {
		"save_version": SAVE_VERSION,
		"siege_active": siege_active,
		"siege_result": siege_result,
		"current_wave": current_wave,
		"enemies_remaining": enemies_remaining,
		"gate_health": gate_health,
		"dark_mode": dark_mode,
		"barricades": barricades,
		"helpers": helpers,
		"game_week": game_week,
		"last_siege_week": last_siege_week,
		"breather_timer": breather_timer,
		"in_breather": in_breather,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_state() -> bool:
	last_load_message = ""
	if not FileAccess.file_exists(SAVE_PATH):
		reset_state()
		return true
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return _bad_save()
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return _bad_save()
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return _bad_save()
	_apply_dict(d)
	if int(d.get("save_version", 1)) < SAVE_VERSION:
		_migrate(d)
	save_state()
	return true

func _apply_dict(d: Dictionary) -> void:
	siege_active = bool(d.get("siege_active", false))
	siege_result = str(d.get("siege_result", ""))
	current_wave = int(d.get("current_wave", 0))
	enemies_remaining = int(d.get("enemies_remaining", 0))
	gate_health = int(d.get("gate_health", 10))
	dark_mode = bool(d.get("dark_mode", false))
	var raw_b = d.get("barricades", [])
	barricades.clear()
	if typeof(raw_b) == TYPE_ARRAY and raw_b.size() == 3:
		for b in raw_b:
			barricades.append(b)
	else:
		for i in range(3):
			barricades.append({"cost": BARRICADE_COSTS[i], "hits": BARRICADE_HITS[i], "max_hits": BARRICADE_HITS[i], "built": false})
	var raw_h = d.get("helpers", [])
	helpers.clear()
	if typeof(raw_h) == TYPE_ARRAY:
		for h in raw_h:
			helpers.append(str(h))
	game_week = int(d.get("game_week", game_week))
	last_siege_week = int(d.get("last_siege_week", last_siege_week))
	breather_timer = float(d.get("breather_timer", breather_timer))
	in_breather = bool(d.get("in_breather", in_breather))
	wave_number = current_wave
	night_siege_active = siege_active

func _migrate(d: Dictionary) -> void:
	if not d.has("siege_active"):
		siege_active = false
	if not d.has("siege_result"):
		siege_result = ""
	if not d.has("current_wave"):
		current_wave = 0
	if not d.has("enemies_remaining"):
		enemies_remaining = 0
	if not d.has("gate_health"):
		gate_health = 10
	if not d.has("dark_mode"):
		dark_mode = false
	if not d.has("barricades"):
		barricades.clear()
		for i in range(3):
			barricades.append({"cost": BARRICADE_COSTS[i], "hits": BARRICADE_HITS[i], "max_hits": BARRICADE_HITS[i], "built": false})
	if not d.has("helpers"):
		helpers = []

func is_night_hour(hour: float) -> bool:
	return hour >= 20.0 or hour <= 4.0

func can_start_night_siege(week: int, hour: float) -> bool:
	if siege_active:
		return false
	if week <= last_siege_week:
		return false
	return is_night_hour(hour)

func start_night_siege(week: int = -1) -> bool:
	if week > 0:
		game_week = week
	if siege_active:
		return false
	if week <= 0 and game_week <= last_siege_week:
		return false
	if week > 0 and week <= last_siege_week:
		return false
	last_siege_week = game_week
	var ok: bool = start_siege()
	night_siege_active = ok
	wave_number = current_wave
	save_state()
	return ok

func advance_week_for_siege() -> void:
	game_week += 1

func tick(delta: float) -> void:
	if not siege_active:
		return
	if in_breather:
		breather_timer = max(0.0, breather_timer - delta)
		if breather_timer <= 0.0:
			in_breather = false
			_start_next_wave()
		return
	if enemies_remaining <= 0 and current_wave < waves_total and not in_breather:
		breather_timer = breather_duration
		in_breather = true

func start_breather() -> void:
	breather_timer = breather_duration
	in_breather = true

func end_breather() -> void:
	breather_timer = 0.0
	in_breather = false

func breather_seconds() -> float:
	return breather_duration

func wave_counter() -> int:
	return current_wave

func resume_wave() -> int:
	return current_wave

func night_siege_reward() -> int:
	return night_siege_reward_gold

func final_wave_boss() -> String:
	if current_wave >= waves_total:
		return "pale_envoy"
	return ""

func _bad_save() -> bool:
	last_load_message = "Siege save could not be read. A new siege state was started."
	print(last_load_message)
	reset_state()
	return false
