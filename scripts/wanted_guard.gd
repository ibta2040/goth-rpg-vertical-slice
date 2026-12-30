extends Node
## Spawns a guard when wanted level is 2+ and removes it when it drops.

var guard_node: Node3D = null

func spawn_guard(district: String) -> bool:
	if Crime.get_wanted(district) < 2:
		return false
	if guard_node and is_instance_valid(guard_node):
		return true
	guard_node = Node3D.new()
	guard_node.name = "WantedGuard"
	get_tree().root.add_child(guard_node)
	return true

func remove_guard() -> void:
	if guard_node and is_instance_valid(guard_node):
		guard_node.queue_free()
	guard_node = null

func update(district: String) -> void:
	if Crime.get_wanted(district) >= 2:
		spawn_guard(district)
	else:
		remove_guard()

func move_guard_toward(player: Node3D) -> void:
	if guard_node == null or not is_instance_valid(guard_node):
		return
	if player == null or not (player is Node3D):
		return
	var dir := (player.global_position - guard_node.global_position).normalized()
	guard_node.global_position += dir * 2.0