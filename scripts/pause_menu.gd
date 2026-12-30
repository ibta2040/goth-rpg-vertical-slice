extends Control

func _ready() -> void:
	if has_node("Panel/ResumeBtn"):
		$Panel/ResumeBtn.pressed.connect(_on_resume)
	if has_node("Panel/SaveBtn"):
		$Panel/SaveBtn.pressed.connect(_on_save)
	if has_node("Panel/QuitBtn"):
		$Panel/QuitBtn.pressed.connect(_on_quit)
	# settings controls
	if has_node("Panel/MusicSlider"):
		$Panel/MusicSlider.value = GameManager.music_volume
		$Panel/MusicSlider.value_changed.connect(_on_music)
	if has_node("Panel/SoundSlider"):
		$Panel/SoundSlider.value = GameManager.sfx_volume
		$Panel/SoundSlider.value_changed.connect(_on_sound)
	if has_node("Panel/FlashToggle"):
		$Panel/FlashToggle.button_pressed = GameSettings.screen_flash_enabled
		$Panel/FlashToggle.toggled.connect(_on_flash)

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

func _on_music(v: float) -> void:
	GameManager.set_music_volume(v)
	GameManager.save_settings()

func _on_sound(v: float) -> void:
	GameManager.set_sfx_volume(v)
	GameManager.save_settings()

func _on_flash(enabled: bool) -> void:
	GameSettings.set_screen_flash(enabled)