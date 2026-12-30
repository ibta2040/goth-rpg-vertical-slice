extends Node
## HUD pass: gold, health, wanted stars, quest hint, hide toggle.

var hidden: bool = false
var quest_hint: String = ""
var gold: int = 0
var health: float = 100.0
var wanted: int = 0

func toggle() -> void:
	hidden = not hidden

func set_hidden(value: bool) -> void:
	hidden = value

func is_visible() -> bool:
	return not hidden

func update(gold_value: int, health_value: float, wanted_value: int, hint: String) -> void:
	gold = gold_value
	health = health_value
	wanted = wanted_value
	quest_hint = hint

func hud_text() -> String:
	if hidden:
		return ""
	return "Gold: %d\nHealth: %d\nWanted: %s\nQuest: %s" % [gold, int(health), "*".repeat(wanted), quest_hint]