extends Node3D
## Prison Warden boss: two phases, telegraphed heavy, trophy + reward.

var boss_type: int = 20
var health: float = 300.0
var max_health: float = 300.0
var phase: int = 1
var phase2_threshold: float = 0.5
var telegraph_time: float = 1.0
var reward: String = "warden_key"
var trophy: String = "warden_trophy"
var heavy_damage: float = 40.0
var _telegraphing: bool = false
var _telegraph_timer: float = 0.0
var _attack_ready: bool = false

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	if _telegraphing:
		_telegraph_timer -= delta
		if _telegraph_timer <= 0.0:
			_telegraphing = false
			_attack_ready = true

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		health = 0.0
	if phase == 1 and health <= max_health * phase2_threshold:
		phase = 2

func is_phase2() -> bool:
	return phase == 2

func start_heavy() -> void:
	_telegraphing = true
	_telegraph_timer = telegraph_time
	_attack_ready = false

func telegraphed_attack_can_hit(dodging: bool) -> bool:
	return _attack_ready and not dodging

func on_defeat() -> Array:
	return [trophy, reward]