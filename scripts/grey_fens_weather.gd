extends Node
## Piece 44 mire mist weather pass and fen visual look helpers.

const KIND: String = "mire_mist"
const SIGHT_MULTIPLIER: float = 0.4
const PLAYER_SPEED_MULTIPLIER: float = 0.7
const LIGHT_LEVEL: float = 0.55
const MIST_DENSITY: float = 0.85
const GREEN_WATER_TINT: Color = Color(0.12, 0.42, 0.25, 0.6)
const FEN_ROOMS: Array = [
	"fens_path", "reed_maze", "sunken_shrine", "mud_hut_village",
	"leech_pool", "stilt_walk", "drowned_chapel", "witch_hollow",
	"bog_heart", "ferry_landing", "old_sluice", "mire_throne",
]

var active: bool = false
var previous_weather: String = "clear"
var attached_games: Dictionary = {}

func attach(game: Node) -> void:
	if game != null:
		attached_games[game.get_instance_id()] = true

func tick(_delta: float) -> void:
	pass

func weather_kind() -> String:
	return KIND

func sight_multiplier() -> float:
	return SIGHT_MULTIPLIER

func player_speed_multiplier() -> float:
	return PLAYER_SPEED_MULTIPLIER

func light_level() -> float:
	return LIGHT_LEVEL

func mist_density() -> float:
	return MIST_DENSITY

func shortens_sight() -> bool:
	return sight_multiplier() < 1.0

func slows_player() -> bool:
	return player_speed_multiplier() < 1.0

func water_tint() -> Color:
	return GREEN_WATER_TINT

func green_water_enabled() -> bool:
	return water_tint() == GREEN_WATER_TINT

func is_fen_room(room_name: String) -> bool:
	return FEN_ROOMS.has(room_name)

func look_for_room(room_name: String) -> Dictionary:
	var fen: bool = is_fen_room(room_name)
	return {
		"weather": KIND if fen else "clear",
		"mist": fen,
		"green_water": fen,
		"water_tint": GREEN_WATER_TINT if fen else Color(1, 1, 1, 1),
		"sight_multiplier": SIGHT_MULTIPLIER if fen else 1.0,
		"player_speed_multiplier": PLAYER_SPEED_MULTIPLIER if fen else 1.0,
	}

func apply_mist() -> bool:
	if Weather == null:
		return false
	if not Weather.is_mire_mist():
		previous_weather = Weather.weather
	Weather.set_weather(KIND)
	active = Weather.is_mire_mist()
	return active

func restore_previous() -> String:
	if Weather != null:
		if not Weather.WEATHER_KINDS.has(previous_weather):
			previous_weather = "clear"
		Weather.set_weather(previous_weather)
	active = false
	return Weather.weather if Weather != null else "clear"

func is_mist_active() -> bool:
	return Weather != null and Weather.is_mire_mist()
