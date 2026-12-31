extends Node
## Piece 43 White Keep UI: decree desk panel and world consequence line.

var attached_huds: Dictionary = {}
var panel: Control = null
var status_label: Label = null
var consequence_label: Label = null
var world_label: Label3D = null

func attach(game: Node) -> void:
	if game == null or attached_huds.has(game.get_instance_id()):
		return
	var hud = game.get_node_or_null("HUD")
	if hud == null:
		return
	attached_huds[game.get_instance_id()] = true
	_build_ui(hud)
	_build_world_label(game)
	refresh_decree_ui()

func _build_ui(hud: Node) -> void:
	var open_btn := Button.new()
	open_btn.name = "DecreeDeskBtn"
	open_btn.text = "Decree Desk"
	open_btn.tooltip_text = "Open the Council Chamber decree desk and choose this week's decree"
	open_btn.position = Vector2(16, 520)
	open_btn.size = Vector2(150, 32)
	open_btn.pressed.connect(open_panel)
	hud.add_child(open_btn)
	panel = Control.new()
	panel.name = "CourtDecreePanel"
	panel.visible = false
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel.position = Vector2(260, 120)
	panel.size = Vector2(560, 380)
	hud.add_child(panel)
	var bg := ColorRect.new()
	bg.name = "DecreeBackground"
	bg.color = Color(0.08, 0.09, 0.12, 0.94)
	bg.size = Vector2(560, 380)
	panel.add_child(bg)
	var title := Label.new()
	title.name = "DecreeTitle"
	title.text = "The White Keep - Decree Desk"
	title.position = Vector2(16, 12)
	panel.add_child(title)
	status_label = Label.new()
	status_label.name = "DecreeStatus"
	status_label.position = Vector2(16, 40)
	status_label.size = Vector2(528, 40)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	panel.add_child(status_label)
	var ci: Node = WhiteKeep.mod("intrigue")
	var y: float = 92.0
	for id in ci.decrees():
		var b := Button.new()
		b.name = "DecreeBtn_" + str(id)
		b.text = "%s - %s" % [str(ci.decree_name(str(id))), str(ci.effect_text(str(id)))]
		b.tooltip_text = "Choose the %s decree for this week: %s" % [str(ci.decree_name(str(id))), str(ci.effect_text(str(id)))]
		b.position = Vector2(16, y)
		b.size = Vector2(528, 40)
		b.pressed.connect(_on_decree_pressed.bind(str(id)))
		panel.add_child(b)
		y += 48.0
	consequence_label = Label.new()
	consequence_label.name = "CourtConsequenceLabel"
	consequence_label.visible = false
	consequence_label.position = Vector2(16, 240)
	consequence_label.size = Vector2(528, 44)
	consequence_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	consequence_label.modulate = Color(1.0, 0.86, 0.5)
	panel.add_child(consequence_label)
	var close_btn := Button.new()
	close_btn.name = "CloseDecreeBtn"
	close_btn.text = "Close Decree Desk"
	close_btn.tooltip_text = "Close the decree desk"
	close_btn.position = Vector2(16, 320)
	close_btn.size = Vector2(220, 38)
	close_btn.pressed.connect(close_panel)
	panel.add_child(close_btn)

func _build_world_label(game: Node) -> void:
	var root = game.get_node_or_null("WhiteKeep")
	if root == null:
		return
	world_label = Label3D.new()
	world_label.name = "CourtConsequence"
	world_label.position = Vector3(200.0, 3.5, 20.0)
	world_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	world_label.text = ""
	world_label.visible = false
	root.add_child(world_label)

func open_panel() -> bool:
	if panel == null:
		return false
	panel.visible = true
	refresh_decree_ui()
	return true

func close_panel() -> bool:
	if panel == null:
		return false
	panel.visible = false
	return true

func _on_decree_pressed(id: String) -> void:
	var ci: Node = WhiteKeep.mod("intrigue")
	if ci != null:
		ci.choose_decree(id)

func refresh_decree_ui() -> void:
	var ci: Node = WhiteKeep.mod("intrigue")
	if ci == null:
		return
	var cur: String = str(ci.current())
	if status_label != null:
		if cur == "":
			status_label.text = "Week %d - No decree chosen yet. Pick one of three." % int(ci.get("week"))
		elif bool(ci.can_choose_this_week()):
			status_label.text = "Week %d - Choose this week's decree." % int(ci.get("week"))
		else:
			status_label.text = "Week %d - Current decree: %s (%s)" % [int(ci.get("week")), str(ci.decree_name(cur)), str(ci.effect_text(cur))]
	if panel != null:
		for id in ci.decrees():
			var b = panel.get_node_or_null("DecreeBtn_" + str(id))
			if b is Button:
				(b as Button).disabled = not bool(ci.can_choose_this_week())
	var line: String = str(ci.current_consequence_line())
	if consequence_label != null:
		consequence_label.visible = line != ""
		consequence_label.text = line
	if world_label != null:
		world_label.visible = line != ""
		world_label.text = line
	if JournalMapUi != null and JournalMapUi.journal_open:
		JournalMapUi.refresh_journal()
