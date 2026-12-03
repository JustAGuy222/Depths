extends Control


func _ready() -> void:
	if !Globals.is_on_mobile:
		queue_free()
