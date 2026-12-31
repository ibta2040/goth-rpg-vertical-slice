extends Node3D
## Row Enforcer: shield, calls help.

var health: float = 90.0
var is_dead: bool = false
var speed: float = 1.5
var shield_up: bool = true
var called_help: bool = false
var help_called: bool = false
var summoned: Array = []

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("enemies")

func has_shield() -> bool:
	return shield_up

func shield() -> bool:
	return shield_up

func is_shielded() -> bool:
	return shield_up

func lower_shield() -> void:
	shield_up = false

func call_help() -> Array:
	if called_help:
		return summoned.duplicate()
	called_help = true
	help_called = true
	summoned = ["lamp_thief_elite"]
	return summoned.duplicate()

func called_for_help() -> bool:
	return called_help

func help_count() -> int:
	return summoned.size()

func take_damage(amount: float) -> void:
	if shield_up:
		amount = amount * 0.5
	health -= amount
	if health < 0.0:
		health = 0.0
	if health <= 0.0:
		is_dead = true
