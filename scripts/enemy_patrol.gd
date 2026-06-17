extends CharacterBody2D

@export var speed: float = 90.0
@export var gravity: float = 1100.0
@export var left_limit: float = 700.0
@export var right_limit: float = 1050.0

var direction: int = 1

func _ready() -> void:
	$DamageArea.body_entered.connect(_on_damage_area_body_entered)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	velocity.x = speed * direction
	move_and_slide()

	if global_position.x >= right_limit:
		direction = -1
	elif global_position.x <= left_limit:
		direction = 1

func _on_damage_area_body_entered(body: Node) -> void:
	if body.has_method("damage_and_respawn"):
		body.damage_and_respawn()