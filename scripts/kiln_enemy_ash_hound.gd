extends Node3D
## Ash Hound: fast, lunges.

var health: float = 30.0
var speed: float = 4.5
var damage: float = 8.0
var lunge_damage: float = 16.0

func _ready() -> void:
	add_to_group("enemy")

func lunge(target: Node) -> void:
	if is_instance_valid(target) and target.has_method("take_damage"):
		target.take_damage(lunge_damage)