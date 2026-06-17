@tool
extends EditorScript

func _run() -> void:
	_add_platforms_and_reposition_objects()
	_refresh_editor()
	print("Platforms and improved level layout added to Main.tscn.")


func _add_platforms_and_reposition_objects() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn") as PackedScene

	if main_scene == null:
		push_error("Main.tscn was not found.")
		return

	var main_root: Node = main_scene.instantiate()

	_remove_existing(main_root, "Platform1")
	_remove_existing(main_root, "Platform2")
	_remove_existing(main_root, "Platform3")
	_remove_existing(main_root, "Platform4")
	_remove_existing(main_root, "Platform5")

	_add_platform(main_root, "Platform1", Vector2(320, 485), Vector2(220, 30))
	_add_platform(main_root, "Platform2", Vector2(560, 400), Vector2(220, 30))
	_add_platform(main_root, "Platform3", Vector2(820, 325), Vector2(230, 30))
	_add_platform(main_root, "Platform4", Vector2(1040, 430), Vector2(210, 30))
	_add_platform(main_root, "Platform5", Vector2(1180, 345), Vector2(200, 30))

	_move_node(main_root, "Player", Vector2(120, 600))
	_move_node(main_root, "Coin1", Vector2(320, 440))
	_move_node(main_root, "Coin2", Vector2(560, 355))
	_move_node(main_root, "Coin3", Vector2(820, 280))
	_move_node(main_root, "Coin4", Vector2(1040, 385))
	_move_node(main_root, "Coin5", Vector2(1180, 300))
	_move_node(main_root, "Enemy", Vector2(850, 600))
	_move_node(main_root, "Hazard1", Vector2(520, 585))
	_move_node(main_root, "Hazard2", Vector2(1080, 585))
	_move_node(main_root, "FinishGate", Vector2(1220, 600))

	_save_scene("res://scenes/Main.tscn", main_root)


func _add_platform(root: Node, platform_name: String, position: Vector2, size: Vector2) -> void:
	var platform: StaticBody2D = StaticBody2D.new()
	platform.name = platform_name
	platform.position = position
	platform.collision_layer = 1
	platform.collision_mask = 1
	root.add_child(platform)

	var grass: Polygon2D = Polygon2D.new()
	grass.name = "GrassTop"
	grass.color = Color(0.18, 0.62, 0.24, 1.0)
	grass.polygon = PackedVector2Array([
		Vector2(-size.x / 2.0, -size.y / 2.0),
		Vector2(size.x / 2.0, -size.y / 2.0),
		Vector2(size.x / 2.0, -size.y / 2.0 + 8.0),
		Vector2(-size.x / 2.0, -size.y / 2.0 + 8.0)
	])
	platform.add_child(grass)

	var dirt: Polygon2D = Polygon2D.new()
	dirt.name = "DirtBase"
	dirt.color = Color(0.33, 0.21, 0.12, 1.0)
	dirt.polygon = PackedVector2Array([
		Vector2(-size.x / 2.0, -size.y / 2.0 + 8.0),
		Vector2(size.x / 2.0, -size.y / 2.0 + 8.0),
		Vector2(size.x / 2.0, size.y / 2.0),
		Vector2(-size.x / 2.0, size.y / 2.0)
	])
	platform.add_child(dirt)

	var shadow: Polygon2D = Polygon2D.new()
	shadow.name = "BottomShadow"
	shadow.color = Color(0.16, 0.09, 0.05, 1.0)
	shadow.polygon = PackedVector2Array([
		Vector2(-size.x / 2.0, size.y / 2.0 - 5.0),
		Vector2(size.x / 2.0, size.y / 2.0 - 5.0),
		Vector2(size.x / 2.0, size.y / 2.0),
		Vector2(-size.x / 2.0, size.y / 2.0)
	])
	platform.add_child(shadow)

	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = "CollisionShape2D"

	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	collision.shape = shape

	platform.add_child(collision)


func _move_node(root: Node, node_name: String, new_position: Vector2) -> void:
	var node: Node2D = root.get_node_or_null(node_name) as Node2D

	if node != null:
		node.position = new_position


func _remove_existing(root: Node, node_name: String) -> void:
	var existing: Node = root.get_node_or_null(node_name)

	if existing != null:
		root.remove_child(existing)
		existing.free()


func _save_scene(path: String, scene_root: Node) -> void:
	_set_owner_recursive(scene_root, scene_root)

	var packed_scene: PackedScene = PackedScene.new()
	var pack_result: Error = packed_scene.pack(scene_root)

	if pack_result != OK:
		push_error("Could not pack scene: " + path)
		return

	var save_result: Error = ResourceSaver.save(packed_scene, path)

	if save_result != OK:
		push_error("Could not save scene: " + path)

	scene_root.free()


func _set_owner_recursive(node: Node, scene_root: Node) -> void:
	for i in range(node.get_child_count()):
		var child: Node = node.get_child(i)
		child.owner = scene_root
		_set_owner_recursive(child, scene_root)


func _refresh_editor() -> void:
	var editor: EditorInterface = get_editor_interface()

	if editor != null:
		var filesystem: EditorFileSystem = editor.get_resource_filesystem()

		if filesystem != null:
			filesystem.scan()

		editor.open_scene_from_path("res://scenes/Main.tscn")
