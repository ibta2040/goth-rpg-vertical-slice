extends Node
## Arena pit fight in the undercity prison.

var current_wave: int = 0
var max_waves: int = 3
var wave_active: bool = false
var enemies_alive: int = 0
var crowd_shout: String = ""
var rest_point: Vector3 = Vector3.ZERO
var rewards: Array = ["wave1_reward", "wave2_reward", "wave3_reward"]
var tier: int = 1
var tier2_unlocked: bool = false
var tier2_rewards: Array = ["tier2_wave1_reward", "tier2_wave2_reward", "tier2_wave3_reward"]

func start_arena(selected_tier: int = 1) -> bool:
	if selected_tier == 2 and not tier2_unlocked:
		return false
	tier = selected_tier
	current_wave = 0
	wave_active = false
	enemies_alive = 0
	crowd_shout = "Fight!"
	next_wave()
	return true

func next_wave() -> void:
	if current_wave >= max_waves:
		wave_active = false
		enemies_alive = 0
		crowd_shout = "Victory!"
		return
	current_wave += 1
	wave_active = true
	var base: int = current_wave + 1
	if tier == 2:
		enemies_alive = base + 2
	else:
		enemies_alive = base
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
	if tier == 2:
		if current_wave - 1 < tier2_rewards.size():
			return str(tier2_rewards[current_wave - 1])
	return str(rewards[current_wave - 1])

func is_complete() -> bool:
	return current_wave >= max_waves and not wave_active and enemies_alive == 0

func unlock_tier2() -> bool:
	if not is_complete():
		return false
	tier2_unlocked = true
	return true

func reset() -> void:
	current_wave = 0
	wave_active = false
	enemies_alive = 0
	crowd_shout = ""
	rest_point = Vector3.ZERO
	tier = 1