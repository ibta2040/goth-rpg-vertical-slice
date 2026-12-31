extends Node
## House War act: five main quests, five side quests, two rival houses,
## standing that changes shop prices and one new ending line.

const RIVAL_HOUSES: Array = ["house_vane", "house_krell"]
const HOUSE_FACTIONS: Dictionary = {
	"house_vane": "counting_house",
	"house_krell": "docks_union",
}
const MAIN_QUESTS: Array = [
	"Main: House War 1", "Main: House War 2", "Main: House War 3",
	"Main: House War 4", "Main: House War 5",
]
const SIDE_QUESTS: Array = [
	"Side: House War 1", "Side: House War 2", "Side: House War 3",
	"Side: House War 4", "Side: House War 5",
]
const NEW_ENDING: String = "house_war_accord"
const ENDING_LINE: String = "The two houses sign the accord. The counting house and the docks share the seat."
const OLD_ENDINGS: Array = ["vane", "krell", "morren", "kael"]
const QUESTS: Dictionary = {
	"Main: House War 1": {"type": "main", "house": "house_vane", "objective": "Meet the Vane steward at the counting house."},
	"Main: House War 2": {"type": "main", "house": "house_krell", "objective": "Guard the docks levy with Krell's men."},
	"Main: House War 3": {"type": "main", "house": "house_vane", "objective": "Find the forged ledger in the counting house vault."},
	"Main: House War 4": {"type": "main", "house": "house_krell", "objective": "Break the docks strike before the vote."},
	"Main: House War 5": {"type": "main", "house": "", "objective": "Make both houses sign the accord."},
	"Side: House War 1": {"type": "side", "house": "house_vane", "objective": "Carry the debt rolls to the tailor."},
	"Side: House War 2": {"type": "side", "house": "house_krell", "objective": "Cover the wine cellar for the dock vote."},
	"Side: House War 3": {"type": "side", "house": "house_vane", "objective": "Pay the bath house keeper for quiet."},
	"Side: House War 4": {"type": "side", "house": "house_krell", "objective": "Watch the gatehouse for Krell's runners."},
	"Side: House War 5": {"type": "side", "house": "", "objective": "Bring both stewards to the garden square."},
}

var started: Array = []
var finished: Array = []
var standing: Dictionary = {"house_vane": 0, "house_krell": 0}

func reset() -> void:
	started.clear()
	finished.clear()
	standing = {"house_vane": 0, "house_krell": 0}

func main_quests() -> Array:
	return MAIN_QUESTS.duplicate()

func side_quests() -> Array:
	return SIDE_QUESTS.duplicate()

func main_count() -> int:
	return MAIN_QUESTS.size()

func side_count() -> int:
	return SIDE_QUESTS.size()

func quest_count() -> int:
	return QUESTS.size()

func has_quest(qname: String) -> bool:
	return QUESTS.has(qname)

func objective(qname: String) -> String:
	if not QUESTS.has(qname):
		return ""
	return str(QUESTS[qname].get("objective", ""))

func house_for(qname: String) -> String:
	if not QUESTS.has(qname):
		return ""
	return str(QUESTS[qname].get("house", ""))

func is_main(qname: String) -> bool:
	return MAIN_QUESTS.has(qname)

func start_quest(qname: String) -> bool:
	if not QUESTS.has(qname) or started.has(qname):
		return false
	started.append(qname)
	return true

func finish_quest(qname: String) -> bool:
	if not QUESTS.has(qname) or not started.has(qname) or finished.has(qname):
		return false
	finished.append(qname)
	var house: String = house_for(qname)
	if house != "":
		gain_standing(house, 2)
	return true

func house_standing(house: String) -> int:
	return int(standing.get(house, 0))

func gain_standing(house: String, amount: int) -> bool:
	if not RIVAL_HOUSES.has(house):
		return false
	standing[house] = int(standing.get(house, 0)) + amount
	HouseWar.add_standing(str(HOUSE_FACTIONS[house]), amount)
	return true

func shop_multiplier(house: String) -> float:
	if not RIVAL_HOUSES.has(house):
		return 1.0
	return HouseWar.shop_multiplier(str(HOUSE_FACTIONS[house]))

func shop_price(house: String, price: int) -> int:
	return int(round(float(price) * shop_multiplier(house)))

func new_ending() -> String:
	return NEW_ENDING

func ending_line(ending: String) -> String:
	if ending == NEW_ENDING:
		return ENDING_LINE
	return ""

func all_main_done() -> bool:
	for q in MAIN_QUESTS:
		if not finished.has(q):
			return false
	return true

func can_choose_ending(ending: String) -> bool:
	return ending == NEW_ENDING and all_main_done()

func choose_ending(ending: String) -> bool:
	if not can_choose_ending(ending):
		return false
	GameManager.ending_choice = ending
	GameManager.ending_scene = ending
	return true

func old_endings_working() -> bool:
	if not FinaleEndings.keeps_earlier_endings():
		return false
	for e in OLD_ENDINGS:
		if FinaleEndings.resolve_ending(e) != e:
			return false
		if GameManager.resolve_ending(e) != e:
			return false
	return true
