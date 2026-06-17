extends Area2D

@export var required_score: int = 50

var finished: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if finished:
		return

	if not body.is_in_group("player"):
		return

	var manager: Node = get_tree().get_first_node_in_group("game_manager")

	if manager == null:
		return

	if manager.score >= required_score:
		finished = true
		manager.complete_level()
	else:
		manager.message_label.text = "Collect all coins first."