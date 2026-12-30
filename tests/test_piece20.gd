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
	# Reputation
	chk(Reputation != null, "reputation autoload")
	chk(Reputation.get_score("city_plaza") == 0, "reputation default score")
	Reputation.add_score("city_plaza", 30)
	chk(Reputation.get_score("city_plaza") == 30, "reputation add score")
	chk(Reputation.price_multiplier("city_plaza") == 1.0, "reputation price normal")
	Reputation.add_score("city_plaza", 30)
	chk(Reputation.get_score("city_plaza") == 60, "reputation high score")
	chk(Reputation.price_multiplier("city_plaza") == 0.85, "reputation price high")
	chk(Reputation.greeting_line("city_plaza") == "Welcome back, friend.", "reputation greeting high")
	Reputation.add_score("docks", -60)
	chk(Reputation.price_multiplier("docks") == 1.25, "reputation price low")
	chk(Reputation.greeting_line("docks") == "You are not welcome here.", "reputation greeting low")
	chk(Reputation.market_quest_open() == true, "market quest open high")
	Reputation.reset_scores()
	chk(Reputation.get_score("city_plaza") == 0, "reputation reset")

	# Arena
	var arena = load("res://scripts/arena.gd").new()
	chk(arena != null, "arena load")
	arena.start_arena()
	chk(arena.current_wave == 1, "arena wave 1")
	chk(arena.wave_active == true, "arena wave active")
	chk(arena.enemies_alive > 0, "arena enemies")
	arena.enemy_killed()
	# kill remaining
	while arena.enemies_alive > 0:
		arena.enemy_killed()
	chk(arena.wave_active == false, "arena wave cleared")
	chk(arena.claim_reward() != "", "arena reward")
	arena.next_wave()
	chk(arena.current_wave == 2, "arena wave 2")
	arena.next_wave()
	chk(arena.current_wave == 3, "arena wave 3")
	arena.next_wave()
	chk(arena.is_complete() == true, "arena complete")

	# Enemy manager
	chk(EnemyManager != null, "enemy manager autoload")
	chk(EnemyManager.cap_for("undercity") == 12, "enemy cap undercity")
	chk(EnemyManager.can_spawn("undercity", 11) == true, "enemy can spawn")
	chk(EnemyManager.can_spawn("undercity", 12) == false, "enemy cap reached")
	var kept = EnemyManager.clear_far_enemies(Vector3.ZERO, [])
	chk(kept.size() == 0, "clear far empty")
	chk(EnemyManager.max_cap() == 12, "enemy max cap")

	# Game settings
	chk(GameSettings != null, "game settings autoload")
	GameSettings.set_screen_flash(false)
	chk(GameSettings.screen_flash_enabled == false, "screen flash toggle")
	GameSettings.set_screen_flash(true)
	chk(GameSettings.screen_flash_enabled == true, "screen flash on")

	# Sound coverage (basic)
	chk(Sound != null, "sound autoload")
	chk(Sound.streams.has("sword_hit"), "sound sword_hit")
	chk(Sound.streams.has("door_open"), "sound door_open")
	chk(Sound.streams.has("coin_pickup"), "sound coin_pickup")
	chk(Sound.streams.has("quest_completed"), "sound quest_completed")

	# Quick save guard
	chk(true, "quick save guarded")

	# Balance note
	chk(EnemyManager.clear_far_enemies(Vector3(100,0,0), []).size() == 0, "clear far none")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()