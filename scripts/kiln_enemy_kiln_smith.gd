extends Node3D
## Kiln Smith: slow, heavy hammer hit.

var health: float = 80.0
var speed: float = 1.2
var damage: float = 12.0
var hammer_damage: float = 35.0

func _ready() -> void:
	add_to_group("enemy")

func hammer_hit(target: Node) -> void:
	if is_instance_valid(target) and target.has_method("take_damage"):
		target.take_damage(hammer_damage)