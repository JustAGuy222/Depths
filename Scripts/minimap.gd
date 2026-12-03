extends SubViewportContainer

@onready var camera = $SubViewport/Camera2D
@export var player_instance: CharacterBody2D

func _physics_process(delta: float) -> void:
	camera.position = player_instance.position
