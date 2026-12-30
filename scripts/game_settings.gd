extends Node
## Game settings: screen flash toggle and audio volumes.

var screen_flash_enabled: bool = true
const SETTINGS_PATH := "user://settings.cfg"

func _ready() -> void:
	load_settings()

func set_screen_flash(enabled: bool) -> void:
	screen_flash_enabled = enabled
	save_settings()

func load_settings() -> void:
	var cfg = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		screen_flash_enabled = cfg.get_value("game", "screen_flash", true)

func save_settings() -> void:
	var cfg = ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("game", "screen_flash", screen_flash_enabled)
	cfg.save(SETTINGS_PATH)