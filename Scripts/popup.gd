extends Node2D
class_name popup

@export var creature_image: TextureRect
@export var creature_name: RichTextLabel
@export var animation_player: AnimationPlayer

var broadcasted_despawn_signal: bool = false
var spawn_index: int

func _ready() -> void:
	animation_player.play("appear")
	await get_tree().create_timer(2.5).timeout
	animation_player.play("dissapear")
	await animation_player.animation_finished
	Globals._popup_dissapear.emit(self)
	queue_free()
