extends Node
## Reuse projectiles instead of creating new ones.

var pool: Array = []
var created_count_value: int = 0
var reused_count_value: int = 0
var max_pool_size: int = 16

func pool_size() -> int:
	return pool.size()

func max_pool() -> int:
	return max_pool_size

func acquire() -> Dictionary:
	if pool.size() > 0:
		reused_count_value += 1
		return pool.pop_back()
	created_count_value += 1
	return {"id": created_count_value, "in_use": true}

func release(projectile: Dictionary) -> void:
	if projectile == null:
		return
	if pool.size() < max_pool_size:
		projectile["in_use"] = false
		pool.append(projectile)

func created_count() -> int:
	return created_count_value

func reused_count() -> int:
	return reused_count_value

func reuse_ratio() -> float:
	var total: int = created_count_value + reused_count_value
	if total == 0:
		return 0.0
	return float(reused_count_value) / float(total)