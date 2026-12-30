extends Node
## Audio mixer volumes.

var music_volume: float = 0.8
var effects_volume: float = 0.8
var ambience_volume: float = 0.8
var muted: bool = false

const SAVE_PATH := "user://audio_mixer.json"

func set_music(value: float) -> void:
	music_volume = clamp(value, 0.0, 1.0)

func set_effects(value: float) -> void:
	effects_volume = clamp(value, 0.0, 1.0)

func set_ambience(value: float) -> void:
	ambience_volume = clamp(value, 0.0, 1.0)

func mute_all() -> void:
	muted = true

func unmute_all() -> void:
	muted = false

func toggle_mute() -> void:
	muted = not muted

func effective_music() -> float:
	if muted:
		return 0.0
	return music_volume

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"music": music_volume, "effects": effects_volume, "ambience": ambience_volume, "muted": muted}))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	music_volume = float(d.get("music", music_volume))
	effects_volume = float(d.get("effects", effects_volume))
	ambience_volume = float(d.get("ambience", ambience_volume))
	muted = bool(d.get("muted", muted))
	return true