extends Node
## Save slot metadata and safe loading.

func _meta_path(slot: int) -> String:
	return "user://slot_meta_%d.json" % slot

func _save_path(slot: int) -> String:
	return "user://save_slot_%d.json" % slot

func save(slot: int, district: String = "") -> bool:
	if slot < 1 or slot > 3:
		return false
	GameManager.save_slot(slot)
	var meta: Dictionary = {
		"time": Time.get_datetime_string_from_system(),
		"district": district,
	}
	var f = FileAccess.open(_meta_path(slot), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(meta))
		f.close()
	return true

func load(slot: int) -> bool:
	if slot < 1 or slot > 3:
		return false
	if not exists(slot):
		return false
	return GameManager.load_slot(slot)

func exists(slot: int) -> bool:
	if slot < 1 or slot > 3:
		return false
	return GameManager.slot_exists(slot)

func info(slot: int) -> Dictionary:
	if slot < 1 or slot > 3 or not exists(slot):
		return {}
	var out: Dictionary = {}
	var meta_path: String = _meta_path(slot)
	if FileAccess.file_exists(meta_path):
		var f = FileAccess.open(meta_path, FileAccess.READ)
		if f:
			var txt = f.get_as_text()
			f.close()
			var json = JSON.new()
			if json.parse(txt) == OK and typeof(json.data) == TYPE_DICTIONARY:
				out["time"] = str(json.data.get("time", ""))
				out["district"] = str(json.data.get("district", "unknown"))
	var save_path: String = _save_path(slot)
	if FileAccess.file_exists(save_path):
		var f2 = FileAccess.open(save_path, FileAccess.READ)
		if f2:
			var txt2 = f2.get_as_text()
			f2.close()
			var json2 = JSON.new()
			if json2.parse(txt2) == OK and typeof(json2.data) == TYPE_DICTIONARY:
				out["gold"] = int(json2.data.get("coin", 0))
	if not out.has("time"):
		out["time"] = str(Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(save_path)))
	if not out.has("district"):
		out["district"] = "unknown"
	if not out.has("gold"):
		out["gold"] = 0
	return out