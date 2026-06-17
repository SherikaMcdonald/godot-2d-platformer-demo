extends Area2D

signal collected(value: int)

@export var value: int = 10
@export var float_amplitude: float = 5.0
@export var float_speed: float = 3.0

var start_y: float = 0.0
var time_passed: float = 0.0
var collected_once: bool = false

func _ready() -> void:
	add_to_group("coins")
	start_y = global_position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	time_passed += delta
	global_position.y = start_y + sin(time_passed * float_speed) * float_amplitude
	rotation += delta * 2.0

func _on_body_entered(body: Node) -> void:
	if collected_once:
		return

	if body.name == "Player":
		collected_once = true
		collected.emit(value)
		var tween: Tween = create_tween()
		tween.tween_property(self, "scale", Vector2.ZERO, 0.15)
		tween.finished.connect(queue_free)