extends Node3D
## Jailer: idle, patrol, chase, windup, attack, stagger, dead. Chain pull and telegraphed heavy.

enum State { IDLE, PATROL, CHASE, WINDUP, ATTACK, STAGGER, DEAD }

var state: int = State.IDLE
var enemy_type: int = 13
var health: float = 60.0
var max_health: float = 60.0
var damage: float = 12.0
var heavy_damage: float = 30.0
var speed: float = 2.5
var chase_range: float = 12.0
var attack_range: float = 2.5
var pull_range: float = 8.0
var pull_cooldown: float = 3.0
var heavy_telegraph: float = 1.0
var _pull_timer: float = 0.0
var _state_timer: float = 0.0
var _attack_done: bool = false
var patrol_points: Array = []
var patrol_index: int = 0
var player: Node = null

func _ready() -> void:
	add_to_group("enemy")
	set_process(true)

func _process(delta: float) -> void:
	if state == State.DEAD:
		return
	if not is_instance_valid(player):
		player = _find_player()
	_pull_timer = max(0.0, _pull_timer - delta)
	match state:
		State.IDLE:
			if _player_in_range(chase_range):
				state = State.CHASE
			elif not patrol_points.is_empty():
				state = State.PATROL
		State.PATROL:
			_do_patrol(delta)
			if _player_in_range(chase_range):
				state = State.CHASE
		State.CHASE:
			_do_chase(delta)
			if _player_in_range(attack_range):
				start_heavy()
		State.WINDUP:
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.ATTACK
				_state_timer = 0.2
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

func _do_patrol(delta: float) -> void:
	if patrol_points.is_empty():
		return
	var target: Vector3 = patrol_points[patrol_index]
	var dir: Vector3 = target - global_position
	dir.y = 0.0
	if dir.length() > 0.5:
		global_position += dir.normalized() * speed * delta
	else:
		patrol_index = (patrol_index + 1) % patrol_points.size()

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
		_state_timer = 0.3

func deal_damage() -> void:
	if is_instance_valid(player):
		if player.has_method("take_damage"):
			player.take_damage(damage)
	GameManager.health = max(0.0, GameManager.health - damage)

func try_pull(player_pos: Vector3, enemy_pos: Vector3) -> Vector3:
	if _pull_timer > 0.0:
		return player_pos
	var dist := enemy_pos.distance_to(player_pos)
	if dist <= pull_range:
		_pull_timer = pull_cooldown
		var dir: Vector3 = (enemy_pos - player_pos).normalized()
		return player_pos + dir * min(3.0, dist)
	return player_pos

func start_heavy() -> void:
	if state == State.DEAD:
		return
	state = State.WINDUP
	_state_timer = heavy_telegraph

func heavy_can_hit(dodging: bool) -> bool:
	return state == State.ATTACK and not dodging

func patrol_next() -> Vector3:
	if patrol_points.is_empty():
		return Vector3.ZERO
	patrol_index = (patrol_index + 1) % patrol_points.size()
	return patrol_points[patrol_index]

func is_broken_by_dodge(dodging: bool) -> bool:
	return dodging