extends Node
## Draws undercity map markers.

class_name UndercityMapMarkers

var _marker: Control = null

func _process(_delta: float) -> void:
	for game in get_tree().get_nodes_in_group("game"):
		var mp = game.get_node_or_null("MapPanel")
		if mp == null:
			continue
		if mp.get_node_or_null("UndercityMapMarkers") == null:
			_marker = Control.new()
			_marker.name = "UndercityMapMarkers"
			_marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_marker.draw.connect(_draw_markers.bind(_marker))
			mp.add_child(_marker)
		else:
			_marker = mp.get_node("UndercityMapMarkers")
		if _marker:
			_marker.queue_redraw()

func _to_map(pos: Vector3) -> Vector2:
	return Vector2(100.0 + pos.x * 1.5, 100.0 + pos.z * 1.5)

func _draw_markers(c: Control) -> void:
	for room in MapData.ROOMS:
		if str(room.get("district", "")) != "undercity":
			continue
		var r: Vector3 = room.get("position", Vector3.ZERO)
		var sz: Vector2 = room.get("size", Vector2(40, 30))
		c.draw_rect(Rect2(_to_map(r) - sz * 0.5, sz), Color(0.4, 0.35, 0.3, 0.5), false)
	# pump room
	c.draw_rect(Rect2(_to_map(Vector3(50, -6, 12)) - Vector2(8, 6), Vector2(16, 12)), Color(0.5, 0.4, 0.2, 0.6), true)
	# boss rooms
	c.draw_rect(Rect2(_to_map(Vector3(12, -6, 18)) - Vector2(8, 6), Vector2(16, 12)), Color(0.6, 0.2, 0.2, 0.6), true)
	c.draw_rect(Rect2(_to_map(Vector3(48, -6, 42)) - Vector2(8, 6), Vector2(16, 12)), Color(0.6, 0.2, 0.2, 0.6), true)
	# fast travel points
	c.draw_circle(_to_map(Vector3(5, 0, 0)), 4.0, Color(0.2, 0.8, 0.2))
	c.draw_circle(_to_map(Vector3(30, -6, 0)), 4.0, Color(0.2, 0.8, 0.2))
	# player dot
	for p in get_tree().get_nodes_in_group("player"):
		if p is Node3D:
			c.draw_circle(_to_map(p.global_position), 3.0, Color(1, 1, 0))
