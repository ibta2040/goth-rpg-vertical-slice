extends Node
## Shows difficulty and wet status in the undercity HUD.

var _label: Label = null

func _process(_delta: float) -> void:
	for game in get_tree().get_nodes_in_group("game"):
		var hud = game.get_node_or_null("HUD")
		if hud == null:
			continue
		if hud.get_node_or_null("UndercityHUD") == null:
			_label = Label.new()
			_label.name = "UndercityHUD"
			_label.position = Vector2(10, 10)
			hud.add_child(_label)
		else:
			_label = hud.get_node("UndercityHUD")
		if _label:
			_label.text = "Difficulty: %s | Wet: %d" % [GameManager.difficulty, int(UndercityState.wet_status)]
