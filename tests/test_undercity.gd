extends Node

func _ready() -> void:
	var passed := 0
	var failed := 0
	func chk(cond: bool, name: String) -> void:
		if cond:
			passed += 1
		else:
			failed += 1
			print("FAIL: " + name)
	# state + gear
	UndercityState.reset_state()
	UndercityState.add_gear("lantern")
	chk(UndercityState.has_gear("lantern"), "gear add")
	UndercityState.apply_wet(50.0)
	chk(UndercityState.wet_status < 50.0, "lantern reduces wet")
	# traps
	chk(UndercityTraps.trigger_trap("spike", Vector3.ZERO) == 15.0, "spike trap")
	chk(UndercityTraps.open_hidden_wall("prison") != "", "hidden wall")
	chk(UndercityTraps.unlock_door("prison", true) == true, "locked door")
	# bosses
	var b = load("res://scripts/boss_prison_warden.gd").new()
	b.take_damage(200.0)
	chk(b.is_phase2() == true, "warden phase2")
	var p = load("res://scripts/boss_pump_beast.gd").new()
	p.take_damage(150.0)
	chk(p.is_phase2() == true, "pump beast phase2")
	# enemies
	var j = load("res://scripts/enemy_jailer.gd").new()
	chk(j.is_broken_by_dodge(true) == true, "jailer dodge")
	var s = load("res://scripts/enemy_sewer_brute.gd").new()
	chk(s.is_parryable() == false, "brute parry window")
	# world
	chk(UndercityWorld != null, "world autoload")
	chk(UndercityWorld.door_node != null, "city door")
	chk(UndercityWorld.ladder_node != null, "sewer ladder")
	print("passed=%d failed=%d" % [passed, failed])
	get_tree().quit()
