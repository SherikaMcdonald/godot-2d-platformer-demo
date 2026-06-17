@tool
extends EditorScript

func _run() -> void:
	_create_folder("res://scripts")
	_create_folder("res://scenes")
	_update_player_script()
	_update_game_manager_script()
	_create_enemy_script()
	_create_hazard_script()
	_create_finish_gate_script()
	_create_enemy_scene()
	_add_enemy_hazards_finish_to_main()
	_refresh_editor()
	print("Enemy, hazards, lives, and finish gate added to Main.tscn.")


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


func _update_player_script() -> void:
	var lines: PackedStringArray = [
		"extends CharacterBody2D",
		"",
		"signal player_damaged",
		"",
		"@export var speed: float = 260.0",
		"@export var jump_velocity: float = -450.0",
		"@export var gravity: float = 1100.0",
		"",
		"var spawn_position: Vector2",
		"var is_respawning: bool = false",
		"",
		"func _ready() -> void:",
		"	add_to_group(\"player\")",
		"	spawn_position = global_position",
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
		"	move_and_slide()",
		"",
		"func damage_and_respawn() -> void:",
		"	if is_respawning:",
		"		return",
		"",
		"	is_respawning = true",
		"	player_damaged.emit()",
		"	velocity = Vector2.ZERO",
		"	await get_tree().create_timer(0.35).timeout",
		"	global_position = spawn_position",
		"	velocity = Vector2.ZERO",
		"	is_respawning = false"
	]

	_write_lines("res://scripts/player_controller.gd", lines)


func _update_game_manager_script() -> void:
	var lines: PackedStringArray = [
		"extends Node",
		"",
		"@onready var score_label: Label = get_parent().get_node(\"CanvasLayer/ScoreLabel\")",
		"@onready var lives_label: Label = get_parent().get_node(\"CanvasLayer/LivesLabel\")",
		"@onready var message_label: Label = get_parent().get_node(\"CanvasLayer/MessageLabel\")",
		"@onready var player: CharacterBody2D = get_parent().get_node(\"Player\")",
		"",
		"var score: int = 0",
		"var lives: int = 3",
		"var total_score_needed: int = 50",
		"var level_complete: bool = false",
		"",
		"func _ready() -> void:",
		"	add_to_group(\"game_manager\")",
		"	await get_tree().process_frame",
		"	_connect_coins()",
		"	_connect_player()",
		"	_update_hud()",
		"	message_label.text = \"Collect all coins\"",
		"",
		"func _connect_coins() -> void:",
		"	var coins: Array = get_tree().get_nodes_in_group(\"coins\")",
		"	for coin_node in coins:",
		"		var coin: Node = coin_node",
		"		if coin.has_signal(\"collected\"):",
		"			coin.collected.connect(_on_coin_collected)",
		"",
		"func _connect_player() -> void:",
		"	if player.has_signal(\"player_damaged\"):",
		"		player.player_damaged.connect(_on_player_damaged)",
		"",
		"func _on_coin_collected(value: int) -> void:",
		"	if level_complete:",
		"		return",
		"	score += value",
		"	_update_hud()",
		"	if score >= total_score_needed:",
		"		message_label.text = \"All coins collected. Reach the gate!\"",
		"	else:",
		"		message_label.text = \"Keep collecting coins\"",
		"",
		"func _on_player_damaged() -> void:",
		"	if level_complete:",
		"		return",
		"	lives = max(lives - 1, 0)",
		"	_update_hud()",
		"	if lives <= 0:",
		"		lives = 3",
		"		score = max(score - 20, 0)",
		"		message_label.text = \"Lives restored. Try again.\"",
		"		_update_hud()",
		"	else:",
		"		message_label.text = \"Avoid enemies and hazards\"",
		"",
		"func complete_level() -> void:",
		"	if level_complete:",
		"		return",
		"	level_complete = true",
		"	message_label.text = \"Level Complete!\"",
		"	_update_hud()",
		"",
		"func _update_hud() -> void:",
		"	score_label.text = \"Score: \" + str(score)",
		"	lives_label.text = \"Lives: \" + str(lives)"
	]

	_write_lines("res://scripts/game_manager.gd", lines)


