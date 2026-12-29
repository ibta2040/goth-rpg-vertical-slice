extends Node3D
## Rat Swarm: idle, patrol, chase, windup, attack, stagger, dead. Fast, weak, groups.

enum State { IDLE, PATROL, CHASE, WINDUP, ATTACK, STAGGER, DEAD }

var state: int = State.IDLE
var enemy_type: int = 14
var health: float = 30.0
var max_health: float = 30.0
var damage: float = 4.0
var speed: float = 6.0
var chase_range: float = 10.0
var attack_range: float = 1.5
var swarm_count: int = 8
var surrounding_radius: float = 3.0
var _state_timer: float = 0.0
var _attack_done: bool = false
var player: Node = null

func _ready() -> void:
	add_to_group("enemy")
	set_process(true)

func _process(delta: float) -> void:
	if state == State.DEAD:
		return
	if not is_instance_valid(player):
		player = _find_player()
	match state:
		State.IDLE:
			if _player_in_range(chase_range):
				state = State.CHASE
		State.CHASE:
			_do_chase(delta)
			if _player_in_range(attack_range):
				state = State.WINDUP
				_state_timer = 0.25
		State.WINDUP:
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.ATTACK
				_state_timer = 0.15
				_attack_done = false
		State.ATTACK:
			_state_timer -= delta
			if not _attack_done:
				_attack_done = true
				deal_damage()
			if _state_timer <= 0.0:
				state = State.CHASE
		State.STAGGER:
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE

func _find_player() -> Node:
	for p in get_tree().get_nodes_in_group("player"):
		return p
	return null

func _player_in_range(r: float) -> bool:
	if not is_instance_valid(player) or not (player is Node3D):
		return false
	return global_position.distance_to(player.global_position) <= r

func _do_chase(delta: float) -> void:
	if not is_instance_valid(player) or not (player is Node3D):
		return
	var dir: Vector3 = player.global_position - global_position
	dir.y = 0.0
	if dir.length() > 0.1:
		global_position += dir.normalized() * speed * delta

func take_damage(amount: float) -> void:
	if state == State.DEAD:
		return
	health -= amount
	if health <= 0.0:
		health = 0.0
		state = State.DEAD
	else:
		state = State.STAGGER
		_state_timer = 0.15

func deal_damage() -> void:
	if is_instance_valid(player):
		if player.has_method("take_damage"):
			player.take_damage(damage)
	GameManager.health = max(0.0, GameManager.health - damage)

func surround(player_pos: Vector3, index: int) -> Vector3:
	var angle = (float(index) / float(swarm_count)) * TAU
	return player_pos + Vector3(cos(angle) * surrounding_radius, 0, sin(angle) * surrounding_radius)

func clear_by_dodge(dodging: bool) -> bool:
	return dodging

func is_weak() -> bool:
	return health < 50.0