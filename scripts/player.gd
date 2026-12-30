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
var world_bounds: Vector2 = Vector2(29.0, 29.0)
var parry_window: float = 0.25
var perfect_block_count: int = 0
var last_perfect_block: bool = false
var backstab_bonus: float = 1.5
var last_backstab: bool = false
var is_poisoned: bool = false
var poisoned: bool = false
var poison_timer: float = 0.0
var poison_dps: float = 3.0
var heavy_stamina_cost: float = 25.0
var dodge_trail_enabled: bool = true
var shake_timer: float = 0.0
var shake_duration: float = 0.0
var shake_intensity: float = 0.0
var block_start_time: float = -1.0
var footstep_timer: float = 0.0
var sfx_player: AudioStreamPlayer
var footstep_player: AudioStreamPlayer
var mount_player: AudioStreamPlayer
var _anim_player: AnimationPlayer = null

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
	var glb_path := "res://assets/models/character-human.glb"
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
		# find animation player
		_anim_player = _find_anim_player(model)
		if _anim_player and _anim_player.has_animation("idle"):
			_anim_player.play("idle")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity * GameManager.mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity * GameManager.mouse_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -1.2, 1.2)
	if event.is_action_pressed("pause"):
		GameManager.save_settings()
		get_tree().paused = not get_tree().paused
	# quick save / load
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			if not _in_menu():
				GameManager.save_game()
				_show_quick_note("Saved")
		elif event.keycode == KEY_F9:
			if not _in_menu():
				GameManager.load_game()
				_show_quick_note("Loaded")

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
	if footstep_timer > 0.0:
		footstep_timer -= delta
	# stagger
	if stagger_timer > 0:
		stagger_timer -= delta
	# poison tick
	if is_poisoned:
		poison_timer -= delta
		health = max(0.0, health - poison_dps * delta)
		if poison_timer <= 0.0:
			clear_poison()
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
		clear_poison()
		is_dodging = true
		dodge_timer = 0.4
		dodge_iframes = 0.35
		stamina -= 20
		if dodge_trail_enabled:
			_spawn_dodge_trail()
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
	if Input.is_action_just_pressed("block"):
		block_start_time = Time.get_ticks_msec() / 1000.0
	last_perfect_block = false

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
	if Input.is_action_just_pressed("attack_heavy") and attack_cooldown <= 0 and stamina >= heavy_stamina_cost:
		_do_attack("heavy")

	# lock on
	if Input.is_action_just_pressed("lock_on"):
		_toggle_lock()
	if input_dir != Vector3.ZERO and is_on_floor():
		if footstep_timer <= 0.0:
			Sound.play("footstep")
			footstep_timer = 0.35
	move_and_slide()
	clamp_to_world()

func _do_attack(type: String) -> void:
	is_attacking = true
	if type == "light":
		attack_cooldown = 0.5
		stamina -= 10
	else:
		attack_cooldown = 1.0
		stamina -= heavy_stamina_cost
	# wind-up so hits can be read
	await get_tree().create_timer(0.15).timeout
	# check hits
	var space = get_world_3d().direct_space_state
	var origin = global_position + Vector3(0, 1, 0)
	var forward = -transform.basis.z
	var query = PhysicsRayQueryParameters3D.create(origin, origin + forward * 2.0)
	var result = space.intersect_ray(query)
	last_backstab = false
	if result and result.collider and result.collider.has_method("take_damage"):
		var dmg = (15.0 if type == "light" else 35.0) + float(GameManager.weapon_bonus)
		# backstab bonus when attacking from behind
		if result.collider is Node3D:
			var to_player = (global_position - result.collider.global_position).normalized()
			var enemy_forward = -result.collider.transform.basis.z
			if to_player.dot(enemy_forward) < -0.5:
				dmg *= backstab_bonus
				last_backstab = true
		Sound.play("sword_hit")
		result.collider.take_damage(dmg, self)
		if type == "heavy":
			_screen_shake(0.25, 0.2)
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
	amount = max(1.0, amount - float(GameManager.armor_bonus))
	if dodge_iframes > 0:
		return
	if is_blocking:
		var now = Time.get_ticks_msec() / 1000.0
		if block_start_time >= 0.0 and now - block_start_time <= parry_window:
			perfect_block_count += 1
			last_perfect_block = true
			stamina = min(max_stamina, stamina + 10.0)
			return
		amount *= 0.3
		stamina -= 15
		if stamina < 0:
			stamina = 0
	if is_blocking:
		Sound.play("sword_block")
	stagger_timer = 0.15
	if health <= 0:
		return
	health -= amount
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

