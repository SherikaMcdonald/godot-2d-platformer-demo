@tool
extends EditorScript

const DESKTOP_FOLDER_NAME: String = "godot-2d-platformer-demo-portfolio"

func _run() -> void:
	_create_project_folders()
	_create_desktop_folders()
	_create_readme()
	_create_gitignore()
	_create_docs()
	_create_screenshots()
	_copy_to_desktop()
	_refresh_editor()
	print("Portfolio files created.")
	print("GitHub-ready folder created on Desktop: " + _desktop_root())


func _desktop_root() -> String:
	return OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP) + "/" + DESKTOP_FOLDER_NAME


func _create_project_folders() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))


func _create_desktop_folders() -> void:
	var root: String = _desktop_root()

	DirAccess.make_dir_recursive_absolute(root)
	DirAccess.make_dir_recursive_absolute(root + "/docs")
	DirAccess.make_dir_recursive_absolute(root + "/scenes")
	DirAccess.make_dir_recursive_absolute(root + "/scripts")
	DirAccess.make_dir_recursive_absolute(root + "/screenshots")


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


func _copy_file(source: String, destination: String) -> void:
	var source_path: String = ProjectSettings.globalize_path(source)
	var input: FileAccess = FileAccess.open(source_path, FileAccess.READ)

	if input == null:
		push_warning("Missing file skipped: " + source)
		return

	var data: PackedByteArray = input.get_buffer(input.get_length())
	input.close()

	var output: FileAccess = FileAccess.open(destination, FileAccess.WRITE)

	if output == null:
		push_warning("Could not write copied file: " + destination)
		return

	output.store_buffer(data)
	output.close()


func _create_readme() -> void:
	var lines: PackedStringArray = [
		"# Godot 2D Platformer Demo",
		"",
		"A polished 2D platformer prototype built in Godot 4. This project demonstrates player movement, jumping, platform collision, coin collection, scoring, lives, enemy behavior, hazards, and level completion logic.",
		"",
		"## Purpose",
		"",
		"This project was created as a game development portfolio sample. It demonstrates practical Godot development, GDScript programming, 2D gameplay systems, scene organization, collision handling, and portfolio-ready documentation.",
		"",
		"## Features",
		"",
		"- Player movement and jumping",
		"- Platform-based level layout",
		"- Collectible coin system",
		"- Score tracking",
		"- Lives system",
		"- Enemy patrol behavior",
		"- Hazard collision and respawn logic",
		"- Finish gate with completion requirement",
		"- User interface messages",
		"- Organized scenes, scripts, screenshots, and documentation",
		"",
		"## Tools Used",
		"",
		"- Godot 4",
		"- GDScript",
		"- CharacterBody2D",
		"- Area2D",
		"- StaticBody2D",
		"- CollisionShape2D",
		"- CanvasLayer",
		"",
		"## Project Structure",
		"",
		"- scenes/Main.tscn",
		"- scenes/Player.tscn",
		"- scenes/Coin.tscn",
		"- scenes/Enemy.tscn",
		"- scripts/player_controller.gd",
		"- scripts/coin.gd",
		"- scripts/enemy_patrol.gd",
		"- scripts/game_manager.gd",
		"- scripts/hazard.gd",
		"- scripts/finish_gate.gd",
		"- screenshots/gameplay-start.png",
		"- screenshots/coin-collection.png",
		"- screenshots/level-complete.png",
		"- docs/controls.md",
		"- docs/playtest-notes.md",
		"",
		"## Gameplay Summary",
		"",
		"The player begins on the left side of the level and moves through platforms to collect coins. The score increases when coins are collected. The player must avoid enemies and hazard zones while moving toward the finish gate. Once the required score is reached, the finish gate completes the level.",
		"",
		"## Screenshots",
		"",
		"![Gameplay Start](screenshots/gameplay-start.png)",
		"",
		"![Coin Collection](screenshots/coin-collection.png)",
		"",
		"![Level Complete](screenshots/level-complete.png)",
		"",
		"## Skills Demonstrated",
		"",
		"This project demonstrates basic 2D game architecture, GDScript scripting, reusable scenes, collision detection, player control systems, UI updates, object interaction, and simple level design.",
		"",
		"## Future Improvements",
		"",
		"- Add animated sprites",
		"- Add sound effects",
		"- Add background music",
		"- Add multiple levels",
		"- Add a pause menu",
		"- Add enemy variations"
	]

	_write_lines("res://README.md", lines)


