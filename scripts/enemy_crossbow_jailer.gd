extends Node3D
## Crossbow jailer: shoots and steps back.

enum State { IDLE, PATROL, CHASE, WINDUP, ATTACK, STAGGER, DEAD }

var state: int = State.IDLE
var enemy_type: int = 16
var health: float = 50.0
var max_health: float = 50.0
var damage: float = 8.0
var speed: float = 2.0
var chase_range: float = 14.0
var shoot_range: float = 10.0
var step_back: float = 3.0
var _state_timer: float = 0.0
var _attack_done: bool = false
var player: Node = null

func _ready() -> void:
	add_to_group("enemy")
	set_process(true)
	var dm = GameManager.difficulty_multiplier(true)
	var hm = GameManager.difficulty_multiplier(false)
	damage *= dm
	health *= hm
	max_health = health

func _process(delta: float) -> void:
	if state == State.DEAD:
		return
	if not is_instance_valid(player):
		player = _find_player()
	_state_timer = max(0.0, _state_timer - delta)
	match state:
		State.IDLE:
			if _player_in_range(chase_range):
				state = State.CHASE
		State.CHASE:
			_do_chase(delta)
			if _player_in_range(shoot_range):
				state = State.WINDUP
				_state_timer = 0.6
		State.WINDUP:
			if _state_timer <= 0.0:
				state = State.ATTACK
				_state_timer = 0.2
				_attack_done = false
		State.ATTACK:
			if not _attack_done:
				_attack_done = true
				_deal_damage()
				_step_back(delta)
			if _state_timer <= 0.0:
				state = State.CHASE
		State.STAGGER:
			if _state_timer <= 0.0:
				state = State.CHASE

func _find_player() -> Node:
	for p in get_tree().get_nodes_in_group("player"):
		return p
	return null

func _player_in_range(r: float) -> bool:
	if not (player is Node3D):
		return false
	return global_position.distance_to(player.global_position) <= r

func _do_chase(delta: float) -> void:
	if not (player is Node3D):
		return
	var dir: Vector3 = player.global_position - global_position
	dir.y = 0.0
	if dir.length() > 0.1:
		global_position += dir.normalized() * speed * delta

func _deal_damage() -> void:
	if player and player.has_method("take_damage"):
		player.take_damage(damage, self)
	GameManager.health = max(0.0, GameManager.health - damage)
	UndercityCombatFeel.flash(self)
	UndercityCombatFeel.spawn_damage_number(global_position, damage)
	if damage >= 10.0:
		UndercityCombatFeel.freeze(0.05)

func _step_back(delta: float) -> void:
	if not (player is Node3D):
		return
	var dir: Vector3 = global_position - player.global_position
	dir.y = 0.0
	if dir.length() > 0.1:
		global_position += dir.normalized() * step_back * delta

func take_damage(amount: float) -> void:
	if state == State.DEAD:
		return
	health -= amount
	UndercityCombatFeel.flash(self)
	UndercityCombatFeel.spawn_damage_number(global_position, amount)
	if health <= 0.0:
		health = 0.0
		state = State.DEAD
		UndercityLoot.drop_loot(enemy_type, global_position)
	else:
		state = State.STAGGER
		_state_timer = 0.2

func is_crossbow_jailer() -> bool:
	return true
