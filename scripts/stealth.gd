extends Node
## Stealth: patrol cones and suspicion.

var cones: Array = [
	{"pos": Vector2(0, 0), "dir": Vector2(1, 0), "angle": 45.0, "range": 5.0},
	{"pos": Vector2(10, 0), "dir": Vector2(0, 1), "angle": 45.0, "range": 5.0},
]
var hidden_path: Array = [Vector2(5, 5), Vector2(6, 6)]
var suspicion: float = 0.0
var max_suspicion: float = 100.0
var guards_sent: int = 0

func in_cone(point: Vector2, cone: Dictionary) -> bool:
	var to_point: Vector2 = point - cone["pos"]
	if to_point.length() > float(cone["range"]):
		return false
	var angle: float = rad_to_deg(cone["dir"].angle_to(to_point))
	return abs(angle) <= float(cone["angle"]) * 0.5

func in_any_cone(point: Vector2) -> bool:
	for c in cones:
		if in_cone(point, c):
			return true
	return false

func on_hidden_path(point: Vector2) -> bool:
	for p in hidden_path:
		if point.distance_to(p) < 1.0:
			return true
	return false

func tick(delta: float, point: Vector2, hiding: bool) -> void:
	if in_any_cone(point) and not hiding:
		suspicion = min(max_suspicion, suspicion + 40.0 * delta)
	else:
		suspicion = max(0.0, suspicion - 20.0 * delta)
	if suspicion >= max_suspicion:
		guards_sent += 1
		suspicion = 0.0

func reset() -> void:
	suspicion = 0.0
	guards_sent = 0