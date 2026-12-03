extends Label

var total_profiles: int

func _ready() -> void:
	Globals._creature_scanned.connect(update_text)
	var dir = DirAccess.open("res://Creatures/Profiles/")
	for file in dir.get_files():
		total_profiles += 1
	print(total_profiles)
		
func update_text(Profile: CreatureProfile):
	text = str(Globals.FoundFish.size() + 1) + "/" + str(total_profiles)
