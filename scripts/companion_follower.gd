extends Node3D
## Companion follower with a small state machine.

enum State { FOLLOW, FIGHT, WAIT, DOWN }

var state: int = State.FOLLOW
var health: float = 80.0
var max_health: float = 80.0
var move_speed: float = 3.5
var attack_damage: float = 12.0
var attack_range: float = 2.0
var player: Node = null

func _ready() -> void:
	add_to_group("companions")

func set_player(p: Node) -> void:
	player = p

func toggle_wait() -> void:
	if state == State.DOWN:
		return
	if state == State.WAIT:
		state = State.FOLLOW
	else:
		state = State.WAIT

func take_damage(amount: float) -> void:
	if state == State.DOWN:
		return
	health = max(0.0, health - amount)
	if health <= 0.0:
		state = State.DOWN

func revive() -> void:
	if state == State.DOWN:
		health = max_health
		state = State.FOLLOW

func update_state(has_enemy_near: bool) -> void:
	if state == State.DOWN or state == State.WAIT:
		return
	if has_enemy_near:
		state = State.FIGHT
	else:
		state = State.FOLLOW

func is_following() -> bool:
	return state == State.FOLLOW

func is_fighting() -> bool:
	return state == State.FIGHT

func is_waiting() -> bool:
	return state == State.WAIT

func is_down() -> bool:
	return state == State.DOWN
