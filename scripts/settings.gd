extends Control

func _ready() -> void:
	$VBox/VolSlider.value = GameManager.master_volume
	$VBox/SensSlider.value = GameManager.mouse_sensitivity
	$VBox/VolSlider.value_changed.connect(_on_vol)
	$VBox/SensSlider.value_changed.connect(_on_sens)
	$VBox/BackBtn.pressed.connect(_on_back)

func _on_vol(v: float) -> void:
	GameManager.set_volume(v)

func _on_sens(v: float) -> void:
	GameManager.mouse_sensitivity = v

func _on_back() -> void:
	GameManager.save_settings()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
