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
	chk(HouseWar != null, "house war autoload")
	chk(Act3Quests != null, "act3 quests autoload")
	chk(PlazaSiege != null, "plaza siege autoload")
	chk(GateWarden != null, "gate warden autoload")
	chk(SaveMigration != null, "save migration autoload")
	chk(AudioMixer != null, "audio mixer autoload")

	# Factions
	chk(HouseWar.factions().size() == 3, "three factions")
	chk(HouseWar.leader("counting_house") != "", "leader")
	chk(HouseWar.intro("counting_house") != "", "intro")
	chk(HouseWar.demand("counting_house") != "", "demand")
	chk(HouseWar.get_standing("counting_house") == 0, "neutral start")
	HouseWar.add_standing("counting_house", 15)
	chk(HouseWar.get_standing("counting_house") == 15, "standing moves")
	chk(HouseWar.rank("counting_house") == 2, "rank high")
	chk(HouseWar.shop_multiplier("counting_house") == 0.85, "shop perk")
	chk(HouseWar.guard_tolerance("counting_house") == 15, "guard tolerance")
	chk(HouseWar.perk("counting_house") != "", "perk")
	HouseWar.add_standing("docks_union", -5)
	chk(HouseWar.rank("docks_union") == 0, "rank low")
	chk(HouseWar.shop_multiplier("docks_union") == 1.15, "hostile price")
	# three ranks
	HouseWar.add_standing("old_guard", 5)
	chk(HouseWar.rank("old_guard") == 1, "rank mid")

	# Act 3 quests
	chk(Act3Quests.quests().size() == 6, "six act3 quests")
	chk(Act3Quests.quest_count() == 6, "quest count")
	chk(Act3Quests.start("act3_q1") == true, "start quest")
	chk(Act3Quests.finish("act3_q1") == true, "finish quest")
	chk(Act3Quests.finish("act3_q1") == false, "finish once")
	chk(Act3Quests.choose_faction("counting_house") == true, "choose faction")
	chk(Act3Quests.chosen() == "counting_house", "chosen faction")
	chk(Act3Quests.current_ending() != "", "ending set")
	chk(Act3Quests.ending_for("docks_union") != "", "ending for faction")
	Act3Quests.save_state()
	Act3Quests.chosen_faction = ""
	Act3Quests.ending = ""
	chk(Act3Quests.load_state() == true, "load state")
	chk(Act3Quests.chosen() == "counting_house", "choice survives load")
	chk(Act3Quests.current_ending() != "", "ending survives load")

	# Plaza siege
	PlazaSiege.start("counting_house")
	chk(PlazaSiege.faction == "counting_house", "siege faction")
	chk(PlazaSiege.total_waves == 3, "three waves")
	chk(PlazaSiege.next_wave() == 1, "wave 1")
	chk(PlazaSiege.next_wave() == 2, "wave 2")
	chk(PlazaSiege.next_wave() == 3, "wave 3")
	chk(PlazaSiege.ally_health == 100.0, "ally health")
	PlazaSiege.damage_ally(40.0)
	chk(PlazaSiege.ally_health == 60.0, "ally damage")
	chk(PlazaSiege.ally_bar() == 0.6, "ally bar")
	PlazaSiege.resolve("win")
	chk(PlazaSiege.result == "win", "siege win")
	chk(PlazaSiege.is_over(), "siege over")
	# loss
	PlazaSiege.start("old_guard")
	PlazaSiege.damage_ally(200.0)
	chk(PlazaSiege.result == "loss", "siege loss")
	# draw
	PlazaSiege.start("docks_union")
	PlazaSiege.resolve("draw")
	chk(PlazaSiege.result == "draw", "siege draw")

	# Gate Warden
	GateWarden.start_fight()
	chk(GateWarden.health == 150.0, "warden health")
	chk(GateWarden.phase == 1, "warden phase1")
	chk(GateWarden.current_telegraph() == "gate slam", "phase1 telegraph")
	GateWarden.take_damage(40.0)
	chk(GateWarden.phase == 2, "warden phase2")
	chk(GateWarden.current_telegraph() == "chain pull", "phase2 telegraph")
	GateWarden.take_damage(40.0)
	chk(GateWarden.phase == 3, "warden phase3")
	chk(GateWarden.shield_up == true, "shield up")
	chk(GateWarden.current_telegraph() == "shield rising", "shield warning")
	chk(GateWarden.break_shield("fast row") == true, "companion breaks shield")
	chk(GateWarden.shield_up == false, "shield down")
	GateWarden.take_damage(40.0)
	chk(GateWarden.phase == 4, "warden phase4")
	chk(GateWarden.current_telegraph() == "final charge", "phase4 telegraph")
	chk(GateWarden.resolve("win") == "win", "warden win")
	chk(GateWarden.resolve("loss") == "loss", "warden loss")
	chk(GateWarden.resolve("draw") == "draw", "warden draw")

	# Save migration
	var old: Dictionary = {"coin": 50, "level": 2}
	chk(SaveMigration.is_old_save(old) == true, "old save detected")
	var migrated: Dictionary = SaveMigration.migrate(old)
	chk(migrated.has("faction_standing"), "faction values added")
	chk(migrated.get("faction_standing", {}).get("counting_house", -1) == 0, "neutral standing")
	chk(migrated.get("coin", -1) == 50, "coin preserved")
	chk(migrated.get("level", -1) == 2, "level preserved")
	var new_save: Dictionary = {"coin": 10, "faction_standing": {"counting_house": 5}}
	chk(SaveMigration.is_old_save(new_save) == false, "new save not old")

	# Audio mixer
	AudioMixer.set_music(0.5)
	AudioMixer.set_effects(0.4)
	AudioMixer.set_ambience(0.3)
	chk(AudioMixer.music_volume == 0.5, "music volume")
	chk(AudioMixer.effects_volume == 0.4, "effects volume")
	chk(AudioMixer.ambience_volume == 0.3, "ambience volume")
	AudioMixer.mute_all()
	chk(AudioMixer.muted == true, "mute all")
	chk(AudioMixer.effective_music() == 0.0, "muted music")
	AudioMixer.unmute_all()
	chk(AudioMixer.muted == false, "unmute")
	AudioMixer.save_state()
	AudioMixer.music_volume = 0.0
	chk(AudioMixer.load_state() == true, "load mixer")
	chk(AudioMixer.music_volume == 0.5, "mixer survives load")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()