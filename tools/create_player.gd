@tool
extends EditorScript

func _run() -> void:
	_create_folder("res://scripts")
	_create_folder("res://scenes")
	_create_player_script()
	_create_player_scene()
	_add_player_to_main()
	_set_main_scene()
	_refresh_editor()
	print("Player created and added to Main.tscn.")


func _create_folder(path: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))


func _write_lines(path: String, lines: PackedStringArray) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)

	if file == null:
		push_error("Could not write file: " + path)
		return

	for i in range(lines.size()):
		file.store_string(lines[i])

		if i < lines.size() - 1:
			file.store_string("\n")

	file.close()


func _create_player_script() -> void:
	var lines: PackedStringArray = [
		"extends CharacterBody2D",
		"",
		"@export var speed: float = 260.0",
		"@export var jump_velocity: float = -450.0",
		"@export var gravity: float = 1100.0",
		"",
		"func _physics_process(delta: float) -> void:",
		"	if not is_on_floor():",
		"		velocity.y += gravity * delta",
		"",
		"	var direction: float = Input.get_axis(\"ui_left\", \"ui_right\")",
		"",
		"	if direction != 0.0:",
		"		velocity.x = direction * speed",
		"	else:",
		"		velocity.x = move_toward(velocity.x, 0.0, speed)",
		"",
		"	if Input.is_action_just_pressed(\"ui_accept\") and is_on_floor():",
		"		velocity.y = jump_velocity",
		"",
		"	move_and_slide()"
	]

	_write_lines("res://scripts/player_controller.gd", lines)


func _create_player_scene() -> void:
	var player: CharacterBody2D = CharacterBody2D.new()
	player.name = "Player"
	player.collision_layer = 1
	player.collision_mask = 1
	player.set_script(load("res://scripts/player_controller.gd"))

	var visual: Polygon2D = Polygon2D.new()
	visual.name = "PlayerVisual"
	visual.color = Color(0.1, 0.35, 1.0, 1.0)
	visual.polygon = PackedVector2Array([
		Vector2(-20, -60),
		Vector2(20, -60),
		Vector2(20, 0),
		Vector2(-20, 0)
	])
	player.add_child(visual)

	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	collision.position = Vector2(0, -30)

	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(40, 60)
	collision.shape = shape

	player.add_child(collision)

	var camera: Camera2D = Camera2D.new()
	camera.name = "Camera2D"
	camera.position = Vector2(0, -80)
	camera.zoom = Vector2(0.9, 0.9)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	player.add_child(camera)

	_save_scene("res://scenes/Player.tscn", player)


func _add_player_to_main() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn") as PackedScene

	if main_scene == null:
		push_error("Main.tscn was not found. Save your main scene first as res://scenes/Main.tscn.")
		return

	var main_root: Node = main_scene.instantiate()

	var existing_player: Node = main_root.get_node_or_null("Player")

	if existing_player != null:
		main_root.remove_child(existing_player)
		existing_player.free()

	var player_scene: PackedScene = load("res://scenes/Player.tscn") as PackedScene
	var player: Node2D = player_scene.instantiate() as Node2D
	player.name = "Player"
	player.position = Vector2(150, 600)

	main_root.add_child(player)

	_save_scene("res://scenes/Main.tscn", main_root)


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


func _set_main_scene() -> void:
	ProjectSettings.set_setting("application/run/main_scene", "res://scenes/Main.tscn")
	ProjectSettings.save()


func _refresh_editor() -> void:
	var editor: EditorInterface = get_editor_interface()

	if editor != null:
		var filesystem: EditorFileSystem = editor.get_resource_filesystem()

		if filesystem != null:
			filesystem.scan()

		editor.open_scene_from_path("res://scenes/Main.tscn")
