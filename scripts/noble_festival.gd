extends Node
## Noble Quarter Market Day festival. Opens on an in-game day timer, has 20
## stalls with lower prices, four small games and a saved state.

const SAVE_PATH: String = "user://noble_festival.json"
const DAY_LENGTH: float = 120.0
const MARKET_DAY_EVERY: int = 2
const PRICE_MULTIPLIER: float = 0.75
const STALLS: Array = [
	"Bread Stall", "Cheese Stall", "Fish Stall", "Fruit Stall", "Spice Stall",
	"Wine Stall", "Cloth Stall", "Leather Stall", "Pottery Stall", "Candle Stall",
	"Book Stall", "Lantern Stall", "Rope Stall", "Tool Stall", "Blade Stall",
	"Charm Stall", "Hat Stall", "Tea Stall", "Honey Stall", "Ribbon Stall",
]
const GAMES: Dictionary = {
	"ring_toss": {"name": "Ring Toss", "cost": 3, "reward": "festival_charm"},
	"dagger_throw": {"name": "Dagger Throw", "cost": 4, "reward": "gold_6"},
	"guessing_cup": {"name": "Guessing Cup", "cost": 2, "reward": "coin_5"},
	"strongman": {"name": "Strongman Bell", "cost": 5, "reward": "festival_blade"},
}

var day: int = 1
var day_timer: float = 0.0
var open: bool = false
var last_opened_day: int = 0
var games_played: Array = []
var rewards: Array = []

func reset() -> void:
	day = 1
	day_timer = 0.0
	open = false
	last_opened_day = 0
	games_played.clear()
	rewards.clear()

func stall_count() -> int:
	return STALLS.size()

func stalls() -> Array:
	return STALLS.duplicate()

func has_stall(stall_name: String) -> bool:
	return STALLS.has(stall_name)

func game_count() -> int:
	return GAMES.size()

func games() -> Array:
	return GAMES.keys()

func has_game(id: String) -> bool:
	return GAMES.has(id)

func reward_for(id: String) -> String:
	if not GAMES.has(id):
		return ""
	return str(GAMES[id].get("reward", ""))

func game_cost(id: String) -> int:
	if not GAMES.has(id):
		return 0
	return int(GAMES[id].get("cost", 0))

func is_open() -> bool:
	return open

func market_day_number(day_number: int) -> bool:
	return day_number % MARKET_DAY_EVERY == 0

func next_market_day() -> int:
	var d: int = day + 1
	while not market_day_number(d):
		d += 1
	return d

func _open_festival() -> void:
	open = true
	last_opened_day = day
	games_played.clear()
	rewards.clear()
	save_state()

func tick(delta: float) -> void:
	var step: float = max(0.0, delta)
	day_timer += step
	while day_timer >= DAY_LENGTH:
		day_timer -= DAY_LENGTH
		day += 1
		if market_day_number(day) and last_opened_day != day:
			_open_festival()

func close_festival() -> void:
	open = false
	save_state()

func price_multiplier() -> float:
	if open:
		return PRICE_MULTIPLIER
	return 1.0

func discounted_price(price: int) -> int:
	return int(round(float(price) * price_multiplier()))

func play_game(id: String) -> bool:
	if not open or not GAMES.has(id) or games_played.has(id):
		return false
	var cost: int = game_cost(id)
	if GameManager.coin < cost:
		return false
	GameManager.coin -= cost
	games_played.append(id)
	var reward: String = reward_for(id)
	if reward == "gold_6":
		GameManager.coin += 6
	elif reward == "coin_5":
		GameManager.coin += 5
	else:
		GameManager.inventory[reward] = int(GameManager.inventory.get(reward, 0)) + 1
	rewards.append(reward)
	save_state()
	return true

func rewards_earned() -> Array:
	return rewards.duplicate()

func games_played_list() -> Array:
	return games_played.duplicate()

func save_state() -> bool:
	var data: Dictionary = {
		"day": day,
		"day_timer": day_timer,
		"open": open,
		"last_opened_day": last_opened_day,
		"games_played": games_played.duplicate(),
		"rewards": rewards.duplicate(),
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = json.data
	day = int(d.get("day", 1))
	day_timer = float(d.get("day_timer", 0.0))
	open = bool(d.get("open", false))
	last_opened_day = int(d.get("last_opened_day", 0))
	games_played.clear()
	for x in d.get("games_played", []):
		games_played.append(str(x))
	rewards.clear()
	for x in d.get("rewards", []):
		rewards.append(str(x))
	return true
