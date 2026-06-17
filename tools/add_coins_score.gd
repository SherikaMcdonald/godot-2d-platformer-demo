@tool
extends EditorScript

func _run() -> void:
	_create_folder("res://scripts")
	_create_folder("res://scenes")
	_create_coin_script()
	_create_game_manager_script()
	_create_coin_scene()
	_add_score_system_and_coins_to_main()
	_refresh_editor()
	print("Coins and score system added to Main.tscn.")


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


func _create_coin_script() -> void:
	var lines: PackedStringArray = [
		"extends Area2D",
		"",
		"signal collected(value: int)",
		"",
		"@export var value: int = 10",
		"@export var float_amplitude: float = 5.0",
		"@export var float_speed: float = 3.0",
		"",
		"var start_y: float = 0.0",
		"var time_passed: float = 0.0",
		"var collected_once: bool = false",
		"",
		"func _ready() -> void:",
		"	add_to_group(\"coins\")",
		"	start_y = global_position.y",
		"	body_entered.connect(_on_body_entered)",
		"",
		"func _process(delta: float) -> void:",
		"	time_passed += delta",
		"	global_position.y = start_y + sin(time_passed * float_speed) * float_amplitude",
		"	rotation += delta * 2.0",
		"",
		"func _on_body_entered(body: Node) -> void:",
		"	if collected_once:",
		"		return",
		"",
		"	if body.name == \"Player\":",
		"		collected_once = true",
		"		collected.emit(value)",
		"		var tween: Tween = create_tween()",
		"		tween.tween_property(self, \"scale\", Vector2.ZERO, 0.15)",
		"		tween.finished.connect(queue_free)"
	]

	_write_lines("res://scripts/coin.gd", lines)


func _create_game_manager_script() -> void:
	var lines: PackedStringArray = [
		"extends Node",
		"",
		"@onready var score_label: Label = get_parent().get_node(\"CanvasLayer/ScoreLabel\")",
		"@onready var message_label: Label = get_parent().get_node(\"CanvasLayer/MessageLabel\")",
		"",
		"var score: int = 0",
		"var total_score_needed: int = 50",
		"",
		"func _ready() -> void:",
		"	add_to_group(\"game_manager\")",
		"	await get_tree().process_frame",
		"	_connect_coins()",
		"	_update_score()",
		"	message_label.text = \"Collect all coins\"",
		"",
		"func _connect_coins() -> void:",
		"	var coins: Array = get_tree().get_nodes_in_group(\"coins\")",
		"	for coin_node in coins:",
		"		var coin: Node = coin_node",
		"		if coin.has_signal(\"collected\"):",
		"			coin.collected.connect(_on_coin_collected)",
		"",
		"func _on_coin_collected(value: int) -> void:",
		"	score += value",
		"	_update_score()",
		"	if score >= total_score_needed:",
		"		message_label.text = \"All coins collected!\"",
		"	else:",
		"		message_label.text = \"Keep collecting coins\"",
		"",
		"func _update_score() -> void:",
		"	score_label.text = \"Score: \" + str(score)"
	]

	_write_lines("res://scripts/game_manager.gd", lines)


func _create_coin_scene() -> void:
	var coin: Area2D = Area2D.new()
	coin.name = "Coin"
	coin.collision_layer = 4
	coin.collision_mask = 1
	coin.set_script(load("res://scripts/coin.gd"))

	var outer: Polygon2D = _make_circle("OuterCoin", 20.0, Color(0.78, 0.46, 0.02, 1.0))
	coin.add_child(outer)

	var inner: Polygon2D = _make_circle("InnerCoin", 15.0, Color(1.0, 0.78, 0.10, 1.0))
	coin.add_child(inner)

	var shine: Polygon2D = _make_circle_at("Shine", Vector2(-5, -5), 4.0, Color(1.0, 0.93, 0.45, 1.0))
	coin.add_child(shine)

	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = "CollisionShape2D"

	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 20.0
	collision.shape = shape

	coin.add_child(collision)

	_save_scene("res://scenes/Coin.tscn", coin)


func _add_score_system_and_coins_to_main() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn") as PackedScene

	if main_scene == null:
		push_error("Main.tscn was not found.")
		return

	var main_root: Node = main_scene.instantiate()

	_remove_existing(main_root, "GameManager")
	_remove_existing(main_root, "CanvasLayer")
	_remove_existing(main_root, "Coin1")
	_remove_existing(main_root, "Coin2")
	_remove_existing(main_root, "Coin3")
	_remove_existing(main_root, "Coin4")
	_remove_existing(main_root, "Coin5")

	var manager: Node = Node.new()
	manager.name = "GameManager"
	manager.set_script(load("res://scripts/game_manager.gd"))
	main_root.add_child(manager)

	var canvas: CanvasLayer = CanvasLayer.new()
	canvas.name = "CanvasLayer"
	main_root.add_child(canvas)

	var score_label: Label = Label.new()
	score_label.name = "ScoreLabel"
	score_label.position = Vector2(24, 20)
	score_label.size = Vector2(250, 40)
	score_label.text = "Score: 0"
	score_label.add_theme_font_size_override("font_size", 28)
	canvas.add_child(score_label)

	var message_label: Label = Label.new()
	message_label.name = "MessageLabel"
	message_label.position = Vector2(420, 20)
	message_label.size = Vector2(520, 50)
	message_label.text = "Collect all coins"
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 28)
	canvas.add_child(message_label)

	_add_coin(main_root, "Coin1", Vector2(260, 520))
	_add_coin(main_root, "Coin2", Vector2(430, 520))
	_add_coin(main_root, "Coin3", Vector2(600, 520))
	_add_coin(main_root, "Coin4", Vector2(770, 520))
	_add_coin(main_root, "Coin5", Vector2(940, 520))

	_save_scene("res://scenes/Main.tscn", main_root)


func _add_coin(root: Node, coin_name: String, position: Vector2) -> void:
	var coin_scene: PackedScene = load("res://scenes/Coin.tscn") as PackedScene
	var coin: Node2D = coin_scene.instantiate() as Node2D
	coin.name = coin_name
	coin.position = position
	root.add_child(coin)


func _remove_existing(root: Node, node_name: String) -> void:
	var existing: Node = root.get_node_or_null(node_name)

	if existing != null:
		root.remove_child(existing)
		existing.free()


func _make_circle(node_name: String, radius: float, color: Color) -> Polygon2D:
	return _make_circle_at(node_name, Vector2.ZERO, radius, color)


func _make_circle_at(node_name: String, center: Vector2, radius: float, color: Color) -> Polygon2D:
	var polygon: Polygon2D = Polygon2D.new()
	polygon.name = node_name
	polygon.color = color

	var points: PackedVector2Array = PackedVector2Array()

	for i in range(36):
		var angle: float = TAU * float(i) / 36.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)

	polygon.polygon = points
	return polygon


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
