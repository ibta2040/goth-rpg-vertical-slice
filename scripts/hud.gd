extends Control

var player: Node = null

func _ready() -> void:
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]

func _process(_delta: float) -> void:
	if player:
		$HealthBar.value = player.health
		$StaminaBar.value = player.stamina
	$CoinLabel.text = "Coin: %d" % GameManager.coin
	$WantedLabel.text = "Wanted: %d" % GameManager.wanted_level
	if GameManager.active_quests.size() > 0:
		$QuestLabel.text = "Quest: %s" % str(GameManager.active_quests[0])
	else:
		$QuestLabel.text = "Quest: none"
