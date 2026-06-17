extends CharacterBody2D

signal player_damaged

@export var speed: float = 260.0
@export var jump_velocity: float = -450.0
@export var gravity: float = 1100.0

var spawn_position: Vector2
var is_respawning: bool = false

func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var direction: float = Input.get_axis("ui_left", "ui_right")

	if direction != 0.0:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()

func damage_and_respawn() -> void:
	if is_respawning:
		return

	is_respawning = true
	player_damaged.emit()
	velocity = Vector2.ZERO
	await get_tree().create_timer(0.35).timeout
	global_position = spawn_position
	velocity = Vector2.ZERO
	is_respawning = false