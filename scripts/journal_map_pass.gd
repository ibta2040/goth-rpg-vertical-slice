extends Node
## Journal and map pass: quests grouped by act, a tracked quest marker on the
## map screen, and district icons with a travel button for every district.

const ACTS: Array = [
	"Act 1: The City",
	"Act 2: The Undercity",
	"Act 3: The Wilds",
	"Act 4: The Last Claim",
]
const ACT_KEYWORDS: Dictionary = {
	"Act 1: The City": ["temple", "noble", "market day", "house war"],
	"Act 2: The Undercity": ["prison", "sewer", "old mine", "mine", "kiln"],
	"Act 3: The Wilds": ["rivercamp", "ashen", "salt", "lantern", "glass", "grey fens", "fen", "mire", "bog", "reed", "ironhold", "iron", "forge", "slag", "melt"],
	"Act 4: The Last Claim": ["sunken", "last claim", "abbey", "tide", "finale"],
}
const ICONS: Dictionary = {
	"city_plaza": "PLAZA",
	"market_temple": "TEMPLE",
	"docks": "DOCKS",
	"noble_quarter": "NOBLE",
	"undercity": "UNDER",
	"kiln_quarter": "KILN",
	"lantern_row": "LANTERN",
	"salt_steps": "SALT",
	"old_mine": "MINE",
	"ashen_foothills": "ASHEN",
	"ironhold": "IRON",
}
const MAP_SCALE: float = 0.25

func acts() -> Array:
	return ACTS.duplicate()

func act_count() -> int:
	return ACTS.size()

func act_for(quest_name: String) -> String:
	var lower: String = quest_name.to_lower()
	for act in ACTS:
		for keyword in ACT_KEYWORDS[act]:
			if lower.contains(str(keyword)):
				return str(act)
	return "Other"

func group_by_act(quests: Array) -> Dictionary:
	var out: Dictionary = {}
	for q in quests:
		var act: String = act_for(str(q))
		if not out.has(act):
			out[act] = []
		out[act].append(str(q))
	return out

func grouped_game_quests() -> Dictionary:
	var all: Array = []
	if GameManager:
		for q in GameManager.active_quests:
			all.append(str(q))
		for q in GameManager.completed_quests:
			if not all.has(str(q)):
				all.append(str(q))
	return group_by_act(all)

func act_has_quests(groups: Dictionary, act: String) -> bool:
	if not groups.has(act):
		return false
	return groups[act].size() > 0

## Tracked quest marker on the map screen.
func map_position(world: Vector3) -> Vector2:
	return Vector2(world.x, world.z) * MAP_SCALE

func tracked_marker() -> Dictionary:
	if QuestTracker == null:
		return {"visible": false, "quest": "", "position": Vector2.ZERO}
	var quest_name: String = QuestTracker.goal().strip_edges()
	if quest_name == "":
		return {"visible": false, "quest": "", "position": Vector2.ZERO}
	return {"visible": true, "quest": quest_name, "position": map_position(QuestTracker.goal_position)}

func marker_text() -> String:
	var marker: Dictionary = tracked_marker()
	if not bool(marker.get("visible", false)):
		return ""
	return "Tracked: %s" % str(marker.get("quest", ""))

## District icons with a travel button for every district.
func icon_for(id: String) -> String:
	return str(ICONS.get(id, "MAP"))

func district_icons() -> Array:
	var out: Array = []
	for p in FastTravelMenu.places():
		var id: String = str(p.get("id", ""))
		out.append({
			"id": id,
			"name": str(p.get("name", "")),
			"icon": icon_for(id),
			"travel_button": true,
		})
	return out

func icon_count() -> int:
	return FastTravelMenu.place_count()

func every_district_has_icon() -> bool:
	var icons: Array = district_icons()
	if icons.size() != FastTravelMenu.place_count():
		return false
	for entry in icons:
		if str(entry.get("icon", "")) == "":
			return false
		if not bool(entry.get("travel_button", false)):
			return false
	return true

func travel_button(id: String) -> bool:
	return FastTravelMenu.travel_to(id)

func travel_all_districts() -> bool:
	var ok: bool = true
	for p in FastTravelMenu.places():
		if not travel_button(str(p.get("id", ""))):
			ok = false
	FastTravelMenu.travel_to("city_plaza")
	return ok
