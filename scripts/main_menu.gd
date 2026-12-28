extends Control

func _ready() -> void:
	$PlayBtn.pressed.connect(_on_play)
	$SettingsBtn.pressed.connect(_on_settings)
	$QuitBtn.pressed.connect(_on_quit)

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/intro.tscn")

func _on_settings() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_quit() -> void:
	get_tree().quit()
