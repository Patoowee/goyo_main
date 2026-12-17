extends Node
## Minimal object pool. Pool.acquire(scene, parent) / Pool.release(node)

var _stock: Dictionary = {}   # PackedScene -> Array of idle nodes

func acquire(scene: PackedScene, parent: Node) -> Node:
	var node: Node = null
	var list: Array = _stock.get(scene, [])
	while node == null and not list.is_empty():
		var candidate: Node = list.pop_back()
		if is_instance_valid(candidate):
			node = candidate
	if node == null:
		node = scene.instantiate()
		node.set_meta("pool_scene", scene)
	parent.add_child(node)
	return node

func release(node: Node) -> void:
	_release.call_deferred(node)   # deferred: safe from _process / physics callbacks

func _release(node: Node) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return   # also makes a double release harmless
	node.get_parent().remove_child(node)
	var scene: PackedScene = node.get_meta("pool_scene", null)
	if scene == null:
		node.queue_free()
		return
	if not _stock.has(scene):
		_stock[scene] = []
	_stock[scene].append(node)

func _exit_tree() -> void:
	for list in _stock.values():
		for node in list:
			if is_instance_valid(node):
				node.free()
