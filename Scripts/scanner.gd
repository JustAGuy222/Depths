extends Area2D
class_name scanner

@export var Light: PointLight2D

func _ready() -> void:
	if !Globals.is_on_mobile:
		rotation_degrees = 0

func _process(delta: float) -> void:
	if !Globals.is_on_mobile:
		look_at(get_global_mouse_position())
	
	if Input.is_action_just_pressed("Scan"):
		Light.energy = 10
		scan()
	else:
		Light.energy = 1
		
func scan():
	var bodies = get_overlapping_areas()
	for body in bodies:
		if ScanBody:
			body.scanned()
