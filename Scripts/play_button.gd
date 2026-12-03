extends TextureButton

@onready var transition_timer = $"../../TransitionTime"
@export var transition_scene: PackedScene

func _on_pressed() -> void:
	var transition = transition_scene.instantiate()
	add_child(transition)
	transition.global_position = Vector2(0,0)
	transition.get_child(0).play("in")
	transition_timer.start()
	
func _on_transition_time_timeout() -> void:
	get_tree().change_scene_to_file("res://main.tscn")
