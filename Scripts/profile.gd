extends TextureButton
class_name Profile

@export var profile_file: CreatureProfile

func _ready() -> void:
	texture_normal = profile_file.profile_icon
	texture_hover = profile_file.selected_profile_icon

func _on_pressed() -> void:
	Globals._profile_pressed.emit(profile_file)
