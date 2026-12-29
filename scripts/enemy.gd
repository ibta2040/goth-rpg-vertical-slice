extends CharacterBody3D

enum EnemyType { GUARD, CUTTHROAT, CHAMPION, SKIRMISHER, ARMORED, RANGED, BOSS, SHIELD }

@export var enemy_type: EnemyType = EnemyType.GUARD
@export var health: float = 50.0
@export var move_speed: float = 3.0
@export var attack_range: float = 1.5
@export var damage: float = 10.0
@export var attack_cooldown: float = 1.2

var gravity: float = 9.8
var player: Node3D = null
var attack_timer: float = 0.0
var windup_timer: float = 0.0
var stagger_timer: float = 0.0
var is_dead: bool = false
var is_fleeing: bool = false
var called_for_help: bool = false
var is_patrol_guard: bool = false
var guard_line: String = "Move along, citizen."
var patrol_offset: float = 0.0
var pending_damage: bool = false
var boss_phase: int = 1
var is_shield: bool = false
var keeps_distance: bool = false
var _anim_player: AnimationPlayer = null

func _ready() -> void:
	add_to_group("enemies")
	match enemy_type:
		EnemyType.GUARD:
			health = 60.0; move_speed = 3.0; damage = 12.0
		EnemyType.CUTTHROAT:
			health = 35.0; move_speed = 4.5; damage = 18.0
		EnemyType.CHAMPION:
			health = 120.0; move_speed = 2.5; damage = 25.0
		EnemyType.SKIRMISHER:
			health = 20.0; move_speed = 6.0; damage = 8.0
		EnemyType.ARMORED:
			health = 150.0; move_speed = 1.5; damage = 20.0
		EnemyType.RANGED:
			health = 40.0; move_speed = 2.0; damage = 15.0
		EnemyType.BOSS:
			health = 200.0; move_speed = 2.0; damage = 25.0
		EnemyType.SHIELD:
			health = 120.0; move_speed = 2.0; damage = 15.0
	# shield/archer flags
	is_shield = (enemy_type == EnemyType.SHIELD)
	keeps_distance = (enemy_type == EnemyType.RANGED)
	# patrol guard spoken line
	if is_patrol_guard:
		var garea = Area3D.new()
		add_child(garea)
		var gcol = CollisionShape3D.new()
		var gsh = SphereShape3D.new()
		gsh.radius = 2.5
		gcol.shape = gsh
		garea.add_child(gcol)
		garea.body_entered.connect(func(b):
			if b.is_in_group("player"):
				var root = get_tree().current_scene
				var db = null
				if root:
					db = root.get_node_or_null("DialogueBox")
				if db and db.has_method("show_dialogue"):
					db.show_dialogue(guard_line)
		)
	# optional CC0 model (fallback to primitive if missing)
	var glb = null
	var glb_path := "res://assets/models/character-orc.glb"
	if FileAccess.file_exists(glb_path):
		var _f = FileAccess.open(glb_path, FileAccess.READ)
		if _f and _f.get_length() > 0:
			_f.close()
			glb = load(glb_path)
		elif _f:
			_f.close()
	if glb:
		var model = glb.instantiate()
		model.name = "CC0Model"
		add_child(model)
		var mi = get_node_or_null("MeshInstance3D")
		if mi:
			mi.visible = false
		_anim_player = _find_anim_player(model)
		# color/size variants by type
		var col = Color(0.8, 0.4, 0.3)
		var scl = Vector3.ONE
		match enemy_type:
			EnemyType.GUARD: col = Color(0.6, 0.6, 0.7); scl = Vector3.ONE
			EnemyType.CUTTHROAT: col = Color(0.3, 0.5, 0.3); scl = Vector3(0.9, 0.9, 0.9)
			EnemyType.CHAMPION: col = Color(0.8, 0.3, 0.2); scl = Vector3(1.3, 1.3, 1.3)
			EnemyType.SKIRMISHER: col = Color(0.4, 0.7, 0.4); scl = Vector3(0.8, 0.8, 0.8)
			EnemyType.ARMORED: col = Color(0.5, 0.5, 0.55); scl = Vector3(1.1, 1.1, 1.1)
			EnemyType.RANGED: col = Color(0.4, 0.4, 0.7); scl = Vector3.ONE
			EnemyType.BOSS: col = Color(0.2, 0.2, 0.2); scl = Vector3(1.5, 1.5, 1.5)
			EnemyType.SHIELD: col = Color(0.7, 0.6, 0.3); scl = Vector3(1.1, 1.1, 1.1)
		model.scale = scl
		_tint_model(model, col)

var health_label: Label3D = null

