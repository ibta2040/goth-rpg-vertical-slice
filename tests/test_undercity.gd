extends Node

func _ready() -> void:
	var passed := 0
	var failed := 0
	UndercityState.reset_state()
	UndercityState.add_gear("lantern")
	if UndercityState.has_gear("lantern"):
		passed += 1
	else:
		failed += 1
		print("FAIL: gear add")
	UndercityState.apply_wet(50.0)
	if UndercityState.wet_status < 50.0:
		passed += 1
	else:
		failed += 1
		print("FAIL: lantern reduces wet")
	if UndercityTraps.trigger_trap("spike", Vector3.ZERO) == 15.0:
		passed += 1
	else:
		failed += 1
		print("FAIL: spike trap")
	if UndercityTraps.open_hidden_wall("prison") != "":
		passed += 1
	else:
		failed += 1
		print("FAIL: hidden wall")
	if UndercityTraps.unlock_door("prison", true) == true:
		passed += 1
	else:
		failed += 1
		print("FAIL: locked door")
	var b = load("res://scripts/boss_prison_warden.gd").new()
	b.take_damage(200.0)
	if b.is_phase2() == true:
		passed += 1
	else:
		failed += 1
		print("FAIL: warden phase2")
	print("passed=%d failed=%d" % [passed, failed])
	get_tree().quit()