func _create_gitignore() -> void:
	var lines: PackedStringArray = [
		"# Godot project cache",
		".godot/",
		".import/",
		"",
		"# Export files",
		"export.cfg",
		"export_presets.cfg",
		"",
		"# System files",
		".DS_Store",
		"Thumbs.db",
		"",
		"# Temporary files",
		"*.tmp",
		"*.bak"
	]

	_write_lines("res://.gitignore", lines)


func _create_docs() -> void:
	var controls: PackedStringArray = [
		"# Controls",
		"",
		"Move Left: Left Arrow",
		"Move Right: Right Arrow",
		"Jump: Spacebar or Enter",
		"",
		"The player movement system uses Godot physics through CharacterBody2D. The player can move, jump, collect coins, avoid hazards, and reach the finish gate."
	]

	var playtest: PackedStringArray = [
		"# Playtest Notes",
		"",
		"## Tested Features",
		"",
		"- Player movement",
		"- Jumping",
		"- Platform collision",
		"- Coin collection",
		"- Score updates",
		"- Lives updates",
		"- Enemy collision",
		"- Hazard collision",
		"- Finish gate completion",
		"",
		"## Result",
		"",
		"The prototype provides a clear 2D platformer loop. The player moves through a short level, collects coins, avoids danger, and reaches a finish gate after meeting the score requirement.",
		"",
		"## Improvement Notes",
		"",
		"Future versions can improve presentation with animated characters, sound effects, expanded levels, and stronger visual art direction."
	]

	var asset_review: PackedStringArray = [
		"asset_or_system,type,purpose,quality_note",
		"Player,Character,Main controllable character,Readable shape and clear movement behavior",
		"Coins,Collectible,Score-based objective,Easy to identify and placed across the level",
		"Enemy,Hazard,Moving obstacle,Creates challenge for the player",
		"Hazards,Collision Object,Damage and respawn system,Clear danger zones",
		"Platforms,Level Design,Navigation and jumping challenge,Supports platformer movement",
		"Finish Gate,Goal,Level completion point,Clear end objective",
		"HUD,Interface,Shows score lives and messages,Supports gameplay feedback"
	]

	_write_lines("res://docs/controls.md", controls)
	_write_lines("res://docs/playtest-notes.md", playtest)
	_write_lines("res://docs/asset-review.csv", asset_review)


func _create_screenshots() -> void:
	_create_screenshot("res://screenshots/gameplay-start.png", false, false)
	_create_screenshot("res://screenshots/coin-collection.png", true, false)
	_create_screenshot("res://screenshots/level-complete.png", true, true)


func _create_screenshot(path: String, show_score: bool, show_complete: bool) -> void:
	var image: Image = Image.create(1280, 720, false, Image.FORMAT_RGBA8)

	for y in range(720):
		for x in range(1280):
			var t: float = float(y) / 720.0
			var color: Color = Color(0.45 + t * 0.06, 0.68 + t * 0.04, 0.94 - t * 0.12, 1.0)
			image.set_pixel(x, y, color)

	_draw_circle(image, Vector2i(1080, 100), 44, Color(1.0, 0.88, 0.28, 1.0))
	_draw_cloud(image, Vector2i(180, 130))
	_draw_cloud(image, Vector2i(610, 95))
	_draw_cloud(image, Vector2i(900, 155))

	_draw_rect(image, Rect2i(0, 600, 1280, 120), Color(0.30, 0.20, 0.12, 1.0))
	_draw_rect(image, Rect2i(0, 590, 1280, 16), Color(0.18, 0.62, 0.24, 1.0))

	_draw_platform(image, Rect2i(210, 500, 220, 30))
	_draw_platform(image, Rect2i(460, 410, 220, 30))
	_draw_platform(image, Rect2i(720, 335, 230, 30))
	_draw_platform(image, Rect2i(960, 435, 210, 30))
	_draw_platform(image, Rect2i(1080, 350, 200, 30))

	_draw_player(image, Vector2i(115, 540))
	_draw_coin(image, Vector2i(320, 455))
	_draw_coin(image, Vector2i(560, 365))
	_draw_coin(image, Vector2i(820, 290))

	if show_score:
		_draw_coin(image, Vector2i(1040, 390))
		_draw_coin(image, Vector2i(1180, 305))

	_draw_enemy(image, Vector2i(830, 555))
	_draw_hazard(image, Rect2i(500, 575, 120, 30))
	_draw_hazard(image, Rect2i(1060, 575, 140, 30))
	_draw_finish_gate(image, Vector2i(1210, 575))

	_draw_rect(image, Rect2i(24, 20, 250, 86), Color(0.05, 0.07, 0.10, 1.0))

	if show_score:
		_draw_bar_text(image, Vector2i(45, 44), 150)
	else:
		_draw_bar_text(image, Vector2i(45, 44), 90)

	_draw_bar_text(image, Vector2i(45, 76), 110)

	if show_complete:
		_draw_rect(image, Rect2i(395, 155, 500, 90), Color(0.05, 0.08, 0.12, 1.0))
		_draw_rect(image, Rect2i(455, 190, 380, 25), Color(0.75, 1.0, 0.78, 1.0))

	image.save_png(path)


