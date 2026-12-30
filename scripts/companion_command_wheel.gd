extends Node
## Companion command wheel: wait, follow, attack, heal.

const COMMANDS: Array = ["wait", "follow", "attack", "heal"]
const HEAL_AMOUNT: float = 25.0

var wheel_open: bool = false
var current_command: String = "follow"
var wait_active: bool = false
var follow_active: bool = true
var attack_active: bool = false
var heal_active: bool = false
var last_heal: float = 0.0
var history: Array = []

func reset() -> void:
	wheel_open = false
	current_command = "follow"
	wait_active = false
	follow_active = true
	attack_active = false
	heal_active = false
	last_heal = 0.0
	history.clear()

func command_count() -> int:
	return COMMANDS.size()

func commands() -> Array:
	return COMMANDS.duplicate()

func has_command(command: String) -> bool:
	return COMMANDS.has(command)

func open() -> bool:
	wheel_open = true
	return true

func open_wheel() -> bool:
	return open()

func close() -> bool:
	wheel_open = false
	return true

func close_wheel() -> bool:
	return close()

func is_open() -> bool:
	return wheel_open

func is_wheel_open() -> bool:
	return wheel_open

func issue(command: String) -> bool:
	var c: String = command.strip_edges().to_lower()
	if not COMMANDS.has(c):
		return false
	current_command = c
	wait_active = c == "wait"
	follow_active = c == "follow"
	attack_active = c == "attack"
	heal_active = c == "heal"
	if c == "heal":
		last_heal = HEAL_AMOUNT
	history.append(c)
	return true

func execute(command: String) -> bool:
	return issue(command)

func select(command: String) -> bool:
	wheel_open = false
	return issue(command)

func current() -> String:
	return current_command

func active_command() -> String:
	return current_command

func is_waiting() -> bool:
	return wait_active

func is_following() -> bool:
	return follow_active

func is_attacking() -> bool:
	return attack_active

func is_healing() -> bool:
	return heal_active

func heal_amount() -> float:
	return last_heal

func heal_companion(companion: Node) -> bool:
	if companion == null:
		return false
	if companion.get("health") != null:
		companion.set("health", float(companion.get("health")) + HEAL_AMOUNT)
	last_heal = HEAL_AMOUNT
	return true

func command_history() -> Array:
	return history.duplicate()