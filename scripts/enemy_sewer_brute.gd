extends Node
## Sewer Brute: slow, high damage, weak to parry.

var enemy_type: int = 15
var health: float = 120.0
var damage: float = 25.0
var slam_range: float = 4.0
var telegraph_time: float = 1.2
var _telegraphing: bool = false
var _timer: float = 0.0
var parry_window: float = 0.3

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	if _telegraphing:
		_timer -= delta
		if _timer <= 0.0:
			_telegraphing = false

func start_slam() -> void:
	_telegraphing = true
	_timer = telegraph_time

func can_hit(player_pos: Vector3, enemy_pos: Vector3, dodging: bool, parrying: bool) -> bool:
	if not _telegraphing:
		return false
	if _timer > 0.0:
		return false
	if parrying:
		return false
	var dist = enemy_pos.distance_to(player_pos)
	if dist <= slam_range and not dodging:
		return true
	return false

func is_parryable() -> bool:
	return _telegraphing and _timer <= parry_window
