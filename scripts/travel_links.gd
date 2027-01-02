extends Node
## District travel links. Checks every link in both directions.

func links() -> Array:
	return [
		{
			"name": "noble_quarter<->salt_steps",
			"a_connects": Callable(SaltSteps, "connects_to_noble"),
			"b_connects": Callable(NobleQuarter, "connects_to_salt_steps"),
			"a_to_b": Callable(SaltSteps, "travel_from_noble"),
			"b_to_a": Callable(SaltSteps, "travel_back"),
		},
		{
			"name": "kiln<->salt_steps",
			"a_connects": Callable(SaltSteps, "connects_to_kiln"),
			"b_connects": Callable(Kiln, "connects_to_salt_steps"),
			"a_to_b": Callable(SaltSteps, "travel_from_kiln"),
			"b_to_a": Callable(SaltSteps, "travel_back"),
		},
		{
			"name": "salt_steps<->ashen_foothills",
			"a_connects": Callable(SaltSteps, "connects_to_ashen_foothills"),
			"b_connects": Callable(AshenFoothills, "connects_to_salt_steps"),
			"a_to_b": Callable(AshenFoothills, "travel_from_salt_steps"),
			"b_to_a": Callable(AshenFoothills, "travel_back"),
		},
		{
			"name": "ashen_foothills<->old_mine",
			"a_connects": Callable(AshenFoothills, "connects_to_old_mine"),
			"b_connects": Callable(OldMine, "connects_to_ashen_foothills"),
			"a_to_b": Callable(AshenFoothills, "travel_from_old_mine"),
			"b_to_a": Callable(AshenFoothills, "travel_back"),
		},
		{
			"name": "harbour_quarter<->glass_harbour",
			"a_connects": Callable(GlassHarbour, "connects_to_harbour_quarter"),
			"b_connects": Callable(HarbourWorld, "connects_to_glass_harbour"),
			"a_to_b": Callable(GlassHarbour, "travel_from_harbour_quarter"),
			"b_to_a": Callable(GlassHarbour, "travel_back"),
		},
		{
			"name": "rivercamp<->glass_harbour",
			"a_connects": Callable(GlassHarbour, "connects_to_rivercamp"),
			"b_connects": Callable(Rivercamp, "connects_to_glass_harbour"),
			"a_to_b": Callable(GlassHarbour, "travel_from_rivercamp"),
			"b_to_a": Callable(GlassHarbour, "travel_back"),
		},
		{
			"name": "glass_harbour<->sunken_abbey",
			"a_connects": Callable(SunkenAbbey, "connects_to_glass_harbour"),
			"b_connects": Callable(GlassHarbour, "connects_to_sunken_abbey"),
			"a_to_b": Callable(SunkenAbbey, "travel_from_glass_harbour"),
			"b_to_a": Callable(SunkenAbbey, "travel_back"),
		},
		{
			"name": "city_plaza<->kiln_quarter",
			"a_connects": Callable(Kiln, "connects_to_plaza"),
			"b_connects": Callable(FastTravelMenu, "has_place").bind("city_plaza"),
			"a_to_b": Callable(FastTravelMenu, "travel_to").bind("kiln_quarter"),
			"b_to_a": Callable(FastTravelMenu, "travel_to").bind("city_plaza"),
		},
		{
			"name": "city_plaza<->lantern_row",
			"a_connects": Callable(Lantern, "connects_to_plaza"),
			"b_connects": Callable(FastTravelMenu, "has_place").bind("city_plaza"),
			"a_to_b": Callable(FastTravelMenu, "travel_to").bind("lantern_row"),
			"b_to_a": Callable(FastTravelMenu, "travel_to").bind("city_plaza"),
		},
		{
			"name": "kiln<->lantern_row",
			"a_connects": Callable(Lantern, "connects_to_kiln"),
			"b_connects": Callable(Kiln, "connects_to_lantern_row"),
			"a_to_b": Callable(FastTravelMenu, "travel_to").bind("lantern_row"),
			"b_to_a": Callable(FastTravelMenu, "travel_to").bind("kiln_quarter"),
		},
		{
			"name": "noble_quarter<->prison",
			"a_connects": Callable(Prison, "connects_to_noble_quarter"),
			"b_connects": Callable(NobleQuarter, "connects_to_prison"),
		},
		{
			"name": "prison<->undercity",
			"a_connects": Callable(Prison, "connects_to_undercity"),
			"b_connects": Callable(Undercity, "connects_to_prison"),
		},
		{
			"name": "undercity<->old_mine",
			"a_connects": Callable(OldMine, "connect_to_undercity"),
			"b_connects": Callable(Undercity, "connects_to_old_mine"),
		},
		{
			"name": "white_keep<->noble_quarter",
			"a_connects": Callable(WhiteKeep, "connects_to_noble_quarter"),
			"b_connects": Callable(FastTravelMenu, "route_allowed").bind("noble_quarter", "white_keep"),
			"a_to_b": Callable(FastTravelMenu, "route_allowed").bind("white_keep", "noble_quarter"),
			"b_to_a": Callable(FastTravelMenu, "route_allowed").bind("noble_quarter", "white_keep"),
		},
		{
			"name": "white_keep<->prison_gate",
			"a_connects": Callable(WhiteKeep, "connects_to_prison_gate"),
			"b_connects": Callable(FastTravelMenu, "route_allowed").bind("prison_sewers", "white_keep"),
			"a_to_b": Callable(FastTravelMenu, "route_allowed").bind("white_keep", "prison_sewers"),
			"b_to_a": Callable(FastTravelMenu, "route_allowed").bind("prison_sewers", "white_keep"),
		},
		{
			"name": "glass_harbour<->grey_fens",
			"a_connects": Callable(GlassHarbour, "connects_to_grey_fens"),
			"b_connects": Callable(GreyFens, "connects_to_glass_harbour"),
			"a_to_b": Callable(GreyFens, "travel_door_to").bind("glass_harbour"),
			"b_to_a": Callable(GlassHarbour, "travel_from_grey_fens"),
		},
		{
			"name": "rivercamp<->grey_fens",
			"a_connects": Callable(Rivercamp, "connects_to_grey_fens"),
			"b_connects": Callable(GreyFens, "connects_to_rivercamp"),
			"a_to_b": Callable(GreyFens, "travel_door_to").bind("rivercamp"),
			"b_to_a": Callable(Rivercamp, "travel_from_grey_fens"),
		},
		{
			"name": "grey_fens<->ironhold",
			"a_connects": Callable(GreyFens, "connects_to_ironhold"),
			"b_connects": Callable(Ironhold, "connects_to_grey_fens"),
			"a_to_b": Callable(Ironhold, "travel_door_to").bind("grey_fens"),
			"b_to_a": Callable(GreyFens, "travel_from_ironhold"),
		},
		{
			"name": "old_mine<->ironhold",
			"a_connects": Callable(OldMine, "connects_to_ironhold"),
			"b_connects": Callable(Ironhold, "connects_to_old_mine"),
			"a_to_b": Callable(Ironhold, "travel_from_old_mine"),
			"b_to_a": Callable(OldMine, "travel_from_ironhold"),
		},
	]

func link_count() -> int:
	return links().size()

func link_names() -> Array:
	var out: Array = []
	for l in links():
		out.append(str(l.get("name", "")))
	return out

func has_link(link_name: String) -> bool:
	return link_names().has(link_name)

func check_link(entry: Dictionary) -> bool:
	for key in ["a_connects", "b_connects", "a_to_b", "b_to_a"]:
		if entry.has(key):
			var c: Callable = entry[key]
			if not c.is_valid() or not bool(c.call()):
				return false
	return true

func check_all() -> Dictionary:
	var out: Dictionary = {}
	for l in links():
		out[str(l.get("name", ""))] = check_link(l)
	return out

func failed_links() -> Array:
	var out: Array = []
	var results: Dictionary = check_all()
	for key in results.keys():
		if not bool(results[key]):
			out.append(key)
	return out

func all_ok() -> bool:
	return failed_links().is_empty()

func reset() -> void:
	FastTravelMenu.reset()
