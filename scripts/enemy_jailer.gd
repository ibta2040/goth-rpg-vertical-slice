extends Node
## Jailer: patrol, chain pull, telegraphed heavy.

var enemy_type: int = 13
var health: float = 60.0
var damage: float = 12.0
var pull_range: float = 8.0
var pull_cooldown: float = 3.0
var heavy_damage: float = 30.0
var heavy_telegraph: float = 1.0
var _pull_timer: float = 0.0
var _heavy_timer: float = 0.0
var _telegraphing: bool = false
var patrol_points: Array = []
var patrol_index: int = 0

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	_pull_timer = max(0.0, _pull_timer - delta)
	if _telegraphing:
		_heavy_timer -= delta
		if _heavy_timer <= 0.0:
			_telegraphing = false

func try_pull(player_pos: Vector3, enemy_pos: Vector3) -> Vector3:
	if _pull_timer > 0.0:
		return player_pos
	var dist = enemy_pos.distance_to(player_pos)
	if dist <= pull_range:
		_pull_timer = pull_cooldown
		var dir = (enemy_pos - player_pos).normalized()
		return player_pos + dir * min(3.0, dist)
	return player_pos

func start_heavy() -> void:
	_telegraphing = true
	_heavy_timer = heavy_telegraph

func heavy_can_hit(dodging: bool) -> bool:
	return (not _telegraphing) and (_heavy_timer <= 0.0) and (not dodging)

func patrol_next() -> Vector3:
	if patrol_points.is_empty():
		return Vector3.ZERO
	patrol_index = (patrol_index + 1) % patrol_points.size()
	return patrol_points[patrol_index]

func is_broken_by_dodge(dodging: bool) -> bool:
	return dodging
