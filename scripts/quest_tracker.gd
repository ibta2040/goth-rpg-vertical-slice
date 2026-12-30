extends Node
## Quest tracker HUD: shows the current goal and distance.

const DEFAULT_GOAL: String = "Reach the Ashen Foothills"
var goal_text: String = DEFAULT_GOAL
var goal_position: Vector3 = Vector3(120, 0, 80)
var player_position: Vector3 = Vector3.ZERO
var _label: Label = null

func _process(_delta: float) -> void:
	for game in get_tree().get_nodes_in_group("game"):
		var hud = game.get_node_or_null("HUD")
		if hud == null:
			continue
		if hud.get_node_or_null("QuestTrackerHUD") == null:
			_label = Label.new()
			_label.name = "QuestTrackerHUD"
			_label.position = Vector2(10, 40)
			hud.add_child(_label)
		else:
			_label = hud.get_node("QuestTrackerHUD")
		if _label:
			_label.text = tracker_text()

func set_goal(text: String, target: Vector3 = Vector3(999, 999, 999)) -> void:
	goal_text = text
	if target.x != 999.0:
		goal_position = target

func set_target(position: Vector3) -> void:
	goal_position = position

func set_player_position(position: Vector3) -> void:
	player_position = position

func update_player_position(position: Vector3) -> void:
	player_position = position

func goal() -> String:
	return goal_text

func current_goal() -> String:
	return goal_text

func distance() -> float:
	return player_position.distance_to(goal_position)

func distance_meters() -> int:
	return int(round(distance()))

func distance_text() -> String:
	return "%d m" % distance_meters()

func tracker_text() -> String:
	return "Goal: %s | %s" % [goal_text, distance_text()]

func text() -> String:
	return tracker_text()

func reset() -> void:
	goal_text = DEFAULT_GOAL
	goal_position = Vector3(120, 0, 80)
	player_position = Vector3.ZERO