extends Node
## Piece 42 companion upgrade screen.

const ABILITY_COST: int = 40
const TIER_COSTS: Array = [25, 50, 100]
const TIER_LABELS: Array = ["Bronze", "Silver", "Gold"]

var attached_pauses: Dictionary = {}
var last_message: String = ""

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_scan")
	call_deferred("_load_progress")

func _load_progress() -> void:
	CompanionUpgrades.load_state()

func _scan() -> void:
	_walk(get_tree().root)

func _walk(node: Node) -> void:
	if node is Control and str(node.name) == "PauseMenu":
		_attach(node)
	for c in node.get_children():
		_walk(c)

func _on_node_added(node: Node) -> void:
	call_deferred("_try_attach", node)

func _try_attach(node: Node) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	if node is Control and str(node.name) == "PauseMenu":
		_attach(node)

func _attach(pause: Control) -> void:
	if attached_pauses.has(pause.get_instance_id()):
		return
	attached_pauses[pause.get_instance_id()] = true
	pause.process_mode = Node.PROCESS_MODE_ALWAYS
	var panel = pause.get_node_or_null("Panel")
	if panel == null:
		return
	panel.offset_bottom = maxf(panel.offset_bottom, 250.0)
	if panel.get_node_or_null("CompanionsBtn") == null:
		var btn := Button.new()
		btn.name = "CompanionsBtn"
		btn.text = "Companions"
		btn.tooltip_text = "Open companion abilities and relic upgrades"
		btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
		btn.position = Vector2(50, 260)
		btn.size = Vector2(200, 40)
		btn.pressed.connect(_on_companions_button)
		panel.add_child(btn)
	if pause.get_node_or_null("CompanionScreen") == null:
		_build_screen(pause)

func _build_screen(pause: Control) -> void:
	var screen := Control.new()
	screen.name = "CompanionScreen"
	screen.visible = false
	screen.process_mode = Node.PROCESS_MODE_ALWAYS
	screen.position = Vector2(360, 40)
	screen.size = Vector2(640, 600)
	pause.add_child(screen)
	var bg := ColorRect.new()
	bg.name = "CompanionsBackground"
	bg.color = Color(0.07, 0.08, 0.1, 0.94)
	bg.size = Vector2(640, 600)
	screen.add_child(bg)
	var title := Label.new()
	title.name = "CompanionsTitle"
	title.text = "Companion Upgrades"
	title.position = Vector2(14, 10)
	screen.add_child(title)
	var msg := Label.new()
	msg.name = "CompanionMsg"
	msg.text = ""
	msg.position = Vector2(250, 10)
	screen.add_child(msg)
	var y: float = 44.0
	for id in CompanionUpgrades.COMPANIONS:
		var row := Label.new()
		row.name = "CompanionRow_" + str(id)
		row.text = str(id).capitalize()
		row.position = Vector2(14, y)
		screen.add_child(row)
		var abtn := Button.new()
		abtn.name = "AbilityBtn_" + str(id)
		abtn.position = Vector2(140, y)
		abtn.size = Vector2(230, 32)
		abtn.tooltip_text = "Buy %s for %s (%d gold)" % [CompanionUpgrades.new_ability(str(id)), str(id).capitalize(), ABILITY_COST]
		abtn.set_meta("companion_id", str(id))
		abtn.set_meta("upgrade_kind", "ability")
		abtn.pressed.connect(_on_ability_pressed.bind(str(id)))
		screen.add_child(abtn)
		for t in range(3):
			var tbtn := Button.new()
			tbtn.name = "RelicBtn_%s_%d" % [str(id), t + 1]
			tbtn.position = Vector2(380 + t * 84, y)
			tbtn.size = Vector2(80, 32)
			tbtn.tooltip_text = "Buy %s relic tier %d for %s (%d gold)" % [str(TIER_LABELS[t]), t + 1, str(id).capitalize(), int(TIER_COSTS[t])]
			tbtn.set_meta("companion_id", str(id))
			tbtn.set_meta("upgrade_kind", "tier")
			tbtn.set_meta("tier", t + 1)
			tbtn.pressed.connect(_on_tier_pressed.bind(str(id), t + 1))
			screen.add_child(tbtn)
		y += 58.0
	var close_btn := Button.new()
	close_btn.name = "CloseCompanionsBtn"
	close_btn.text = "Close"
	close_btn.tooltip_text = "Close the companion upgrades screen"
	close_btn.position = Vector2(14, 540)
	close_btn.size = Vector2(140, 36)
	close_btn.pressed.connect(_on_close_pressed)
	screen.add_child(close_btn)
	refresh()

func screen_for_pause(pause: Control) -> Control:
	if pause == null:
		return null
	return pause.get_node_or_null("CompanionScreen") as Control

