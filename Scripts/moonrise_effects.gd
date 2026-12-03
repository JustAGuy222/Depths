extends Sprite2D

@export var intensity: float = 1
var default_position: Vector2

func _ready() -> void:
	default_position = global_position

func _process(delta: float) -> void:
	var mouse_pos = get_global_mouse_position()
	var screen_center = get_viewport_rect().size/2
	
	var offset = (mouse_pos - global_position).normalized() * intensity
	
	position = position.lerp(default_position + offset, 10.0 * delta)
