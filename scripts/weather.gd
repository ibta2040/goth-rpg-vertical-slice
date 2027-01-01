extends Node
## Weather and time effects: rain, fog, snow, ash, storm, clear.

const WEATHER_KINDS: Array = ["clear", "rain", "fog", "snow", "ash", "storm", "mire_mist"]
const FLASH_TIME: float = 0.2

var weather: String = "clear"
var enabled: bool = true
var time_of_day: float = 12.0
var flash_timer: float = 0.0
var lightning_strikes: int = 0

func set_weather(kind: String) -> void:
	if not enabled:
		weather = "clear"
		flash_timer = 0.0
		return
	if not WEATHER_KINDS.has(kind):
		return
	weather = kind
	if kind != "storm":
		flash_timer = 0.0

func weather_kinds() -> Array:
	return WEATHER_KINDS.duplicate()

func is_snow() -> bool:
	return weather == "snow"

func is_ash() -> bool:
	return weather == "ash"

func is_storm() -> bool:
	return weather == "storm"

func is_fog() -> bool:
	return weather == "fog"

func is_mire_mist() -> bool:
	return weather == "mire_mist"

func is_rain() -> bool:
	return weather == "rain"

func is_clear() -> bool:
	return weather == "clear"

func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled:
		weather = "clear"
		flash_timer = 0.0

func set_time(hour: float) -> void:
	time_of_day = fposmod(hour, 24.0)
	if not enabled:
		weather = "clear"
		return
	if time_of_day >= 6.0 and time_of_day < 12.0:
		weather = "clear"
	elif time_of_day >= 12.0 and time_of_day < 18.0:
		weather = "fog"
	else:
		weather = "rain"
	if weather != "storm":
		flash_timer = 0.0

func advance_time(hours: float) -> void:
	set_time(time_of_day + hours)

func is_night() -> bool:
	return time_of_day < 6.0 or time_of_day >= 18.0

func light_level() -> float:
	if weather == "rain":
		return 0.7
	if weather == "fog":
		return 0.85
	if weather == "snow":
		return 0.9
	if weather == "ash":
		return 0.75
	if weather == "storm":
		return 0.6
	if weather == "mire_mist":
		return 0.55
	return 1.0

func sky_darkness() -> float:
	if weather == "rain":
		return 0.3
	if weather == "fog":
		return 0.2
	if weather == "snow":
		return 0.1
	if weather == "ash":
		return 0.25
	if weather == "storm":
		return 0.4
	if weather == "mire_mist":
		return 0.45
	return 0.0

func sky_is_darkened() -> bool:
	return sky_darkness() > 0.0

func sky_brightness() -> float:
	return max(0.0, 1.0 - sky_darkness())

func guard_sight_multiplier() -> float:
	if weather == "rain":
		return 0.85
	if weather == "fog":
		return 0.5
	if weather == "snow":
		return 0.9
	if weather == "ash":
		return 0.8
	if weather == "storm":
		return 0.7
	if weather == "mire_mist":
		return 0.4
	return 1.0

func sight_multiplier() -> float:
	return guard_sight_multiplier()

func sight_distance(base_distance: float) -> float:
	return base_distance * guard_sight_multiplier()

func enemy_speed_multiplier() -> float:
	if weather == "rain":
		return 0.8
	return 1.0

func slows_enemies() -> bool:
	return enemy_speed_multiplier() < 1.0

func movement_multiplier() -> float:
	if weather == "snow":
		return 0.75
	if weather == "rain":
		return 0.95
	if weather == "mire_mist":
		return 0.7
	return 1.0

func player_speed_multiplier() -> float:
	return movement_multiplier()

func slows_movement() -> bool:
	return movement_multiplier() < 1.0

func lightning_flash() -> bool:
	if weather != "storm":
		flash_timer = 0.0
		return false
	flash_timer = FLASH_TIME
	lightning_strikes += 1
	return true

func strike_lightning() -> bool:
	return lightning_flash()

func is_flashing() -> bool:
	return flash_timer > 0.0

func flash_alpha() -> float:
	if flash_timer <= 0.0:
		return 0.0
	return 0.8 * (flash_timer / FLASH_TIME)

func tick_weather(delta: float) -> void:
	if flash_timer > 0.0:
		flash_timer = max(0.0, flash_timer - max(0.0, delta))

func tick(delta: float) -> void:
	tick_weather(delta)
