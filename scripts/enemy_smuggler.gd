extends CharacterBody3D

@export var health: float = 40.0
@export var move_speed: float = 3.0
@export var attack_damage: float = 8.0
@export var attack_range: float = 2.5

var gravity: float = 9.8
var is_dead: bool = false
var net_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	velocity.x = 0.0
	velocity.z = 0.0
	move_and_slide()

func take_damage(amount: float, attacker: Node) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0.0:
		is_dead = true
		queue_free()

func throw_net(target: Node) -> void:
	if target and target.has_method("apply_slow"):
		target.apply_slow(2.0)

func is_smuggler() -> bool:
	return true