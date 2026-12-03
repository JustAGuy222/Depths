extends Control

@export var hearts: Array[TextureRect]

var last_damaged_heart: int = 0

func _on_player__player_damaged() -> void:
	if last_damaged_heart < 3:
		hearts[last_damaged_heart].texture = load("res://Assets/UI/BrokenHearts.png")
		last_damaged_heart += 1
