extends Node
## Performance mode: low, medium, high. Saves and applies on load.

const MODES: Array = ["low", "medium", "high"]
const SAVE_PATH: String = "user://performance_mode.json"
const PROFILES: Dictionary = {
	"low": {"cap_multiplier": 0.5, "shadow_quality": 0, "draw_distance": 45.0, "particle_count": 24},
	"medium": {"cap_multiplier": 1.0, "shadow_quality": 1, "draw_distance": 75.0, "particle_count": 64},
	"high": {"cap_multiplier": 1.25, "shadow_quality": 2, "draw_distance": 120.0, "particle_count": 128},
}

var mode: String = "medium"
var applied: bool = false

func _ready() -> void:
	load_mode()

func modes() -> Array:
	return MODES.duplicate()

func mode_count() -> int:
	return MODES.size()

func has_mode(value: String) -> bool:
	return MODES.has(value)

func current_mode() -> String:
	return mode

func set_mode(value: String) -> bool:
	if not MODES.has(value):
		return false
	mode = value
	save_mode()
	apply_mode()
	return true

func save_mode() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"mode": mode, "version": 1}))
	f.close()
	return true

func load_mode() -> bool:
	var loaded: String = "medium"
	if FileAccess.file_exists(SAVE_PATH):
		var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f:
			var txt: String = f.get_as_text()
			f.close()
			var json = JSON.new()
			if json.parse(txt) == OK and typeof(json.data) == TYPE_DICTIONARY:
				var saved: String = str(json.data.get("mode", "medium"))
				if MODES.has(saved):
					loaded = saved
	mode = loaded
	apply_mode()
	return true

func apply_mode() -> bool:
	applied = true
	return true

func is_applied() -> bool:
	return applied

func profile(value: String = "") -> Dictionary:
	var key: String = mode if value == "" else value
	if not PROFILES.has(key):
		key = "medium"
	return PROFILES[key].duplicate()

func cap_multiplier() -> float:
	return float(profile().get("cap_multiplier", 1.0))

func scale_enemy_cap(base_cap: int) -> int:
	return max(1, int(round(float(base_cap) * cap_multiplier())))

func shadow_quality() -> int:
	return int(profile().get("shadow_quality", 1))

func shadow_quality_name() -> String:
	return ["Off", "Low", "High"][shadow_quality()]

func draw_distance() -> float:
	return float(profile().get("draw_distance", 75.0))

func particle_count() -> int:
	return int(profile().get("particle_count", 64))

func reset() -> void:
	mode = "medium"
	applied = false
	apply_mode()
