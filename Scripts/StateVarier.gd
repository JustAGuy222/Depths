extends Node2D

@export var MaxImages: int
@export var Sprite: Sprite2D

func _ready() -> void:
	Sprite.frame = find_random_frame()
	
func find_random_frame() -> int:
	var frame = randi_range(0, MaxImages)
	return frame
