extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var run_speed: float = 7.0
@export var sprint_speed: float = 10.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var gravity: float = 9.8

var camera_pivot: Node3D
var camera: Camera3D
var health: float = 100.0
var max_health: float = 100.0
var stamina: float = 100.0
var max_stamina: float = 100.0
var is_attacking: bool = false
var is_blocking: bool = false
var stagger_timer: float = 0.0
var dodge_iframes: float = 0.0
var is_mounted: bool = false
var near_stable: bool = false
var is_dodging: bool = false
var attack_cooldown: float = 0.0
var dodge_timer: float = 0.0
var locked_target: Node3D = null
var sfx_player: AudioStreamPlayer
var footstep_player: AudioStreamPlayer
var mount_player: AudioStreamPlayer

func _ready() -> void:
	add_to_group("player")
	camera_pivot = $CameraPivot
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "SFX"
	add_child(sfx_player)
	footstep_player = AudioStreamPlayer.new()
	footstep_player.bus = "SFX"
	add_child(footstep_player)
	mount_player = AudioStreamPlayer.new()
	mount_player.bus = "SFX"
	add_child(mount_player)
	camera = $CameraPivot/Camera3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# optional CC0 model (fallback to primitive if missing)
	var glb = null
	if FileAccess.file_exists("res://assets/models/character-human.glb"):
		glb = load("res://assets/models/character-human.glb")
	if glb:
		var model = glb.instantiate()
		add_child(model)
		var mi = get_node_or_null("MeshInstance3D")
		if mi:
			mi.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity * GameManager.mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity * GameManager.mouse_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -1.2, 1.2)
	if event.is_action_pressed("pause"):
		GameManager.save_settings()
		get_tree().paused = not get_tree().paused

func _physics_process(delta: float) -> void:
	# gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# stamina regen
	if stamina < max_stamina:
		stamina = min(max_stamina, stamina + 15.0 * delta)

	# wanted decay
	GameManager.decay_wanted(delta)
	# near stable check
	near_stable = false
	for s in get_tree().get_nodes_in_group("stable"):
		if s is Node3D and global_position.distance_to(s.global_position) < 4.0:
			near_stable = true

	# attack cooldown
	if attack_cooldown > 0:
		attack_cooldown -= delta
	# stagger
	if stagger_timer > 0:
		stagger_timer -= delta
	# dodge i-frames
	if dodge_iframes > 0:
		dodge_iframes -= delta

	# dodge timer
	if is_dodging:
		dodge_timer -= delta
		if dodge_timer <= 0:
			is_dodging = false

	# movement input
	var input_dir = Vector3.ZERO
	if Input.is_action_pressed("move_forward"):
		input_dir -= transform.basis.z
	if Input.is_action_pressed("move_back"):
		input_dir += transform.basis.z
	if Input.is_action_pressed("move_left"):
		input_dir -= transform.basis.x
	if Input.is_action_pressed("move_right"):
		input_dir += transform.basis.x
	input_dir = input_dir.normalized()

	var speed = walk_speed
	if is_mounted:
		speed = 14.0
	elif Input.is_action_pressed("sprint"):
		speed = sprint_speed
	elif Input.is_action_pressed("move_forward") and Input.is_action_pressed("move_left") == false:
		speed = run_speed

	# dodge
	if Input.is_action_just_pressed("dodge") and stamina >= 20 and not is_dodging:
		is_dodging = true
		dodge_timer = 0.4
		dodge_iframes = 0.35
		stamina -= 20
		var dodge_dir = input_dir if input_dir != Vector3.ZERO else -transform.basis.z
		velocity = dodge_dir * sprint_speed * 1.5
		velocity.y = 0

	if not is_dodging:
		velocity.x = input_dir.x * speed
		velocity.z = input_dir.z * speed

	# jump
	if Input.is_action_just_pressed("jump") and is_on_floor() and stamina >= 10:
		velocity.y = jump_velocity
		stamina -= 10

	# block
	is_blocking = Input.is_action_pressed("block")

	# mount toggle
	if Input.is_action_just_pressed("interact") and near_stable:
		is_mounted = not is_mounted
		if is_mounted and FileAccess.file_exists("res://assets/audio/hoof.wav"):
			mount_player.stream = load("res://assets/audio/hoof.wav")
			mount_player.play()
	# dismount with dodge
	if Input.is_action_just_pressed("dodge") and is_mounted:
		is_mounted = false

	# attacks
	if Input.is_action_just_pressed("attack_light") and attack_cooldown <= 0 and stamina >= 10:
		_do_attack("light")
	if Input.is_action_just_pressed("attack_heavy") and attack_cooldown <= 0 and stamina >= 25:
		_do_attack("heavy")

	# lock on
	if Input.is_action_just_pressed("lock_on"):
		_toggle_lock()
	if input_dir != Vector3.ZERO and is_on_floor():
		if not footstep_player.playing:
			footstep_player.stream = load("res://assets/audio/footstep.wav")
			footstep_player.play()
	move_and_slide()
	if global_position.y < 0.0:
		global_position.y = 0.0
		velocity.y = 0.0

func _do_attack(type: String) -> void:
	is_attacking = true
	if type == "light":
		attack_cooldown = 0.5
		stamina -= 10
	else:
		attack_cooldown = 1.0
		stamina -= 25
	# wind-up so hits can be read
	await get_tree().create_timer(0.15).timeout
	# check hits
	var space = get_world_3d().direct_space_state
	var origin = global_position + Vector3(0, 1, 0)
	var forward = -transform.basis.z
	var query = PhysicsRayQueryParameters3D.create(origin, origin + forward * 2.0)
	var result = space.intersect_ray(query)
	if result and result.collider and result.collider.has_method("take_damage"):
		var dmg = 15.0 if type == "light" else 35.0
		sfx_player.stream = load("res://assets/audio/sword_hit.wav")
		sfx_player.play()
		result.collider.take_damage(dmg, self)
	# hit effect puff on self? handled by enemy
	# reset attacking flag after short delay
	await get_tree().create_timer(0.3).timeout
	is_attacking = false

func _toggle_lock() -> void:
	# find nearest enemy
	var nearest = null
	var best_dist = 15.0
	for e in get_tree().get_nodes_in_group("enemies"):
		if e is Node3D:
			var d = global_position.distance_to(e.global_position)
			if d < best_dist:
				best_dist = d
				nearest = e
	locked_target = nearest

func take_damage(amount: float, attacker: Node) -> void:
	if dodge_iframes > 0:
		return
	if is_blocking:
		amount *= 0.3
		stamina -= 15
		if stamina < 0:
			stamina = 0
	stagger_timer = 0.15
	if health <= 0:
		return
	health -= amount
	sfx_player.stream = load("res://assets/audio/hit_taken.wav")
	sfx_player.play()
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
		health = 0
		die()

func die() -> void:
	GameManager.save_game()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func heal(amount: float) -> void:
	health = min(max_health, health + amount)

func add_xp(amount: int) -> void:
	GameManager.xp += amount
	if GameManager.xp >= GameManager.level * 100:
		GameManager.xp = 0
		GameManager.level += 1
		max_health += 10
		max_stamina += 10
		health = max_health
		stamina = max_stamina
