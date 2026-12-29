extends Node3D
## Sewer Brute: idle, patrol, chase, windup, attack, stagger, dead. Slow, high damage, weak to parry.

enum State { IDLE, PATROL, CHASE, WINDUP, ATTACK, STAGGER, DEAD }

var state: int = State.IDLE
var enemy_type: int = 15
var health: float = 120.0
var max_health: float = 120.0
var damage: float = 25.0
var speed: float = 1.5
var chase_range: float = 10.0
var slam_range: float = 4.0
var telegraph_time: float = 1.2
var parry_window: float = 0.3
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
			if _player_in_range(slam_range):
				start_slam()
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
		_state_timer = 0.2

func deal_damage() -> void:
	if is_instance_valid(player):
		if player.has_method("take_damage"):
			player.take_damage(damage)
	GameManager.health = max(0.0, GameManager.health - damage)

func start_slam() -> void:
	if state == State.DEAD:
		return
	state = State.WINDUP
	_state_timer = telegraph_time

func can_hit(player_pos: Vector3, enemy_pos: Vector3, dodging: bool, parrying: bool) -> bool:
	if state != State.ATTACK:
		return false
	if parrying:
		return false
	if dodging:
		return false
	var dist: float = enemy_pos.distance_to(player_pos)
	return dist <= slam_range

func is_parryable() -> bool:
	return state == State.WINDUP and _state_timer <= parry_window

func is_parryable_window() -> bool:
	return is_parryable()