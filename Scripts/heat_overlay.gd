extends Sprite2D

@export var Player: CharacterBody2D

func _ready() -> void:
	visible = true

func _process(delta: float) -> void:
	self_modulate.a = Player.heat_timer/700
