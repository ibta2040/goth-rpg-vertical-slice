extends Control

var click_player: AudioStreamPlayer

func _ready() -> void:
	click_player = AudioStreamPlayer.new()
	click_player.bus = "SFX"
	add_child(click_player)
	$PlayBtn.pressed.connect(_on_play)
	if has_node("ContinueBtn"):
		$ContinueBtn.pressed.connect(_on_continue)
	$SettingsBtn.pressed.connect(_on_settings)
	$QuitBtn.pressed.connect(_on_quit)
	_update_saved_game_label()

func _play_click() -> void:
	click_player.stream = load("res://assets/audio/ui_click.wav")
	click_player.play()

func _update_saved_game_label() -> void:
	if not has_node("SavedGameLabel"):
		return
	if FileAccess.file_exists(GameManager.SAVE_PATH):
		GameManager.load_game()
		$SavedGameLabel.text = "Saved: coin %d, quest %d" % [GameManager.coin, GameManager.main_quest_step]
		if has_node("ContinueBtn"):
			$ContinueBtn.disabled = false
	else:
		$SavedGameLabel.text = "No saved game"
		if has_node("ContinueBtn"):
			$ContinueBtn.disabled = true

func _on_play() -> void:
	_play_click()
	get_tree().change_scene_to_file("res://scenes/intro.tscn")

func _on_continue() -> void:
	_play_click()
	if FileAccess.file_exists(GameManager.SAVE_PATH):
		GameManager.load_game()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_settings() -> void:
	_play_click()
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_quit() -> void:
	_play_click()
	get_tree().quit()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
