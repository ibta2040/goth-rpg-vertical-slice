extends Node3D
## Lamp Thief: fast, steals gold on hit and runs.

var health: float = 30.0
var speed: float = 4.5
var stolen_gold: int = 0
var has_stolen: bool = false
var escaped: bool = false
var is_dead: bool = false
var player: Node = null

func _ready() -> void:
	add_to_group("enemy")
	add_to_group("enemies")

func steal_gold(amount: int) -> void:
	if has_stolen or is_dead:
		return
	has_stolen = true
	stolen_gold = amount
	if GameManager.coin >= amount:
		GameManager.coin -= amount
	else:
		stolen_gold = GameManager.coin
		GameManager.coin = 0
	Sound.play("coin_pickup")

func return_gold() -> void:
	if has_stolen and not escaped:
		GameManager.coin += stolen_gold
		stolen_gold = 0
		has_stolen = false

func take_damage(amount: float) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0.0:
		is_dead = true
		return_gold()

func try_escape() -> void:
	if has_stolen and not is_dead:
		escaped = true
		stolen_gold = 0
		has_stolen = false

func runs() -> bool:
	return true

func steal_on_hit() -> bool:
	return true