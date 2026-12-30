extends Node
## Save migration to v2.1.

func is_old_save(data: Dictionary) -> bool:
	return not data.has("faction_standing")

func migrate(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	if not out.has("faction_standing"):
		out["faction_standing"] = {
			"counting_house": 0,
			"docks_union": 0,
			"old_guard": 0,
		}
	if not out.has("save_version"):
		out["save_version"] = 2
	out["game_version"] = "v2.1"
	return out