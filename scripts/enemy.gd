extends CharacterBody3D

enum EnemyType { GUARD, CUTTHROAT, CHAMPION }

@export var enemy_type: EnemyType = EnemyType.GUARD
@export var health: float = 50.0
@export var move_speed: float = 3.0
@export var attack_range: float = 1.5
@export var damage: float = 10.0
@export var attack_cooldown: float = 1.2

var gravity: float = 9.8
var player: Node3D = null
var attack_timer: float = 0.0
var is_dead: bool = false

func _ready() -> void:
	add_to_group("enemies")
	match enemy_type:
		EnemyType.GUARD:
			health = 60.0; move_speed = 3.0; damage = 12.0
		EnemyType.CUTTHROAT:
			health = 35.0; move_speed = 4.5; damage = 18.0
		EnemyType.CHAMPION:
			health = 120.0; move_speed = 2.5; damage = 25.0
	# optional CC0 model (fallback to primitive if missing)
	var glb = null
	if FileAccess.file_exists("res://assets/models/character-orc.glb"):
		glb = load("res://assets/models/character-orc.glb")
	if glb:
		var model = glb.instantiate()
		add_child(model)
		var mi = get_node_or_null("MeshInstance3D")
		if mi:
			mi.visible = false

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta

	if attack_timer > 0:
		attack_timer -= delta

	# find player
	if player == null:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player = players[0]
	if player == null:
		move_and_slide()
		return

	var to_player = player.global_position - global_position
	var dist = to_player.length()
	to_player = to_player.normalized()

	if dist < 12.0:
		# face player
		look_at(player.global_position, Vector3.UP)
		rotation.x = 0
		rotation.z = 0
		if dist > attack_range:
			velocity.x = to_player.x * move_speed
			velocity.z = to_player.z * move_speed
		else:
			velocity.x = 0
			velocity.z = 0
			if attack_timer <= 0:
				_attack_player()
	else:
		velocity.x = 0
		velocity.z = 0

	move_and_slide()

func _attack_player() -> void:
	attack_timer = attack_cooldown
	if player and player.has_method("take_damage"):
		player.take_damage(damage, self)

func take_damage(amount: float, attacker: Node) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		die()

func die() -> void:
	is_dead = true
	GameManager.add_coin(10 if enemy_type == EnemyType.GUARD else (15 if enemy_type == EnemyType.CUTTHROAT else 40))
	# reputation effect: killing guards lowers Vane reputation
	if enemy_type == EnemyType.GUARD:
		GameManager.add_reputation("Vane", -2)
		GameManager.add_wanted(1)
	remove_from_group("enemies")
	queue_free()
