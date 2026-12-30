extends Node
## Compass strip at the top of the screen. Points to the tracked quest goal and shows north.

var goal_text: String = ""
var goal_position: Vector3 = Vector3.ZERO
var goal_set: bool = false
var player_position: Vector3 = Vector3.ZERO
var yaw_degrees: float = 0.0
var _label: Label = null

func _process(_delta: float) -> void:
	for game in get_tree().get_nodes_in_group("game"):
		var hud = game.get_node_or_null("HUD")
		if hud == null:
			continue
		if hud.get_node_or_null("CompassStripHUD") == null:
			_label = Label.new()
			_label.name = "CompassStripHUD"
			_label.position = Vector2(440, 8)
			_label.size = Vector2(400, 24)
			_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hud.add_child(_label)
		else:
			_label = hud.get_node("CompassStripHUD")
		if _label:
			_label.text = strip_text()

func set_player(position: Vector3, heading_degrees: float = 0.0) -> void:
	player_position = position
	yaw_degrees = fposmod(heading_degrees, 360.0)

func set_player_position(position: Vector3) -> void:
	player_position = position

func set_heading(heading_degrees: float) -> void:
	yaw_degrees = fposmod(heading_degrees, 360.0)

func set_tracked_goal(text: String, target: Vector3) -> void:
	goal_text = text
	goal_position = target
	goal_set = text.strip_edges() != ""

func set_tracked_quest(text: String, target: Vector3) -> void:
	set_tracked_goal(text, target)

func clear_goal() -> void:
	goal_text = ""
	goal_set = false

func sync_from_tracker() -> void:
	goal_text = QuestTracker.current_goal()
	goal_position = QuestTracker.goal_position
	goal_set = goal_text.strip_edges() != ""

func has_goal() -> bool:
	return goal_set

func goal() -> String:
	return goal_text

func distance_to_goal() -> float:
	return player_position.distance_to(goal_position)

func distance_text() -> String:
	return "%d m" % int(round(distance_to_goal()))

func bearing_to_goal() -> float:
	var d: Vector3 = goal_position - player_position
	if abs(d.x) < 0.0001 and abs(d.z) < 0.0001:
		return yaw_degrees
	return fposmod(rad_to_deg(atan2(d.x, -d.z)), 360.0)

func wrap_angle(angle: float) -> float:
	return fposmod(angle + 180.0, 360.0) - 180.0

func heading_to_goal() -> float:
	return wrap_angle(bearing_to_goal() - yaw_degrees)

func north_offset() -> float:
	return wrap_angle(0.0 - yaw_degrees)

func cardinal_for(degrees: float) -> String:
	var names: Array = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var idx: int = int(round(fposmod(degrees, 360.0) / 45.0)) % 8
	return str(names[idx])

func facing_cardinal() -> String:
	return cardinal_for(yaw_degrees)

func goal_side() -> String:
	if not goal_set:
		return "none"
	var h: float = heading_to_goal()
	if abs(h) <= 15.0:
		return "center"
	if h > 0.0:
		return "right"
	return "left"

func marker_offset() -> float:
	if not goal_set:
		return 0.0
	return heading_to_goal()

func north_label() -> String:
	return "N"

func offset_word(offset: float) -> String:
	if abs(offset) <= 15.0:
		return "ahead"
	if offset > 0.0:
		return "right %d" % int(round(abs(offset)))
	return "left %d" % int(round(abs(offset)))

func strip_text() -> String:
	var north: String = "N " + offset_word(north_offset())
	if not goal_set:
		return north
	return "%s | %s %s %s" % [north, goal_text, distance_text(), goal_side()]

func hud_text() -> String:
	return strip_text()

func reset() -> void:
	goal_text = ""
	goal_position = Vector3.ZERO
	goal_set = false
	player_position = Vector3.ZERO
	yaw_degrees = 0.0
