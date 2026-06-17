extends Node

@onready var score_label: Label = get_parent().get_node("CanvasLayer/ScoreLabel")
@onready var lives_label: Label = get_parent().get_node("CanvasLayer/LivesLabel")
@onready var message_label: Label = get_parent().get_node("CanvasLayer/MessageLabel")
@onready var player: CharacterBody2D = get_parent().get_node("Player")

var score: int = 0
var lives: int = 3
var total_score_needed: int = 50
var level_complete: bool = false

func _ready() -> void:
	add_to_group("game_manager")
	await get_tree().process_frame
	_connect_coins()
	_connect_player()
	_update_hud()
	message_label.text = "Collect all coins"

func _connect_coins() -> void:
	var coins: Array = get_tree().get_nodes_in_group("coins")
	for coin_node in coins:
		var coin: Node = coin_node
		if coin.has_signal("collected"):
			coin.collected.connect(_on_coin_collected)

func _connect_player() -> void:
	if player.has_signal("player_damaged"):
		player.player_damaged.connect(_on_player_damaged)

func _on_coin_collected(value: int) -> void:
	if level_complete:
		return
	score += value
	_update_hud()
	if score >= total_score_needed:
		message_label.text = "All coins collected. Reach the gate!"
	else:
		message_label.text = "Keep collecting coins"

func _on_player_damaged() -> void:
	if level_complete:
		return
	lives = max(lives - 1, 0)
	_update_hud()
	if lives <= 0:
		lives = 3
		score = max(score - 20, 0)
		message_label.text = "Lives restored. Try again."
		_update_hud()
	else:
		message_label.text = "Avoid enemies and hazards"

func complete_level() -> void:
	if level_complete:
		return
	level_complete = true
	message_label.text = "Level Complete!"
	_update_hud()

func _update_hud() -> void:
	score_label.text = "Score: " + str(score)
	lives_label.text = "Lives: " + str(lives)