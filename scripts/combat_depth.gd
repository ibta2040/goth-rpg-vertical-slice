extends Node
## Combat depth: finisher on low health enemies and dodge roll cost.

const FINISHER_THRESHOLD: float = 0.2
const FINISHER_DAMAGE: float = 100.0
const DODGE_STAMINA_COST: float = 20.0
const DODGE_COOLDOWN: float = 1.5

var cooldown_remaining: float = 0.0

func finisher_threshold() -> float:
	return FINISHER_THRESHOLD

func can_finish(current_health: float, max_health: float) -> bool:
	if max_health <= 0.0:
		return false
	if current_health <= 0.0:
		return false
	return current_health / max_health < FINISHER_THRESHOLD

func finisher_available(current_health: float, max_health: float) -> bool:
	return can_finish(current_health, max_health)

func finisher_damage() -> float:
	return FINISHER_DAMAGE

func use_finisher(current_health: float, max_health: float) -> bool:
	return can_finish(current_health, max_health)

func dodge_stamina_cost() -> float:
	return DODGE_STAMINA_COST

func dodge_cooldown() -> float:
	return DODGE_COOLDOWN

func can_dodge(stamina: float) -> bool:
	if stamina < DODGE_STAMINA_COST:
		return false
	return cooldown_remaining <= 0.0

func start_dodge(stamina: float) -> float:
	if not can_dodge(stamina):
		return stamina
	cooldown_remaining = DODGE_COOLDOWN
	return stamina - DODGE_STAMINA_COST

func tick(delta: float) -> void:
	cooldown_remaining = max(0.0, cooldown_remaining - delta)

func dodge_ready() -> bool:
	return cooldown_remaining <= 0.0

func reset() -> void:
	cooldown_remaining = 0.0