extends Node
## Pause and save menu flow with a confirm step before overwriting a slot.

const MIN_SLOT: int = 1
const MAX_SLOT: int = 3

var is_paused: bool = false
var menu_open: bool = false
var district: String = ""
var selected_slot: int = 0
var pending_overwrite: int = -1
var last_saved_slot: int = 0
var last_loaded_slot: int = 0

func can_pause(any_district: String) -> bool:
	return any_district.strip_edges() != ""

func pause(from_district: String = "city_plaza") -> bool:
	if not can_pause(from_district):
		return false
	district = from_district
	is_paused = true
	menu_open = true
	if get_tree() != null:
		get_tree().paused = true
	return true

func resume() -> bool:
	is_paused = false
	menu_open = false
	if get_tree() != null:
		get_tree().paused = false
	return true

func toggle_pause(from_district: String = "city_plaza") -> bool:
	if is_paused:
		return resume()
	return pause(from_district)

func open_menu() -> bool:
	menu_open = true
	return true

func close_menu() -> bool:
	menu_open = false
	return true

func is_menu_open() -> bool:
	return menu_open

func current_district() -> String:
	return district

func valid_slot(slot: int) -> bool:
	return slot >= MIN_SLOT and slot <= MAX_SLOT

func request_save(slot: int) -> bool:
	if not valid_slot(slot):
		return false
	selected_slot = slot
	pending_overwrite = -1
	if SaveSlots.exists(slot):
		pending_overwrite = slot
		return false
	return commit_save(slot)

func needs_overwrite_confirm() -> bool:
	return pending_overwrite >= MIN_SLOT

func pending_overwrite_slot() -> int:
	return pending_overwrite

func confirm_overwrite() -> bool:
	if not needs_overwrite_confirm():
		return false
	var slot: int = pending_overwrite
	pending_overwrite = -1
	return commit_save(slot)

func cancel_overwrite() -> bool:
	if not needs_overwrite_confirm():
		return false
	pending_overwrite = -1
	return true

func commit_save(slot: int) -> bool:
	if not valid_slot(slot):
		return false
	var ok: bool = SaveSlots.save(slot, district)
	if ok:
		last_saved_slot = slot
	return ok

func request_load(slot: int) -> bool:
	if not valid_slot(slot):
		return false
	if not SaveSlots.exists(slot):
		return false
	var ok: bool = SaveSlots.load(slot)
	if ok:
		last_loaded_slot = slot
		pending_overwrite = -1
		resume()
	return ok

func slot_info(slot: int) -> Dictionary:
	return SaveSlots.info(slot)

func reset() -> void:
	is_paused = false
	menu_open = false
	district = ""
	selected_slot = 0
	pending_overwrite = -1
	last_saved_slot = 0
	last_loaded_slot = 0
	if get_tree() != null:
		get_tree().paused = false
