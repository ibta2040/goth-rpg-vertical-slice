extends Node
## Blinded status: hides enemy health bars and dims screen edges.

var blinded: bool = false
var blind_amount: float = 0.0
var max_blind: float = 100.0
var blind_duration: float = 4.0
var blind_timer: float = 0.0
var screen_dim: float = 0.0

func value() -> float:
	return blind_amount

func amount() -> float:
	return blind_amount

func blind_value() -> float:
	return blind_amount

func is_blinded() -> bool:
	return blinded or blind_amount > 0.0

func is_blind() -> bool:
	return is_blinded()

func blinded_flag() -> bool:
	return blinded

func apply_blind(amount: float) -> void:
	blind_amount = clampf(blind_amount + amount, 0.0, max_blind)
	blinded = blind_amount > 0.0
	blind_timer = blind_duration
	screen_dim = 0.6

func add_blind(amount: float) -> void:
	apply_blind(amount)

func set_blind(amount: float) -> void:
	blind_amount = clampf(amount, 0.0, max_blind)
	blinded = blind_amount > 0.0
	if blinded:
		blind_timer = blind_duration
		screen_dim = 0.6

func blind() -> void:
	apply_blind(max_blind)

func trigger() -> void:
	blind()

func tick(delta: float) -> void:
	if not is_blinded():
		return
	blind_timer = max(0.0, blind_timer - delta)
	blind_amount = clampf(blind_amount - delta * 25.0, 0.0, max_blind)
	if blind_timer <= 0.0 or blind_amount <= 0.0:
		clear()

func tick_blind(delta: float) -> void:
	tick(delta)

func clear() -> void:
	blinded = false
	blind_amount = 0.0
	blind_timer = 0.0
	screen_dim = 0.0

func clear_blind() -> void:
	clear()

func clear_by_moving() -> bool:
	clear()
	return true

func move_out_of_smoke() -> bool:
	return clear_by_moving()

func clear_by_waiting() -> bool:
	clear()
	return true

func wait_clear() -> bool:
	return clear_by_waiting()

func wait() -> bool:
	return clear_by_waiting()

func hides_health_bars() -> bool:
	return is_blinded()

func dims_screen_edges() -> bool:
	return is_blinded()

func screen_edge_dim() -> float:
	return screen_dim

func edge_dim() -> float:
	return screen_dim

func reset() -> void:
	clear()