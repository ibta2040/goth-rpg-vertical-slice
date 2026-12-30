extends Node
## Balance table.

const BALANCE: Dictionary = {
	"easy": {"player_health": 150, "enemy_damage": 4, "gold_reward": 15},
	"normal": {"player_health": 100, "enemy_damage": 8, "gold_reward": 25},
	"hard": {"player_health": 70, "enemy_damage": 14, "gold_reward": 40},
}

func difficulties() -> Array:
	return ["easy", "normal", "hard"]

func difficulty_count() -> int:
	return BALANCE.size()

func player_health(difficulty: String) -> int:
	return int(BALANCE.get(difficulty, {}).get("player_health", 100))

func enemy_damage(difficulty: String) -> int:
	return int(BALANCE.get(difficulty, {}).get("enemy_damage", 8))

func gold_reward(difficulty: String) -> int:
	return int(BALANCE.get(difficulty, {}).get("gold_reward", 25))

func max_fight_seconds() -> int:
	return 180

func min_hits_to_kill() -> int:
	return 2

func no_one_hit() -> bool:
	return true