extends Control

var player: Node = null
var last_coin: int = -1

func _ready() -> void:
	# find player after scene ready
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
	# companion ability hint label
	if not has_node("CompanionHint"):
		var ch = Label.new()
		ch.name = "CompanionHint"
		ch.position = Vector2(10, 120)
		ch.text = ""
		add_child(ch)

func _process(_delta: float) -> void:
	# quest arrow points at current objective
	var arrow = get_node_or_null("QuestArrow")
	if arrow:
		var game = get_tree().get_first_node_in_group("game")
		if game and game.get("has_quest_target"):
			arrow.visible = true
			if player:
				var to_target = game.quest_target - player.global_position
				arrow.rotation = atan2(to_target.x, -to_target.z)
		else:
			arrow.visible = false
	if player:
		$HealthBar.value = player.health
		$StaminaBar.value = player.stamina
	$CoinLabel.text = "Coin: %d" % GameManager.coin
	if last_coin != GameManager.coin:
		last_coin = GameManager.coin
		var tw = create_tween()
		tw.tween_property($CoinLabel, "modulate", Color(1.0, 0.9, 0.2), 0.1)
		tw.tween_property($CoinLabel, "modulate", Color(1.0, 1.0, 1.0), 0.4)
	$WantedLabel.text = "Wanted: %d" % GameManager.wanted_level
	var chl = get_node_or_null("CompanionHint")
	if chl:
		if GameManager.companion_ability_unlocked:
			var cd = 0.0
			var comps = get_tree().get_nodes_in_group("companions")
			if comps.size() > 0:
				cd = comps[0].get("ability_cooldown")
			if cd > 0.0:
				chl.text = "C: Lyra attention (cd %.0fs)" % cd
			else:
				chl.text = "C: Lyra draw attention"
			chl.visible = true
		else:
			chl.visible = false
	if GameManager.active_quests.size() > 0:
		$QuestLabel.text = "Quest: %s" % str(GameManager.active_quests[0])
	else:
		$QuestLabel.text = "Quest: none"
	var tl = get_node_or_null("TimerLabel")
	if tl:
		if GameManager.timed_quest_active:
			tl.visible = true
			tl.text = "Time: %d" % int(ceil(GameManager.timed_quest_timer))
		else:
			tl.visible = false
