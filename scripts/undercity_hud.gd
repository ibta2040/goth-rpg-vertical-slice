extends CanvasLayer
## Undercity HUD, now with Burn status.

var status_labels: Array = []
var burn_label: Label = null
var burn_visible: bool = true

func _ready() -> void:
	build_hud()

func build_hud() -> void:
	var panel := PanelContainer.new()
	add_child(panel)
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	var wet := Label.new()
	wet.text = "Wet: 0"
	vbox.add_child(wet)
	status_labels.append(wet)
	var health := Label.new()
	health.text = "Health: 100"
	vbox.add_child(health)
	status_labels.append(health)
	burn_label = Label.new()
	burn_label.text = "Burn: 0"
	vbox.add_child(burn_label)
	status_labels.append(burn_label)

func update_burn(value: float) -> void:
	if burn_label:
		burn_label.text = "Burn: %d" % int(value)

func show_burn(value: bool) -> void:
	burn_visible = value
	if burn_label:
		burn_label.visible = value

func status_count() -> int:
	return status_labels.size()

func has_burn_label() -> bool:
	return burn_label != null

func burn_text() -> String:
	if burn_label:
		return burn_label.text
	return ""

func clear() -> void:
	status_labels.clear()
	burn_label = null