extends Node
## Autosave every five minutes.

const INTERVAL: float = 300.0

var elapsed: float = 0.0
var timer: float = 0.0
var total_autosaves: int = 0
var last_autosave_time: float = 0.0

func _ready() -> void:
	timer = INTERVAL

func interval() -> float:
	return INTERVAL

func autosave_interval() -> float:
	return INTERVAL

func five_minutes() -> bool:
	return true

func tick(delta: float) -> bool:
	elapsed += delta
	timer = max(0.0, INTERVAL - elapsed)
	if elapsed >= INTERVAL:
		elapsed = 0.0
		timer = INTERVAL
		return save_now()
	return false

func should_save() -> bool:
	return elapsed >= INTERVAL

func save_now() -> bool:
	GameManager.save_game()
	total_autosaves += 1
	last_autosave_time = 0.0
	return true

func autosave_now() -> bool:
	return save_now()

func time_left() -> float:
	return max(0.0, INTERVAL - elapsed)

func reset() -> void:
	elapsed = 0.0
	timer = INTERVAL
	total_autosaves = 0
	last_autosave_time = 0.0