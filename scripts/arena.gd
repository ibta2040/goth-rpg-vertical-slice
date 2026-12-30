extends Node
## Arena pit fight in the undercity prison.

var current_wave: int = 0
var max_waves: int = 3
var wave_active: bool = false
var enemies_alive: int = 0
var crowd_shout: String = ""
var rest_point: Vector3 = Vector3.ZERO
var rewards: Array = ["wave1_reward", "wave2_reward", "wave3_reward"]

func start_arena() -> void:
	current_wave = 0
	wave_active = false
	enemies_alive = 0
	crowd_shout = "Fight!"
	next_wave()

func next_wave() -> void:
	if current_wave >= max_waves:
		wave_active = false
		enemies_alive = 0
		crowd_shout = "Victory!"
		return
	current_wave += 1
	wave_active = true
	enemies_alive = current_wave + 1
	crowd_shout = "Wave %d!" % current_wave

func enemy_killed() -> void:
	if not wave_active:
		return
	enemies_alive = max(0, enemies_alive - 1)
	if enemies_alive <= 0:
		wave_active = false
		crowd_shout = "Wave cleared!"
		rest_point = Vector3(0, 0, 0)

func claim_reward() -> String:
	if current_wave < 1 or current_wave > rewards.size():
		return ""
	return str(rewards[current_wave - 1])

func is_complete() -> bool:
	return current_wave >= max_waves and not wave_active and enemies_alive == 0

func reset() -> void:
	current_wave = 0
	wave_active = false
	enemies_alive = 0
	crowd_shout = ""
	rest_point = Vector3.ZERO