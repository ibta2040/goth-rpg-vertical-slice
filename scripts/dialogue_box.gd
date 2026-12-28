extends Control

signal choice_made(index: int, text: String)

var current_choices: Array = []
var locks_input: bool = false

func show_dialogue(text: String, choices: Array = []) -> void:
	if visible:
		return
	$Panel/TextLabel.text = text
	# clear previous choices
	for c in $Panel/Choices.get_children():
		c.queue_free()
	current_choices = choices
	if choices.size() == 0:
		# auto-close after 3 sec
		visible = true
		await get_tree().create_timer(3.0).timeout
		visible = false
		return
	for i in choices.size():
		var btn = Button.new()
		btn.text = choices[i]
		btn.pressed.connect(func(): _on_choice(i, choices[i]))
		$Panel/Choices.add_child(btn)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	visible = true

func _on_choice(index: int, text: String) -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	choice_made.emit(index, text)

func hide_box() -> void:
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