func _process(delta: float) -> void:
	_update_anim()
	if shake_timer > 0.0:
		shake_timer -= delta
		var amt = shake_intensity * clamp(shake_timer / max(shake_duration, 0.001), 0.0, 1.0)
		camera_pivot.position = Vector3(randf_range(-amt, amt), randf_range(-amt, amt), 0.0)
		if shake_timer <= 0.0:
			shake_timer = 0.0
			camera_pivot.position = Vector3.ZERO

func clamp_to_world() -> void:
	if global_position.y < 0.0:
		global_position.y = 0.0
		velocity.y = 0.0
	global_position.x = clamp(global_position.x, -world_bounds.x, world_bounds.x)
	global_position.z = clamp(global_position.z, -world_bounds.y, world_bounds.y)

func _screen_shake(intensity: float, duration: float) -> void:
	shake_intensity = intensity
	shake_duration = duration
	shake_timer = duration

func _spawn_dodge_trail() -> void:
	if not dodge_trail_enabled:
		return
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.6, 0.1, 0.6)
	mi.mesh = bm
	if get_parent():
		get_parent().add_child(mi)
		mi.global_position = global_position
		var tw = create_tween()
		tw.tween_property(mi, "scale", Vector3(2.0, 0.1, 2.0), 0.3)
		tw.tween_property(mi, "transparency", 1.0, 0.3)
		tw.tween_callback(mi.queue_free)

func die() -> void:
	GameManager.save_game()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func apply_slow(duration: float) -> void:
	# simple slow flag
	var tw = create_tween()
	tw.tween_interval(duration)

func heal(amount: float) -> void:
	health = min(max_health, health + amount)

func apply_poison(duration: float, dps: float) -> void:
	is_poisoned = true
	poisoned = true
	poison_timer = duration
	poison_dps = dps

func clear_poison() -> void:
	is_poisoned = false
	poisoned = false
	poison_timer = 0.0

func _is_parrying() -> bool:
	return last_perfect_block

func add_xp(amount: int) -> void:
	GameManager.xp += amount
	if GameManager.xp >= GameManager.level * 100:
		GameManager.xp = 0
		GameManager.level += 1
		max_health += 10
		max_stamina += 10
		health = max_health
		stamina = max_stamina

func _in_menu() -> bool:
	var scene = get_tree().current_scene
	if scene == null:
		return true
	var path = scene.scene_file_path
	if path.find("menu") >= 0:
		return true
	return get_tree().paused

func _show_quick_note(text: String) -> void:
	var lbl = Label3D.new()
	lbl.text = text
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(lbl)
	lbl.global_position = global_position + Vector3(0, 2.5, 0)
	var tw = create_tween()
	tw.tween_property(lbl, "global_position", lbl.global_position + Vector3(0, 1.0, 0), 1.0)
	tw.tween_callback(lbl.queue_free)

func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r = _find_anim_player(c)
		if r:
			return r
	return null

func _update_anim() -> void:
	if _anim_player == null:
		# primitive fallback: simple bob/lean
		var mi = get_node_or_null("MeshInstance3D")
		if mi and mi.visible:
			var bob = 0.0
			if velocity.length() > 0.1:
				bob = sin(Time.get_ticks_msec() * 0.01) * 0.05
			mi.position.y = 1.0 + bob
		return
	var moving = velocity.length() > 0.1
	if is_attacking:
		if _anim_player.has_animation("attack-melee-right"):
			if _anim_player.current_animation != "attack-melee-right":
				_anim_player.play("attack-melee-right")
	elif moving:
		if _anim_player.has_animation("walk"):
			if _anim_player.current_animation != "walk":
				_anim_player.play("walk")
	else:
		if _anim_player.has_animation("idle"):
			if _anim_player.current_animation != "idle":
				_anim_player.play("idle")