func _create_enemy_script() -> void:
	var lines: PackedStringArray = [
		"extends CharacterBody2D",
		"",
		"@export var speed: float = 90.0",
		"@export var gravity: float = 1100.0",
		"@export var left_limit: float = 700.0",
		"@export var right_limit: float = 1050.0",
		"",
		"var direction: int = 1",
		"",
		"func _ready() -> void:",
		"	$DamageArea.body_entered.connect(_on_damage_area_body_entered)",
		"",
		"func _physics_process(delta: float) -> void:",
		"	if not is_on_floor():",
		"		velocity.y += gravity * delta",
		"",
		"	velocity.x = speed * direction",
		"	move_and_slide()",
		"",
		"	if global_position.x >= right_limit:",
		"		direction = -1",
		"	elif global_position.x <= left_limit:",
		"		direction = 1",
		"",
		"func _on_damage_area_body_entered(body: Node) -> void:",
		"	if body.has_method(\"damage_and_respawn\"):",
		"		body.damage_and_respawn()"
	]

	_write_lines("res://scripts/enemy_patrol.gd", lines)


func _create_hazard_script() -> void:
	var lines: PackedStringArray = [
		"extends Area2D",
		"",
		"func _ready() -> void:",
		"	body_entered.connect(_on_body_entered)",
		"",
		"func _on_body_entered(body: Node) -> void:",
		"	if body.has_method(\"damage_and_respawn\"):",
		"		body.damage_and_respawn()"
	]

	_write_lines("res://scripts/hazard.gd", lines)


func _create_finish_gate_script() -> void:
	var lines: PackedStringArray = [
		"extends Area2D",
		"",
		"@export var required_score: int = 50",
		"",
		"var finished: bool = false",
		"",
		"func _ready() -> void:",
		"	body_entered.connect(_on_body_entered)",
		"",
		"func _on_body_entered(body: Node) -> void:",
		"	if finished:",
		"		return",
		"",
		"	if not body.is_in_group(\"player\"):",
		"		return",
		"",
		"	var manager: Node = get_tree().get_first_node_in_group(\"game_manager\")",
		"",
		"	if manager == null:",
		"		return",
		"",
		"	if manager.score >= required_score:",
		"		finished = true",
		"		manager.complete_level()",
		"	else:",
		"		manager.message_label.text = \"Collect all coins first.\""
	]

	_write_lines("res://scripts/finish_gate.gd", lines)


func _create_enemy_scene() -> void:
	var enemy: CharacterBody2D = CharacterBody2D.new()
	enemy.name = "Enemy"
	enemy.collision_layer = 2
	enemy.collision_mask = 1
	enemy.set_script(load("res://scripts/enemy_patrol.gd"))

	var visual: Polygon2D = Polygon2D.new()
	visual.name = "EnemyVisual"
	visual.color = Color(0.9, 0.1, 0.15, 1.0)
	visual.polygon = PackedVector2Array([
		Vector2(-25, -45),
		Vector2(25, -45),
		Vector2(25, 0),
		Vector2(-25, 0)
	])
	enemy.add_child(visual)

	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	collision.position = Vector2(0, -22)

	var body_shape: RectangleShape2D = RectangleShape2D.new()
	body_shape.size = Vector2(50, 45)
	collision.shape = body_shape
	enemy.add_child(collision)

	var damage_area: Area2D = Area2D.new()
	damage_area.name = "DamageArea"
	damage_area.collision_layer = 2
	damage_area.collision_mask = 1
	enemy.add_child(damage_area)

	var damage_collision: CollisionShape2D = CollisionShape2D.new()
	damage_collision.name = "CollisionShape2D"
	damage_collision.position = Vector2(0, -22)

	var damage_shape: RectangleShape2D = RectangleShape2D.new()
	damage_shape.size = Vector2(60, 55)
	damage_collision.shape = damage_shape
	damage_area.add_child(damage_collision)

	_save_scene("res://scenes/Enemy.tscn", enemy)


