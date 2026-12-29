extends Control

@onready var volume_slider: HSlider = $VBoxContainer/VolumeSlider
@onready var music_slider: HSlider = $VBoxContainer/MusicSlider
@onready var sfx_slider: HSlider = $VBoxContainer/SFXSlider
@onready var sens_slider: HSlider = $VBoxContainer/SensSlider
@onready var difficulty_option: OptionButton = $VBoxContainer/DifficultyOption

func _ready() -> void:
	volume_slider.value = GameManager.master_volume
	music_slider.value = GameManager.music_volume
	sfx_slider.value = GameManager.sfx_volume
	sens_slider.value = GameManager.mouse_sensitivity
	volume_slider.value_changed.connect(func(v): GameManager.set_volume(v))
	music_slider.value_changed.connect(func(v): GameManager.set_music_volume(v))
	sfx_slider.value_changed.connect(func(v): GameManager.set_sfx_volume(v))
	sens_slider.value_changed.connect(func(v): GameManager.mouse_sensitivity = v)
	if difficulty_option:
		difficulty_option.clear()
		difficulty_option.add_item("Story")
		difficulty_option.add_item("Normal")
		difficulty_option.add_item("Hard")
		var idx = ["Story", "Normal", "Hard"].find(GameManager.difficulty)
		if idx >= 0:
			difficulty_option.selected = idx
		difficulty_option.item_selected.connect(_on_difficulty_selected)

func _on_difficulty_selected(i: int) -> void:
	var opts = ["Story", "Normal", "Hard"]
	if i >= 0 and i < opts.size():
		GameManager.set_difficulty(opts[i])
		GameManager.save_settings()

func _on_back_pressed() -> void:
	GameManager.save_settings()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
