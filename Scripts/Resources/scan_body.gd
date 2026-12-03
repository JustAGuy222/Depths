extends Area2D
class_name ScanBody

@export var profile: CreatureProfile

func scanned():
	if !Globals.FoundFish.has(profile):
		Globals._creature_scanned.emit(profile)
