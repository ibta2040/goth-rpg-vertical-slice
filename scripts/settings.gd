extends Control

func _ready() -> void:
	$VBox/VolSlider.value = GameManager.master_volume
	if has_node("VBox/MusicSlider"):
		$VBox/MusicSlider.value = GameManager.music_volume
	if has_node("VBox/SfxSlider"):
		$VBox/SfxSlider.value = GameManager.sfx_volume
	$VBox/SensSlider.value = GameManager.mouse_sensitivity
	if has_node("VBox/DifficultyOption"):
		var dopt = $VBox/DifficultyOption
		dopt.clear()
		for d in ["Story", "Normal", "Hard"]:
			dopt.add_item(d)
		var idx = ["Story", "Normal", "Hard"].find(GameManager.difficulty)
		if idx >= 0:
			dopt.selected = idx
		dopt.item_selected.connect(_on_difficulty)
	$VBox/VolSlider.value_changed.connect(_on_vol)
	if has_node("VBox/MusicSlider"):
		$VBox/MusicSlider.value_changed.connect(_on_music)
	if has_node("VBox/SfxSlider"):
		$VBox/SfxSlider.value_changed.connect(_on_sfx)
	$VBox/SensSlider.value_changed.connect(_on_sens)
	if has_node("VBox/FullscreenBtn"):
		$VBox/FullscreenBtn.pressed.connect(_on_fullscreen)
	$VBox/BackBtn.pressed.connect(_on_back)
	if has_node("VBox/KeyList"):
		$VBox/KeyList.text = "WASD move, Shift sprint, Space jump, Ctrl dodge, LMB light, RMB heavy, Q block, T lock, E interact, Esc pause, M map"

func _on_vol(v: float) -> void:
	GameManager.set_volume(v)

func _on_music(v: float) -> void:
	GameManager.set_music_volume(v)

func _on_sfx(v: float) -> void:
	GameManager.set_sfx_volume(v)

func _on_sens(v: float) -> void:
	GameManager.mouse_sensitivity = v

func _on_difficulty(idx: int) -> void:
	var opts = ["Story", "Normal", "Hard"]
	if idx >= 0 and idx < opts.size():
		GameManager.set_difficulty(opts[idx])
		GameManager.save_settings()

func _on_fullscreen() -> void:
	Sound.play("ui_click")
	var mode = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused

func _on_back() -> void:
	Sound.play("ui_click")
	GameManager.save_settings()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