func _process(_delta: float) -> void:
	_update_anim()
	if health_label == null:
		health_label = Label3D.new()
		health_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		health_label.font_size = 24
		add_child(health_label)
	if health_label:
		health_label.text = "HP %d" % int(health)
		health_label.global_position = global_position + Vector3(0, 2.2, 0)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta

	if stagger_timer > 0:
		stagger_timer -= delta
		velocity.x = 0
		velocity.z = 0
		move_and_slide()
		return

	if attack_timer > 0:
		attack_timer -= delta
	if windup_timer > 0:
		windup_timer -= delta
		if windup_timer <= 0 and pending_damage:
			_deal_damage()
			pending_damage = false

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

	# patrol guards only react when wanted level is high
	if is_patrol_guard and GameManager.wanted_level < 3:
		var t = Time.get_ticks_msec() / 1000.0
		velocity.x = sin(t * 0.7 + patrol_offset) * move_speed
		velocity.z = cos(t * 0.5 + patrol_offset) * move_speed * 0.4
		look_at(global_position + Vector3(velocity.x, 0, velocity.z), Vector3.UP)
		rotation.x = 0
		rotation.z = 0
		move_and_slide()
		return

	# flee when low health (except champion)
	if health < 20.0 and enemy_type != EnemyType.CHAMPION and enemy_type != EnemyType.BOSS:
		is_fleeing = true
	if is_fleeing:
		velocity.x = -to_player.x * move_speed * 1.5
		velocity.z = -to_player.z * move_speed * 1.5
		if dist > 18.0:
			is_fleeing = false
		move_and_slide()
		return

	if dist < 12.0:
		# face player
		look_at(player.global_position, Vector3.UP)
		rotation.x = 0
		rotation.z = 0
		# ranged enemy attacks from distance
		if enemy_type == EnemyType.RANGED:
			if dist > 4.0 and dist < 12.0:
				velocity.x = 0
				velocity.z = 0
				if attack_timer <= 0 and windup_timer <= 0:
					windup_timer = 0.5
					attack_timer = attack_cooldown
					pending_damage = true
				if windup_timer <= 0 and attack_timer > attack_cooldown - 0.1:
					# deal damage at end of windup
					pass
			elif dist <= 4.0:
				velocity.x = -to_player.x * move_speed
				velocity.z = -to_player.z * move_speed
		else:
			if dist > attack_range:
				velocity.x = to_player.x * move_speed
				velocity.z = to_player.z * move_speed
			else:
				velocity.x = 0
				velocity.z = 0
				if attack_timer <= 0 and windup_timer <= 0:
					windup_timer = 0.4
					attack_timer = attack_cooldown
					pending_damage = true
	else:
		velocity.x = 0
		velocity.z = 0

	move_and_slide()

func _deal_damage() -> void:
	if player and player.has_method("take_damage"):
		# ranged: only if within range
		if enemy_type == EnemyType.RANGED:
			if global_position.distance_to(player.global_position) <= 12.0:
				player.take_damage(damage, self)
		else:
			if global_position.distance_to(player.global_position) <= attack_range + 0.5:
				player.take_damage(damage, self)

func take_damage(amount: float, attacker: Node) -> void:
	if is_dead:
		return
	# shield enemy must be flanked: frontal hits do little damage
	if is_shield and attacker is Node3D:
		var to_attacker = (attacker.global_position - global_position).normalized()
		var forward = -transform.basis.z
		if to_attacker.dot(forward) > 0.5:
			amount *= 0.2
	health -= amount
	stagger_timer = 0.2
	if not called_for_help and not is_dead and health <= 20.0 and enemy_type != EnemyType.BOSS:
		called_for_help = true
		_call_for_help()
	if enemy_type == EnemyType.BOSS and boss_phase == 1 and health <= 100.0:
		boss_phase = 2
		move_speed *= 1.5
		damage *= 1.5
	# damage number
	var lbl = Label3D.new()
	lbl.text = str(int(amount))
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(lbl)
	lbl.global_position = global_position + Vector3(0, 2, 0)
	var tw = create_tween()
	tw.tween_property(lbl, "global_position", lbl.global_position + Vector3(0, 1.5, 0), 0.6)
	tw.tween_callback(lbl.queue_free)
	if health <= 0:
		die()

func _call_for_help() -> void:
	var game = get_tree().get_first_node_in_group("game")
	if game and game.has_method("can_spawn_enemy") and not game.can_spawn_enemy():
		return
	var enemy_scene = load("res://scenes/enemy.tscn")
	if enemy_scene == null:
		return
	var helper = enemy_scene.instantiate()
	helper.enemy_type = EnemyType.SKIRMISHER
	if get_parent():
		get_parent().add_child(helper)
		helper.global_position = global_position + Vector3(2, 0, 2)

func die() -> void:
	is_dead = true
	var coin_amt = 10
	match enemy_type:
		EnemyType.GUARD: coin_amt = 10
		EnemyType.CUTTHROAT: coin_amt = 15
		EnemyType.CHAMPION: coin_amt = 40
		EnemyType.SKIRMISHER: coin_amt = 5
		EnemyType.ARMORED: coin_amt = 25
		EnemyType.RANGED: coin_amt = 12
		EnemyType.BOSS: coin_amt = 100
	GameManager.add_coin(coin_amt)
	if enemy_type == EnemyType.BOSS:
		GameManager.xp += 50
		GameManager.inventory["boss_trophy"] = GameManager.inventory.get("boss_trophy", 0) + 1
		var game = get_tree().get_first_node_in_group("game")
		# game node may not be grouped; try parent
		if game == null and get_parent() and get_parent().has_method("_on_boss_defeated"):
			get_parent()._on_boss_defeated()
	# reputation effect: killing guards lowers Vane reputation
	if enemy_type == EnemyType.GUARD or enemy_type == EnemyType.ARMORED:
		GameManager.add_reputation("Vane", -2)
		GameManager.add_wanted(1)
	remove_from_group("enemies")
	queue_free()

func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r = _find_anim_player(c)
		if r:
			return r
	return null

func _tint_model(node: Node, color: Color) -> void:
	if node is MeshInstance3D:
		var mi = node as MeshInstance3D
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color
		mi.material_override = mat
	for c in node.get_children():
		_tint_model(c, color)

func _update_anim() -> void:
	if _anim_player == null:
		return
	var moving = velocity.length() > 0.1
	if moving:
		if _anim_player.has_animation("walk"):
			if _anim_player.current_animation != "walk":
				_anim_player.play("walk")
	else:
		if _anim_player.has_animation("idle"):
			if _anim_player.current_animation != "idle":
				_anim_player.play("idle")
