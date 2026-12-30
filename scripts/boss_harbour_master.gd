extends CharacterBody3D

@export var health: float = 200.0
var max_health: float = 200.0
var phase: int = 1
var is_dead: bool = false
var reward_gear: String = "harbour_master_hook"

func _ready() -> void:
	add_to_group("bosses")
	add_to_group("enemies")

func take_damage(amount: float, attacker: Node) -> void:
	if is_dead:
		return
	health -= amount
	if health <= max_health * 0.5 and phase == 1:
		phase = 2
	if health <= 0.0:
		is_dead = true
		queue_free()

func phase_one_attack() -> String:
	return "net_and_hook"

func phase_two_summon() -> int:
	return 2

func get_reward() -> String:
	return reward_gear

func is_boss() -> bool:
	return true