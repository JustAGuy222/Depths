extends Node2D

func _ready() -> void:
	if !Globals.is_on_mobile:
		rotation_degrees = 0

func _process(delta: float) -> void:
	if !Globals.is_on_mobile:
		look_at(get_global_mouse_position())
