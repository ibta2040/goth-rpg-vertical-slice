extends Node3D

@export var line: String = "Hello there."
@export var point_a: Vector3 = Vector3.ZERO
@export var point_b: Vector3 = Vector3(6, 0, 0)
@export var speed: float = 1.5
@export var variant_color: Color = Color(1, 1, 1)

var _t: float = 0.0
var _spoken: bool = false
var _model: Node = null

func _ready() -> void:
	if point_a == Vector3.ZERO and point_b == Vector3.ZERO:
		point_a = global_position
		point_b = global_position + Vector3(4, 0, 0)
	var area = Area3D.new()
	add_child(area)
	var col = CollisionShape3D.new()
	var sh = SphereShape3D.new()
	sh.radius = 2.0
	col.shape = sh
	area.add_child(col)
	# optional CC0 model (fallback to primitive if missing)
	var glb_path := "res://assets/models/character-human.glb"
	if FileAccess.file_exists(glb_path):
		var _f = FileAccess.open(glb_path, FileAccess.READ)
		var _size := 0
		if _f:
			_size = _f.get_length()
			_f.close()
		if _size > 0:
			var glb = load(glb_path)
			if glb:
				_model = glb.instantiate()
				add_child(_model)
				for c in get_children():
					if c is MeshInstance3D and c != _model:
						c.visible = false
				_tint_model(_model, variant_color)

	area.body_entered.connect(func(b):
		if b.is_in_group("player") and not _spoken:
			_spoken = true
			var db = get_tree().get_first_node_in_group("dialogue")
			if db == null:
				var root = get_tree().current_scene
				if root:
					db = root.get_node_or_null("DialogueBox")
			if db and db.has_method("show_dialogue"):
				db.show_dialogue(line)
	)

func _process(delta: float) -> void:
	_t += delta * speed
	var p = point_a.lerp(point_b, (sin(_t) * 0.5 + 0.5))
	global_position.x = p.x
	global_position.z = p.z
	if global_position.y < 0.0:
		global_position.y = 0.0
func _tint_model(node: Node, color: Color) -> void:
	if node is MeshInstance3D:
		var mi = node as MeshInstance3D
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color
		mi.material_override = mat
	for c in node.get_children():
		_tint_model(c, color)