func _add_enemy_hazards_finish_to_main() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn") as PackedScene

	if main_scene == null:
		push_error("Main.tscn was not found.")
		return

	var main_root: Node = main_scene.instantiate()

	_remove_existing(main_root, "Enemy")
	_remove_existing(main_root, "Hazard1")
	_remove_existing(main_root, "Hazard2")
	_remove_existing(main_root, "FinishGate")

	_add_lives_label(main_root)
	_add_enemy(main_root, Vector2(850, 600))
	_add_hazard(main_root, "Hazard1", Vector2(530, 585), Vector2(120, 30))
	_add_hazard(main_root, "Hazard2", Vector2(1120, 585), Vector2(140, 30))
	_add_finish_gate(main_root, Vector2(1180, 600))

	_save_scene("res://scenes/Main.tscn", main_root)


func _add_lives_label(root: Node) -> void:
	var canvas: Node = root.get_node_or_null("CanvasLayer")

	if canvas == null:
		var new_canvas: CanvasLayer = CanvasLayer.new()
		new_canvas.name = "CanvasLayer"
		root.add_child(new_canvas)
		canvas = new_canvas

	var existing: Node = canvas.get_node_or_null("LivesLabel")

	if existing != null:
		canvas.remove_child(existing)
		existing.free()

	var lives_label: Label = Label.new()
	lives_label.name = "LivesLabel"
	lives_label.position = Vector2(24, 55)
	lives_label.size = Vector2(250, 40)
	lives_label.text = "Lives: 3"
	lives_label.add_theme_font_size_override("font_size", 28)
	canvas.add_child(lives_label)


func _add_enemy(root: Node, position: Vector2) -> void:
	var enemy_scene: PackedScene = load("res://scenes/Enemy.tscn") as PackedScene
	var enemy: Node2D = enemy_scene.instantiate() as Node2D
	enemy.name = "Enemy"
	enemy.position = position
	root.add_child(enemy)


func _add_hazard(root: Node, hazard_name: String, position: Vector2, size: Vector2) -> void:
	var hazard: Area2D = Area2D.new()
	hazard.name = hazard_name
	hazard.position = position
	hazard.collision_layer = 2
	hazard.collision_mask = 1
	hazard.set_script(load("res://scripts/hazard.gd"))
	root.add_child(hazard)

	var visual: Polygon2D = Polygon2D.new()
	visual.name = "HazardVisual"
	visual.color = Color(0.9, 0.05, 0.05, 1.0)
	visual.polygon = PackedVector2Array([
		Vector2(-size.x / 2.0, size.y / 2.0),
		Vector2(-size.x / 3.0, -size.y / 2.0),
		Vector2(-size.x / 6.0, size.y / 2.0),
		Vector2(0, -size.y / 2.0),
		Vector2(size.x / 6.0, size.y / 2.0),
		Vector2(size.x / 3.0, -size.y / 2.0),
		Vector2(size.x / 2.0, size.y / 2.0)
	])
	hazard.add_child(visual)

	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = "CollisionShape2D"

	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	hazard.add_child(collision)


func _add_finish_gate(root: Node, position: Vector2) -> void:
	var gate: Area2D = Area2D.new()
	gate.name = "FinishGate"
	gate.position = position
	gate.collision_layer = 4
	gate.collision_mask = 1
	gate.set_script(load("res://scripts/finish_gate.gd"))
	root.add_child(gate)

	var pole: Polygon2D = Polygon2D.new()
	pole.name = "Pole"
	pole.color = Color(0.1, 0.1, 0.1, 1.0)
	pole.polygon = PackedVector2Array([
		Vector2(-4, -100),
		Vector2(4, -100),
		Vector2(4, 0),
		Vector2(-4, 0)
	])
	gate.add_child(pole)

	var flag: Polygon2D = Polygon2D.new()
	flag.name = "Flag"
	flag.color = Color(0.1, 0.8, 0.25, 1.0)
	flag.polygon = PackedVector2Array([
		Vector2(4, -100),
		Vector2(70, -75),
		Vector2(4, -50)
	])
	gate.add_child(flag)

	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	collision.position = Vector2(25, -50)

	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(80, 110)
	collision.shape = shape
	gate.add_child(collision)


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
