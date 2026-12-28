extends Control

func _ready() -> void:
	await get_tree().create_timer(5.0).timeout
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		get_tree().change_scene_to_file("res://scenes/game.tscn")
