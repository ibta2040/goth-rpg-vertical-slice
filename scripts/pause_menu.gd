extends Control

func _ready() -> void:
	$Panel/ResumeBtn.pressed.connect(_on_resume)
	$Panel/SaveBtn.pressed.connect(_on_save)
	$Panel/QuitBtn.pressed.connect(_on_quit)

func _process(_delta: float) -> void:
	visible = get_tree().paused

func _on_resume() -> void:
	Sound.play("ui_click")
	get_tree().paused = false

func _on_save() -> void:
	Sound.play("ui_click")
	GameManager.save_game()

func _on_quit() -> void:
	Sound.play("ui_click")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
