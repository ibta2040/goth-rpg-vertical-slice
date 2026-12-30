extends Node
## Minimap markers.

var enabled: bool = true

func toggle() -> void:
	enabled = not enabled

func set_enabled(value: bool) -> void:
	enabled = value

func nearest(items: Array, player: Vector2) -> Vector2:
	if items.is_empty():
		return player
	var best: Vector2 = items[0]
	var best_dist: float = player.distance_to(items[0])
	for it in items:
		var d: float = player.distance_to(it)
		if d < best_dist:
			best_dist = d
			best = it
	return best

func markers(player: Vector2, quest_marker: Vector2, shops: Array, guards: Array) -> Dictionary:
	if not enabled:
		return {"enabled": false}
	return {
		"enabled": true,
		"player": player,
		"quest": quest_marker,
		"shop": nearest(shops, player),
		"guard": nearest(guards, player),
	}