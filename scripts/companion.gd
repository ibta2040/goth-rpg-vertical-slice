extends CharacterBody3D

@export var health: float = 80.0
@export var move_speed: float = 3.5
@export var attack_damage: float = 12.0
@export var attack_range: float = 2.0

var gravity: float = 9.8
var player: Node3D = null
var attack_timer: float = 0.0
var is_dead: bool = false
var is_companion: bool = true
var companion_name: String = "Lyra"
var quest_step: int = 0
var ability_unlocked: bool = false
var ability_cooldown: float = 0.0
var ability_active: float = 0.0
var ability_draw_attention: bool = false
var level: int = 1
var kills: int = 0
var gear_item: String = ""
var level_up_line: String = "I grow stronger."

func _ready() -> void:
	add_to_group("companions")
	if GameManager.companion_ability_unlocked:
		ability_unlocked = true

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	if player == null:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player = players[0]
	if player:
		var to_player = player.global_position - global_position
		var dist = to_player.length()
		if dist > 2.0:
			var dir = to_player.normalized()
			velocity.x = dir.x * move_speed
			velocity.z = dir.z * move_speed
		else:
			velocity.x = 0.0
			velocity.z = 0.0
		if attack_timer > 0.0:
			attack_timer -= delta
		else:
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and not bool(enemy.get("is_dead")) and global_position.distance_to(enemy.global_position) <= attack_range:
					if enemy.has_method("take_damage"):
						enemy.take_damage(attack_damage, self)
						attack_timer = 1.0
						break
	move_and_slide()

func trigger_ability() -> bool:
	if not ability_unlocked:
		return false
	if ability_cooldown > 0.0:
		return false
	ability_active = 4.0
	ability_cooldown = 12.0
	ability_draw_attention = true
	return true

func _process(delta: float) -> void:
	if ability_cooldown > 0.0:
		ability_cooldown -= delta
	if ability_active > 0.0:
		ability_active -= delta
		if ability_active <= 0.0:
			ability_draw_attention = false

func add_kill() -> void:
	kills += 1
	if kills >= level * 10 and level < 3:
		level += 1
		kills = 0

func equip_gear(item: String) -> void:
	gear_item = item

func apply_gear(item: String) -> void:
	gear_item = item
	attack_damage += 5.0

func get_level_up_line() -> String:
	return level_up_line

func take_damage(amount: float, attacker: Node) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0.0:
		is_dead = true
		queue_free()
