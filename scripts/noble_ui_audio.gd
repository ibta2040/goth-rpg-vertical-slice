extends Node
## Piece 42 audio and tooltip pass for the new screens.

const OPEN_SOUND: String = "door_open"
const CLICK_SOUND: String = "ui_click"
const MUSIC_HOOKS: Dictionary = {
	"city_plaza": "city_ambient",
	"market_temple": "city_ambient",
	"docks": "city_ambient",
	"noble_quarter": "city_ambient",
	"glass_harbour": "city_ambient",
	"salt_steps": "city_ambient",
	"old_mine": "night_wind",
	"undercity": "night_wind",
	"prison_sewers": "night_wind",
	"sunken_abbey": "night_wind",
}

var current_district: String = "city_plaza"
var current_music: String = "city_ambient"
var open_calls: int = 0
var click_calls: int = 0
var last_sound: String = ""

func music_for(district: String) -> String:
	if MUSIC_HOOKS.has(district):
		return str(MUSIC_HOOKS[district])
	return "city_ambient"

func on_district_entered(district: String) -> String:
	current_district = district
	current_music = music_for(district)
	last_sound = current_music
	if Sound != null:
		Sound.set_night(current_music == "night_wind")
	return current_music

func play_click() -> void:
	click_calls += 1
	last_sound = CLICK_SOUND
	if Sound != null:
		Sound.play(CLICK_SOUND)

func play_open() -> void:
	open_calls += 1
	last_sound = OPEN_SOUND
	if Sound != null:
		Sound.play(OPEN_SOUND)

func has_sound_hook(name: String) -> bool:
	if Sound == null:
		return false
	if name == "music":
		return Sound.streams.has(current_music)
	return Sound.streams.has(name)

func buttons_under(root: Node) -> Array:
	var out: Array = []
	if root == null:
		return out
	var stack: Array = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Button:
			out.append(node)
		for c in node.get_children():
			stack.append(c)
	return out

func missing_tooltips(root: Node) -> Array:
	var out: Array = []
	for b in buttons_under(root):
		if str((b as Button).tooltip_text).strip_edges() == "":
			out.append(str((b as Button).name))
	return out

func button_tooltip_ok(root: Node) -> bool:
	var buttons: Array = buttons_under(root)
	if buttons.is_empty():
		return false
	return missing_tooltips(root).is_empty()
