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
	chk(SiegeNight != null, "siege night autoload")
	chk(Arena != null, "arena autoload")

	# Siege start
	GameManager.coin = 100
	GameManager.inventory = {"sword": 1}
	Reputation.reset_scores()
	RecentEvents.reset()
	SiegeNight.reset_state()
	chk(SiegeNight.start_siege() == true, "siege starts")
	chk(SiegeNight.siege_active == true, "siege active")
	chk(SiegeNight.current_wave == 1, "first wave")
	chk(SiegeNight.enemies_remaining == 3, "first wave size")
	chk(SiegeNight.dark_mode == true, "night dark")
	chk(SiegeNight.gate_glow != null, "gate glow")
	chk(SiegeNight.helper_count() >= 2, "helpers join")
	chk(SiegeNight.helper_count() <= 4, "helper cap")
	chk(SiegeNight.has_method("play_battle_music"), "battle music hook")

	# Wave progression
	SiegeNight.enemy_defeated()
	SiegeNight.enemy_defeated()
	SiegeNight.enemy_defeated()
	chk(SiegeNight.current_wave == 2, "second wave")
	chk(SiegeNight.enemies_remaining == 5, "second wave size")

	# Barricades
	GameManager.coin = 100
	SiegeNight.reset_state()
	SiegeNight.start_siege()
	chk(SiegeNight.build_barricade(0) == true, "barricade built")
	chk(GameManager.coin == 90, "barricade cost")
	chk(SiegeNight.barricade_hits(0) == 3, "barricade hits")
	chk(SiegeNight.damage_barricade(0, 1) == false, "barricade not broken")
	chk(SiegeNight.barricade_hits(0) == 2, "barricade damage")
	chk(SiegeNight.damage_barricade(0, 2) == true, "barricade breaks")
	chk(SiegeNight.barricade_hits(0) == 0, "barricade zero hits")

	# Helper target choice
	var enemy_node = Node.new()
	enemy_node.name = "EnemySmuggler"
	var helper_node = Node.new()
	helper_node.name = "HelperGuard"
	var chosen = SiegeNight.choose_target([helper_node, enemy_node])
	chk(chosen == enemy_node, "helper targets enemy")

	# Win path
	GameManager.coin = 100
	Reputation.reset_scores()
	SiegeNight.reset_state()
	SiegeNight.start_siege()
	var total_enemies := 3 + 5 + 7
	for i in range(total_enemies):
		SiegeNight.enemy_defeated()
	chk(SiegeNight.siege_active == false, "siege ended")
	chk(SiegeNight.siege_result == "win", "siege win")
	chk(GameManager.coin >= 150, "win gold")
	chk(GameManager.inventory.has("siege_cloak"), "win gear")
	chk(Reputation.get_score("city_plaza") >= 10, "win reputation")
	chk(RecentEvents.get_events().size() >= 1, "win journal")

	# Loss path
	GameManager.coin = 100
	Reputation.reset_scores()
	SiegeNight.reset_state()
	SiegeNight.start_siege()
	SiegeNight.apply_gate_damage(10)
	chk(SiegeNight.siege_result == "loss", "siege loss")
	chk(GameManager.coin == 75, "loss gold")
	chk(Reputation.get_score("city_plaza") <= -10, "loss reputation")

	# Draw path
	SiegeNight.reset_state()
	SiegeNight.start_siege()
	SiegeNight.end_siege("draw")
	chk(SiegeNight.siege_result == "draw", "siege draw")

	# Fixed hour trigger
	SiegeNight.reset_state()
	chk(SiegeNight.start_at_hour(22.0) == true, "night hour trigger")
	chk(SiegeNight.siege_active == true, "trigger active")

	# Arena tier 2 unlock rule
	Arena.reset()
	chk(Arena.unlock_tier2() == false, "tier2 locked before win")
	Arena.current_wave = 3
	Arena.wave_active = false
	Arena.enemies_alive = 0
	chk(Arena.is_complete() == true, "arena complete")
	chk(Arena.unlock_tier2() == true, "tier2 unlocks")
	chk(Arena.start_arena(2) == true, "tier2 starts")
	chk(Arena.enemies_alive >= 4, "tier2 enemies")
	chk(Arena.claim_reward().begins_with("tier2_"), "tier2 reward")

	# Save: old save loads without error
	SiegeNight.reset_state()
	var old_file = FileAccess.open(SiegeNight.SAVE_PATH, FileAccess.WRITE)
	if old_file:
		old_file.store_string(JSON.stringify({"save_version": 1, "siege_active": true}))
		old_file.close()
	chk(SiegeNight.load_state() == true, "siege old save loads")
	chk(SiegeNight.siege_active == true, "old save value")
	chk(SiegeNight.barricades.size() == 3, "old save barricades default")
	chk(SiegeNight.helpers.size() == 0, "old save helpers default")

	# Clean new save starts default
	if FileAccess.file_exists(SiegeNight.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SiegeNight.SAVE_PATH))
	SiegeNight.reset_state()
	chk(SiegeNight.load_state() == true, "siege clean save loads")
	chk(SiegeNight.siege_active == false, "clean siege default")
	chk(SiegeNight.siege_result == "", "clean result default")
	chk(SiegeNight.barricades.size() == 3, "clean barricades")
	chk(SiegeNight.helpers.size() == 0, "clean helpers")

	# Undercity state old save and arena tier
	UndercityState.reset_state()
	var old_uc = FileAccess.open(UndercityState.SAVE_PATH, FileAccess.WRITE)
	if old_uc:
		old_uc.store_string(JSON.stringify({"save_version": 1, "wet_status": 5.0}))
		old_uc.close()
	chk(UndercityState.load_state() == true, "undercity old save loads")
	chk(UndercityState.arena_tier == 1, "old arena tier default")
	chk(UndercityState.arena_tier2_unlocked == false, "old arena unlock default")
	# clean default
	if FileAccess.file_exists(UndercityState.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(UndercityState.SAVE_PATH))
	UndercityState.reset_state()
	chk(UndercityState.load_state() == false, "undercity clean save returns default")
	chk(UndercityState.arena_tier == 1, "clean arena tier")
	chk(UndercityState.arena_tier2_unlocked == false, "clean arena unlock")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()