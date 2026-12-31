extends Node
## Piece 42 journal, pause menu buttons and HUD festival banner.

var attached_huds: Dictionary = {}
var attached_pauses: Dictionary = {}
var journal_open: bool = false

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_scan")

func _scan() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		_attach_game(g)
	_walk(get_tree().root)

func _on_node_added(node: Node) -> void:
	call_deferred("_try_attach", node)

func _try_attach(node: Node) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	if node is Node3D and node.is_in_group("game"):
		_attach_game(node)
	if node is Control and str(node.name) == "PauseMenu":
		_attach_pause(node)

func _walk(node: Node) -> void:
	if node is Node3D and node.is_in_group("game"):
		_attach_game(node)
	if node is Control and str(node.name) == "PauseMenu":
		_attach_pause(node)
	for c in node.get_children():
		_walk(c)

func _process(_delta: float) -> void:
	var open: bool = NobleFestival.is_open()
	for g in get_tree().get_nodes_in_group("game"):
		var hud = g.get_node_or_null("HUD")
		if hud == null:
			continue
		var banner = hud.get_node_or_null("FestivalBanner")
		if banner != null:
			banner.visible = open
			if open:
				banner.text = "MARKET DAY FESTIVAL: 20 stalls, 4 games, prices down (day %d)" % NobleFestival.day

func _attach_game(game: Node) -> void:
	if game == null or attached_huds.has(game.get_instance_id()):
		return
	var hud = game.get_node_or_null("HUD")
	if hud == null:
		return
	attached_huds[game.get_instance_id()] = true
	if not hud.has_node("FestivalBanner"):
		var banner := Label.new()
		banner.name = "FestivalBanner"
		banner.visible = NobleFestival.is_open()
		banner.text = "MARKET DAY FESTIVAL: 20 stalls, 4 games, prices down"
		banner.position = Vector2(380, 12)
		hud.add_child(banner)
	if not hud.has_node("Piece42Journal"):
		_build_journal(hud)

func _build_journal(hud: Node) -> void:
	var panel := Control.new()
	panel.name = "Piece42Journal"
	panel.visible = false
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel.position = Vector2(200, 70)
	panel.size = Vector2(680, 520)
	hud.add_child(panel)
	var bg := ColorRect.new()
	bg.name = "JournalBackground"
	bg.color = Color(0.05, 0.06, 0.08, 0.92)
	bg.size = Vector2(680, 520)
	panel.add_child(bg)
	var title := Label.new()
	title.name = "JournalTitle"
	title.text = "Quest Journal - grouped by act"
	title.position = Vector2(16, 10)
	panel.add_child(title)
	var txt := Label.new()
	txt.name = "JournalText"
	txt.position = Vector2(16, 44)
	txt.size = Vector2(648, 420)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD
	panel.add_child(txt)
	var close_btn := Button.new()
	close_btn.name = "CloseJournalBtn"
	close_btn.text = "Close Journal"
	close_btn.tooltip_text = "Close the journal"
	close_btn.position = Vector2(16, 472)
	close_btn.pressed.connect(_on_close_journal)
	panel.add_child(close_btn)

func journal_panel() -> Control:
	for g in get_tree().get_nodes_in_group("game"):
		var p = g.get_node_or_null("HUD/Piece42Journal")
		if p != null:
			return p as Control
	return null

func journal_text() -> String:
	var groups: Dictionary = JournalMapPass.grouped_game_quests()
	var lines: Array = []
	for act in JournalMapPass.acts():
		lines.append(str(act))
		if groups.has(act):
			for q in groups[act]:
				lines.append("  - " + str(q))
		else:
			lines.append("  (no quests yet)")
	if groups.has("Other"):
		lines.append("Other")
		for q in groups["Other"]:
			lines.append("  - " + str(q))
	lines.append("")
	var marker: String = JournalMapPass.marker_text()
	lines.append(marker if marker != "" else "No tracked quest")
	var decree = WhiteKeep.call_module("intrigue", "journal_line")
	if typeof(decree) == TYPE_STRING and str(decree) != "":
		lines.append("")
		lines.append(str(decree))
	return "\n".join(lines)

func refresh_journal() -> void:
	var p: Control = journal_panel()
	if p == null:
		return
	var lbl = p.get_node_or_null("JournalText")
	if lbl != null:
		lbl.text = journal_text()

func is_journal_open() -> bool:
	var p: Control = journal_panel()
	return p != null and p.visible

func toggle_journal() -> bool:
	var p: Control = journal_panel()
	if p == null:
		return false
	if p.visible:
		p.visible = false
		journal_open = false
		return false
	refresh_journal()
	p.visible = true
	journal_open = true
	NobleUiAudio.play_open()
	return true

func _on_close_journal() -> void:
	NobleUiAudio.play_click()
	var p: Control = journal_panel()
	if p != null:
		p.visible = false
	journal_open = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		if journal_panel() != null:
			toggle_journal()
			get_viewport().set_input_as_handled()

func _attach_pause(pause: Control) -> void:
	if attached_pauses.has(pause.get_instance_id()):
		return
	attached_pauses[pause.get_instance_id()] = true
	pause.process_mode = Node.PROCESS_MODE_ALWAYS
	var panel = pause.get_node_or_null("Panel")
	if panel == null:
		return
	panel.offset_bottom = maxf(panel.offset_bottom, 250.0)
	var existing := ["ResumeBtn", "SaveBtn", "QuitBtn"]
	var tips := {
		"ResumeBtn": "Close the pause menu and resume play",
		"SaveBtn": "Save the current game",
		"QuitBtn": "Quit to the main menu",
	}
	for bname in existing:
		var b = panel.get_node_or_null(bname)
		if b != null:
			b.tooltip_text = str(tips[bname])
	if panel.get_node_or_null("JournalBtn") == null:
		var jb := Button.new()
		jb.name = "JournalBtn"
		jb.text = "Journal"
		jb.tooltip_text = "Open the quest journal grouped by act"
		jb.set_anchors_preset(Control.PRESET_TOP_LEFT)
		jb.position = Vector2(50, 170)
		jb.size = Vector2(200, 40)
		jb.pressed.connect(_on_journal_button)
		panel.add_child(jb)
	if panel.get_node_or_null("MapBtn") == null:
		var mb := Button.new()
		mb.name = "MapBtn"
		mb.text = "Map"
		mb.tooltip_text = "Open the map screen with district travel buttons"
		mb.set_anchors_preset(Control.PRESET_TOP_LEFT)
		mb.position = Vector2(50, 215)
		mb.size = Vector2(200, 40)
		mb.pressed.connect(_on_map_button)
		panel.add_child(mb)

func _on_journal_button() -> void:
	NobleUiAudio.play_click()
	toggle_journal()

func _on_map_button() -> void:
	NobleUiAudio.play_click()
	MapScreen.open()
