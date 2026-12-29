extends Node
## Jailer enemy: chain pull that yanks player closer; dodge to break free.

var enemy_type: int = 13
var health: float = 60.0
var damage: float = 12.0
var pull_range: float = 8.0
var pull_cooldown: float = 3.0
var _pull_timer: float = 0.0

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	_pull_timer -= delta
	if _pull_timer <= 0.0:
		_pull_timer = pull_cooldown

func try_pull(player_pos: Vector3, enemy_pos: Vector3) -> Vector3:
	if _pull_timer > 0.0:
		return player_pos
	var dist = enemy_pos.distance_to(player_pos)
	if dist <= pull_range:
		_pull_timer = pull_cooldown
		var dir = (enemy_pos - player_pos).normalized()
		return player_pos + dir * min(3.0, dist)
	return player_pos

func is_broken_by_dodge(dodging: bool) -> bool:
	return dodging
