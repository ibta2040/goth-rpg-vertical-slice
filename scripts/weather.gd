extends Node
## Weather: rain, fog, snow, ash, storm, clear.

var weather: String = "clear"
var enabled: bool = true
var time_of_day: float = 12.0

func set_weather(kind: String) -> void:
	if not enabled:
		weather = "clear"
		return
	if kind == "snow" or kind == "rain" or kind == "fog" or kind == "ash" or kind == "storm" or kind == "clear":
		weather = kind

func is_snow() -> bool:
	return weather == "snow"

func is_ash() -> bool:
	return weather == "ash"

func is_storm() -> bool:
	return weather == "storm"

func is_fog() -> bool:
	return weather == "fog"

func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled:
		weather = "clear"

func set_time(hour: float) -> void:
	time_of_day = hour
	if not enabled:
		weather = "clear"
		return
	if hour >= 6.0 and hour < 12.0:
		weather = "clear"
	elif hour >= 12.0 and hour < 18.0:
		weather = "fog"
	else:
		weather = "rain"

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
	return 1.0

func guard_sight_multiplier() -> float:
	if weather == "rain":
		return 0.85
	if weather == "snow":
		return 0.9
	if weather == "ash":
		return 0.8
	if weather == "storm":
		return 0.7
	return 1.0

func is_rain() -> bool:
	return weather == "rain"

func is_clear() -> bool:
	return weather == "clear"