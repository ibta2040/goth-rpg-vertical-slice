extends Control

var click_player: AudioStreamPlayer

func _ready() -> void:
	click_player = AudioStreamPlayer.new()
	click_player.bus = "SFX"
	add_child(click_player)
	$PlayBtn.pressed.connect(_on_play)
	$SettingsBtn.pressed.connect(_on_settings)
	$QuitBtn.pressed.connect(_on_quit)

func _play_click() -> void:
	click_player.stream = load("res://assets/audio/ui_click.wav")
	click_player.play()

func _on_play() -> void:
	_play_click()
	get_tree().change_scene_to_file("res://scenes/intro.tscn")

func _on_settings() -> void:
	_play_click()
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_quit() -> void:
	_play_click()
	get_tree().quit()