func is_screen_open(pause: Control = null) -> bool:
	var s: Control = null
	if pause != null:
		s = screen_for_pause(pause)
	else:
		for g in get_tree().get_nodes_in_group("game"):
			var pm = g.get_node_or_null("PauseMenu")
			if pm != null:
				s = screen_for_pause(pm as Control)
	if s != null:
		return s.visible
	return false

func toggle_screen(pause: Control = null) -> bool:
	if pause == null:
		pause = _first_pause()
	var s: Control = screen_for_pause(pause)
	if s == null:
		return false
	s.visible = not s.visible
	refresh()
	if s.visible:
		NobleUiAudio.play_open()
	return s.visible

func _first_pause() -> Control:
	for g in get_tree().get_nodes_in_group("game"):
		var pm = g.get_node_or_null("PauseMenu")
		if pm != null and pm is Control:
			return pm as Control
	return null

func _all_screens() -> Array:
	var out: Array = []
	var tree := get_tree()
	if tree == null:
		return out
	for g in tree.get_nodes_in_group("game"):
		var pm = g.get_node_or_null("PauseMenu")
		if pm != null:
			var s = pm.get_node_or_null("CompanionScreen")
			if s != null:
				out.append(s)
	return out

func buy_ability(id: String) -> bool:
	if not CompanionUpgrades.has_companion(id):
		last_message = "Unknown companion"
		return false
	if CompanionUpgrades.is_unlocked(id):
		last_message = "Ability already bought"
		refresh()
		return false
	if GameManager.coin < ABILITY_COST:
		last_message = "Not enough gold"
		refresh()
		return false
	GameManager.coin -= ABILITY_COST
	CompanionUpgrades.unlock_ability(id)
	last_message = "%s learned %s" % [str(id).capitalize(), CompanionUpgrades.new_ability(id)]
	refresh()
	return true

func next_tier_cost(id: String) -> int:
	if not CompanionUpgrades.has_companion(id):
		return 0
	var next_tier: int = CompanionUpgrades.gear_tier(id) + 1
	if next_tier > TIER_COSTS.size():
		return 0
	return int(TIER_COSTS[next_tier - 1])

func buy_tier(id: String) -> bool:
	if not CompanionUpgrades.has_companion(id):
		last_message = "Unknown companion"
		return false
	if CompanionUpgrades.gear_tier(id) >= 3:
		last_message = "Relic is already gold"
		refresh()
		return false
	var cost: int = next_tier_cost(id)
	if GameManager.coin < cost:
		last_message = "Not enough gold"
		refresh()
		return false
	GameManager.coin -= cost
	CompanionUpgrades.upgrade_gear(id)
	last_message = "%s relic: %s" % [str(id).capitalize(), CompanionUpgrades.tier_name(id)]
	refresh()
	return true

func refresh() -> void:
	for s in _all_screens():
		var msg = s.get_node_or_null("CompanionMsg")
		if msg != null:
			msg.text = last_message
		for id in CompanionUpgrades.COMPANIONS:
			var abtn = s.get_node_or_null("AbilityBtn_" + str(id))
			if abtn != null:
				var owned: bool = CompanionUpgrades.is_unlocked(str(id))
				abtn.text = "%s (%s)" % [CompanionUpgrades.new_ability(str(id)), "owned" if owned else "%d gold" % ABILITY_COST]
				abtn.disabled = owned
				abtn.tooltip_text = ("%s is owned" % CompanionUpgrades.new_ability(str(id))) if owned else ("Buy %s for %s (%d gold)" % [CompanionUpgrades.new_ability(str(id)), str(id).capitalize(), ABILITY_COST])
			for t in range(3):
				var tbtn = s.get_node_or_null("RelicBtn_%s_%d" % [str(id), t + 1])
				if tbtn == null:
					continue
				var tier: int = CompanionUpgrades.gear_tier(str(id))
				var lvl: int = t + 1
				var owned_tier: bool = tier >= lvl
				var can_buy: bool = lvl == tier + 1
				tbtn.text = "%s%s" % [str(TIER_LABELS[t]), " (owned)" if owned_tier else " %dg" % int(TIER_COSTS[t])]
				tbtn.disabled = not can_buy
				if owned_tier:
					tbtn.tooltip_text = "%s relic tier %d for %s is owned" % [str(TIER_LABELS[t]), lvl, str(id).capitalize()]
				else:
					tbtn.tooltip_text = "Buy %s relic tier %d for %s (%d gold)" % [str(TIER_LABELS[t]), lvl, str(id).capitalize(), int(TIER_COSTS[t])]

func _on_companions_button() -> void:
	NobleUiAudio.play_click()
	toggle_screen(_first_pause())

func _on_ability_pressed(id: String) -> void:
	NobleUiAudio.play_click()
	buy_ability(id)

func _on_tier_pressed(id: String, _tier: int) -> void:
	NobleUiAudio.play_click()
	buy_tier(id)

func _on_close_pressed() -> void:
	NobleUiAudio.play_click()
	for s in _all_screens():
		s.visible = false
