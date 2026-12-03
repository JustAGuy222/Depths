extends Node2D

@export var transition: Node2D
@export var popup_scene: PackedScene
@export var canvas_layer: CanvasLayer

var spawned_popups: Array[popup]

func _ready() -> void:
	Globals._creature_scanned.connect(_spawn_popup)
	Globals._popup_dissapear.connect(reposition_popups)
	
	transition.visible = true
	transition.get_child(0).play("out")

func _process(delta: float) -> void:
	if Input.is_action_pressed("debug_give_all_creatures") and !OS.has_feature("public_version"):
		var dir = DirAccess.open("res://Creatures/Profiles/")
		for profile in dir.get_files():
			var root_of_profile = load("res://Creatures/Profiles/" + profile)
			if !Globals.FoundFish.has(root_of_profile):
				Globals._creature_scanned.emit(root_of_profile)

func find_popups_on_screen():
	var visible_popups: int = 0
	for child in canvas_layer.get_children():
		if child is popup:
			if !child.animation_player.current_animation == "dissapear":
				visible_popups += 1
	return visible_popups
	
func _spawn_popup(Profile: CreatureProfile):
	var popup = popup_scene.instantiate()
	popup.scale = Vector2(0.2, 0.2)
	popup.position = Vector2(-7.5, find_popups_on_screen() * 20 + 7)
	popup.spawn_index = find_popups_on_screen()
	popup.creature_name.text = "[b]" + Profile.name + "[/b]" + "[p]" + "Discovered!"
	popup.creature_image.texture = Profile.profile_icon
	canvas_layer.add_child(popup)
	spawned_popups.append(popup)

func reposition_popups(popup_instance: popup):
	var remaining_popup_indexes: Array[int]
	spawned_popups.erase(popup_instance)
	if !spawned_popups.is_empty():
		for popup in spawned_popups:
			if !popup.animation_player.current_animation == "dissapear":
				remaining_popup_indexes.append(popup.spawn_index)
		for popup in spawned_popups:
			if !popup.animation_player.current_animation == "dissapear":
				var tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
				tween.tween_property(popup, "position", Vector2(-7.5, (popup.spawn_index - remaining_popup_indexes.min()) * 20 + 7), 0.3)
				popup.spawn_index -= remaining_popup_indexes.min()
