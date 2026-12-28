extends Control

const SLOT_PATHS := ["user://save_slot_1.json", "user://save_slot_2.json", "user://save_slot_3.json"]

func _ready() -> void:
	for i in range(3):
		var btn = get_node_or_null("Slot%dBtn" % (i + 1))
		if btn:
			btn.pressed.connect(func(): _on_slot_pressed(i + 1))

func _on_slot_pressed(slot: int) -> void:
	Sound.play("ui_click")
	if GameManager.slot_exists(slot):
		GameManager.load_slot(slot)
	else:
		GameManager.save_slot(slot)
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func slot_label(slot: int) -> String:
	if GameManager.slot_exists(slot):
		return "Slot %d: saved" % slot
	return "Slot %d: empty" % slot
