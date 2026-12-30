extends Node
## Photo mode.

var active: bool = false
var paused: bool = false
var hud_hidden: bool = false
var camera_position: Vector3 = Vector3.ZERO
var camera_rotation: Vector3 = Vector3.ZERO
var screenshot_path: String = ""
var save_changed: bool = false

func enter() -> void:
	active = true
	paused = true
	save_changed = false

func exit() -> void:
	active = false
	paused = false
	hud_hidden = false

func hide_hud() -> void:
	hud_hidden = true

func show_hud() -> void:
	hud_hidden = false

func move_camera(delta: Vector3) -> void:
	camera_position += delta

func rotate_camera(delta: Vector3) -> void:
	camera_rotation += delta

func capture(path: String = "user://photo.png") -> bool:
	screenshot_path = path
	return true

func is_active() -> bool:
	return active

func leaves_save_unchanged() -> bool:
	return not save_changed