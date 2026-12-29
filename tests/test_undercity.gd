extends Node

var passed := 0
var failed := 0

func chk(cond: bool, test_name: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		print("FAIL: " + test_name)

func _ready() -> void:
	UndercityState.reset_state()
	UndercityState.add_gear("lantern")
	chk(UndercityState.has_gear("lantern"), "gear add")

	UndercityState.apply_wet(50.0)
	chk(UndercityState.wet_status < 50.0, "lantern reduces wet")

	chk(UndercityTraps.trigger_trap("spike", Vector3.ZERO) == 15.0, "spike trap")
	chk(UndercityTraps.open_hidden_wall("prison") != "", "hidden wall")
	chk(UndercityTraps.unlock_door("prison", true) == true, "locked door")

	var warden = load("res://scripts/boss_prison_warden.gd").new()
	warden.take_damage(200.0)
	chk(warden.is_phase2() == true, "warden phase2")

	var beast = load("res://scripts/boss_pump_beast.gd").new()
	beast.take_damage(150.0)
	chk(beast.is_phase2() == true, "pump beast phase2")

	var jailer = load("res://scripts/enemy_jailer.gd").new()
	chk(jailer.is_broken_by_dodge(true) == true, "jailer dodge")

	var brute = load("res://scripts/enemy_sewer_brute.gd").new()
	chk(brute.is_parryable() == false, "brute parry window")

	chk(UndercityWorld != null, "world autoload")
	chk(UndercityWorld.door_node != null, "city door")
	chk(UndercityWorld.ladder_node != null, "sewer ladder")
	chk(UndercityWorld.get_node_or_null("Sewers") != null, "sewers built")
	chk(UndercityWorld.get_node_or_null("Prison") != null, "prison built")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()
