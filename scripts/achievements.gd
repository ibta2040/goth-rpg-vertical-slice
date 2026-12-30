extends Node
## Achievements unlocked from save values.

const ACHIEVEMENTS: Array = [
	{"id": "first_quest", "title": "First quest done"},
	{"id": "first_boss", "title": "First boss kill"},
	{"id": "ten_fish", "title": "Ten fish caught"},
	{"id": "five_cards", "title": "Five card wins"},
	{"id": "ledger_chain", "title": "Full quest chain"},
	{"id": "no_fine", "title": "No-fine week"},
	{"id": "siege_win", "title": "Siege won"},
	{"id": "three_quests", "title": "Three quests done"},
	{"id": "crafter", "title": "Crafted tier 2 gear"},
	{"id": "stealthy", "title": "No guard sent"},
	{"id": "level_up", "title": "Reached level 2"},
	{"id": "gold_hoard", "title": "Hoard 200 gold"},
	{"id": "estate_upgraded", "title": "Estate upgraded"},
	{"id": "night_siege_survivor", "title": "Night siege survived"},
	{"id": "espionage_success", "title": "Espionage success"},
	{"id": "faction_reward", "title": "Faction reward claimed"},
	{"id": "horse_owner", "title": "Horse owner"},
]

var unlocked: Array = []
var popup_queue: Array = []

func _ready() -> void:
	load_state()

func is_unlocked(id: String) -> bool:
	return unlocked.has(id)

func unlock(id: String) -> bool:
	if unlocked.has(id):
		return false
	for a in ACHIEVEMENTS:
		if str(a.get("id", "")) == id:
			unlocked.append(id)
			popup_queue.append(str(a.get("title", id)))
			save_state()
			return true
	return false

func check() -> void:
	if GameManager.completed_quests.size() >= 1:
		unlock("first_quest")
	if GameManager.completed_quests.size() >= 3:
		unlock("three_quests")
	if StatsScreen and StatsScreen.fish_caught >= 10:
		unlock("ten_fish")
	if StatsScreen and StatsScreen.card_wins >= 5:
		unlock("five_cards")
	if StatsScreen and StatsScreen.sieges_won >= 1:
		unlock("siege_win")
	if MissingLedger and MissingLedger.is_complete():
		unlock("ledger_chain")
	if GameManager.wanted_level == 0 and GameManager.coin >= 100:
		unlock("no_fine")
	if GameManager.inventory.has("harbour_chest"):
		unlock("crafter")
	if Stealth and Stealth.guards_sent == 0:
		unlock("stealthy")
	if GameManager.level >= 2:
		unlock("level_up")
	if GameManager.coin >= 200:
		unlock("gold_hoard")
	if Estate and Estate.total_bonus() > 0:
		unlock("estate_upgraded")
	if SiegeNight and SiegeNight.siege_result == "win":
		unlock("night_siege_survivor")
	if Espionage and Espionage.completed_count() >= 1:
		unlock("espionage_success")
	if HouseWar and (HouseWar.has_claimed("counting_house") or HouseWar.has_claimed("docks_union") or HouseWar.has_claimed("old_guard")):
		unlock("faction_reward")
	if Horse and Horse.is_owned():
		unlock("horse_owner")
	if GameManager.completed_quests.size() >= 1 and GameManager.coin >= 150:
		unlock("first_boss")

func pop_popup() -> String:
	if popup_queue.is_empty():
		return ""
	return str(popup_queue.pop_front())

func journal_page() -> String:
	var lines: Array = ["Achievements:"]
	for a in ACHIEVEMENTS:
		var id: String = str(a.get("id", ""))
		var mark: String = "[x]" if unlocked.has(id) else "[ ]"
		lines.append(mark + " " + str(a.get("title", id)))
	return "\n".join(lines)

const SAVE_PATH := "user://achievements.json"

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"unlocked": unlocked}))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	unlocked = d.get("unlocked", [])
	return true