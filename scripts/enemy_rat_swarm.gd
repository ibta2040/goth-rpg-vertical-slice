extends Node
## Rat Swarm: fast, weak, groups; dodge clears.

var enemy_type: int = 14
var health: float = 30.0
var damage: float = 4.0
var swarm_count: int = 8
var surrounding_radius: float = 3.0
var speed: float = 6.0

func surround(player_pos: Vector3, index: int) -> Vector3:
	var angle = (float(index) / float(swarm_count)) * TAU
	return player_pos + Vector3(cos(angle) * surrounding_radius, 0, sin(angle) * surrounding_radius)

func clear_by_dodge(dodging: bool) -> bool:
	return dodging

func is_weak() -> bool:
	return health < 50.0