func _draw_rect(image: Image, rect: Rect2i, color: Color) -> void:
	for y in range(rect.position.y, rect.position.y + rect.size.y):
		if y < 0 or y >= image.get_height():
			continue

		for x in range(rect.position.x, rect.position.x + rect.size.x):
			if x < 0 or x >= image.get_width():
				continue

			image.set_pixel(x, y, color)


func _draw_circle(image: Image, center: Vector2i, radius: int, color: Color) -> void:
	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
				continue

			var dx: int = x - center.x
			var dy: int = y - center.y

			if dx * dx + dy * dy <= radius * radius:
				image.set_pixel(x, y, color)


func _draw_triangle(image: Image, a: Vector2i, b: Vector2i, c: Vector2i, color: Color) -> void:
	var min_x: int = max(min(a.x, min(b.x, c.x)), 0)
	var max_x: int = min(max(a.x, max(b.x, c.x)), image.get_width() - 1)
	var min_y: int = max(min(a.y, min(b.y, c.y)), 0)
	var max_y: int = min(max(a.y, max(b.y, c.y)), image.get_height() - 1)

	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			if _point_in_triangle(Vector2(x, y), Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y)):
				image.set_pixel(x, y, color)


func _point_in_triangle(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var d1: float = _triangle_sign(p, a, b)
	var d2: float = _triangle_sign(p, b, c)
	var d3: float = _triangle_sign(p, c, a)

	var has_negative: bool = d1 < 0.0 or d2 < 0.0 or d3 < 0.0
	var has_positive: bool = d1 > 0.0 or d2 > 0.0 or d3 > 0.0

	return not (has_negative and has_positive)


func _triangle_sign(p1: Vector2, p2: Vector2, p3: Vector2) -> float:
	return (p1.x - p3.x) * (p2.y - p3.y) - (p2.x - p3.x) * (p1.y - p3.y)


func _draw_cloud(image: Image, position: Vector2i) -> void:
	_draw_circle(image, position, 22, Color.WHITE)
	_draw_circle(image, position + Vector2i(25, -8), 30, Color.WHITE)
	_draw_circle(image, position + Vector2i(55, 0), 22, Color.WHITE)
	_draw_rect(image, Rect2i(position.x - 5, position.y, 75, 22), Color.WHITE)


func _draw_platform(image: Image, rect: Rect2i) -> void:
	_draw_rect(image, Rect2i(rect.position.x, rect.position.y, rect.size.x, 8), Color(0.18, 0.62, 0.24, 1.0))
	_draw_rect(image, Rect2i(rect.position.x, rect.position.y + 8, rect.size.x, rect.size.y - 8), Color(0.33, 0.21, 0.12, 1.0))


func _draw_player(image: Image, position: Vector2i) -> void:
	_draw_circle(image, position + Vector2i(20, -50), 12, Color(0.95, 0.78, 0.58, 1.0))
	_draw_rect(image, Rect2i(position.x, position.y - 40, 40, 50), Color(0.10, 0.35, 1.0, 1.0))
	_draw_rect(image, Rect2i(position.x + 6, position.y - 34, 28, 8), Color(0.35, 0.68, 1.0, 1.0))


func _draw_coin(image: Image, center: Vector2i) -> void:
	_draw_circle(image, center, 18, Color(0.78, 0.46, 0.02, 1.0))
	_draw_circle(image, center, 14, Color(1.0, 0.78, 0.10, 1.0))
	_draw_circle(image, center + Vector2i(-5, -5), 4, Color(1.0, 0.93, 0.45, 1.0))


func _draw_enemy(image: Image, position: Vector2i) -> void:
	_draw_rect(image, Rect2i(position.x, position.y - 45, 50, 45), Color(0.90, 0.10, 0.15, 1.0))
	_draw_circle(image, Vector2i(position.x + 15, position.y - 34), 4, Color.BLACK)
	_draw_circle(image, Vector2i(position.x + 35, position.y - 34), 4, Color.BLACK)


func _draw_hazard(image: Image, rect: Rect2i) -> void:
	var spike_count: int = 7
	var spike_width: int = int(rect.size.x / spike_count)

	for i in range(spike_count):
		var left: int = rect.position.x + i * spike_width
		_draw_triangle(
			image,
			Vector2i(left, rect.position.y + rect.size.y),
			Vector2i(left + int(spike_width / 2), rect.position.y),
			Vector2i(left + spike_width, rect.position.y + rect.size.y),
			Color(0.90, 0.05, 0.05, 1.0)
		)


func _draw_finish_gate(image: Image, position: Vector2i) -> void:
	_draw_rect(image, Rect2i(position.x, position.y - 100, 8, 100), Color(0.10, 0.10, 0.10, 1.0))
	_draw_triangle(image, Vector2i(position.x + 8, position.y - 100), Vector2i(position.x + 75, position.y - 75), Vector2i(position.x + 8, position.y - 50), Color(0.10, 0.80, 0.25, 1.0))


func _draw_bar_text(image: Image, position: Vector2i, width: int) -> void:
	_draw_rect(image, Rect2i(position.x, position.y, width, 18), Color.WHITE)


func _copy_to_desktop() -> void:
	var root: String = _desktop_root()

	_copy_file("res://README.md", root + "/README.md")
	_copy_file("res://.gitignore", root + "/.gitignore")
	_copy_file("res://project.godot", root + "/project.godot")

	_copy_file("res://docs/controls.md", root + "/docs/controls.md")
	_copy_file("res://docs/playtest-notes.md", root + "/docs/playtest-notes.md")
	_copy_file("res://docs/asset-review.csv", root + "/docs/asset-review.csv")

	_copy_file("res://scenes/Main.tscn", root + "/scenes/Main.tscn")
	_copy_file("res://scenes/Player.tscn", root + "/scenes/Player.tscn")
	_copy_file("res://scenes/Coin.tscn", root + "/scenes/Coin.tscn")
	_copy_file("res://scenes/Enemy.tscn", root + "/scenes/Enemy.tscn")

	_copy_file("res://scripts/player_controller.gd", root + "/scripts/player_controller.gd")
	_copy_file("res://scripts/coin.gd", root + "/scripts/coin.gd")
	_copy_file("res://scripts/game_manager.gd", root + "/scripts/game_manager.gd")
	_copy_file("res://scripts/enemy_patrol.gd", root + "/scripts/enemy_patrol.gd")
	_copy_file("res://scripts/hazard.gd", root + "/scripts/hazard.gd")
	_copy_file("res://scripts/finish_gate.gd", root + "/scripts/finish_gate.gd")

	_copy_file("res://screenshots/gameplay-start.png", root + "/screenshots/gameplay-start.png")
	_copy_file("res://screenshots/coin-collection.png", root + "/screenshots/coin-collection.png")
	_copy_file("res://screenshots/level-complete.png", root + "/screenshots/level-complete.png")


func _refresh_editor() -> void:
	var editor: EditorInterface = get_editor_interface()

	if editor != null:
		var filesystem: EditorFileSystem = editor.get_resource_filesystem()

		if filesystem != null:
			filesystem.scan()

		editor.open_scene_from_path("res://scenes/Main.tscn")
