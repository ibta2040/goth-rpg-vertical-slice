extends Control

signal choice_made(index: int, text: String)

var current_choices: Array = []
var locks_input: bool = false

func _process(_delta: float) -> void:
	var lbl = get_node_or_null("Panel/TextLabel")
	if lbl:
		var sz = get_viewport().get_visible_rect().size
		lbl.add_theme_font_size_override("font_size", int(clamp(sz.y * 0.028, 12, 28)))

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
