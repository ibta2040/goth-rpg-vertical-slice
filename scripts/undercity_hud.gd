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
			var burn_val := 0
			var bs = get_node_or_null("/root/BurnStatus")
			if bs and bs.has_method("burn_value"):
				burn_val = int(bs.burn_value())
			var blind_val := 0
			var bs2 = get_node_or_null("/root/BlindedStatus")
			if bs2 and bs2.has_method("blind_value"):
				blind_val = int(bs2.blind_value())
			var chill_val := 0
			var cs = get_node_or_null("/root/ChilledStatus")
			if cs and cs.has_method("chilled_value"):
				chill_val = int(cs.chilled_value())
			_label.text = "Difficulty: %s | Wet: %d | Burn: %d | Blinded: %d | Chilled: %d" % [GameManager.difficulty, int(UndercityState.wet_status), burn_val, blind_val, chill_val]