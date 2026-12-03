extends Control
class_name ScanMenu

@onready var image_profile = %Image
@onready var normal_name = %Name
@onready var scientific_name = %SName
@onready var type = %Type
@onready var psize = %Size
@onready var depth = %Depth
@onready var habitat = %Habitat
@onready var diet = %Diet
@onready var range = %Range
@onready var fun_facts = %FunFacts
@onready var image_credit = %ImageCredit
@onready var fun_fact_label = %FunFactLabel
@onready var info_control = %Assets
@onready var no_data_found_screen = $DataNotFound
@onready var rarity_display = %Rarity

@export var profile_scene: PackedScene
@export var grid: GridContainer
@export var anim_player: AnimationPlayer
@export var PlayerBody: Player

const SCROLLSIZEMIN: float = 650

func _ready() -> void:
	info_control.visible = false
	Globals._creature_scanned.connect(creature_scanned)
	Globals._profile_pressed.connect(show_profile_facts)

func _process(delta: float) -> void:
	if Globals.FoundFish.is_empty():
		no_data_found_screen.visible = true
	else:
		no_data_found_screen.visible = false
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("GUI") and !PlayerBody.animating:
		info_control.visible = false
		if !visible:
			anim_player.stop()
			anim_player.play("open")
			visible = true
		else:
			anim_player.stop()
			anim_player.play("close")
			await anim_player.animation_finished
			visible = false


# Adds an icon to the GUI when an undiscovered fish is scanned
func creature_scanned(Profile: CreatureProfile):
	generate_icon(Profile)
	Globals.FoundFish.append(Profile)

# Creates an icon for a fish
func generate_icon(Profile: CreatureProfile):
	var icon = profile_scene.instantiate()
	icon.profile_file = Profile
	grid.add_child(icon)

# Displays the fishes facts
func show_profile_facts(Profile: CreatureProfile):
	info_control.visible = true
	
	image_profile.texture = Profile.real_image
	normal_name.text = Profile.name
	scientific_name.text = Profile.scientific_name
	type.text = Profile.animal_type
	psize.text = Profile.size
	depth.text = Profile.depth
	habitat.text = Profile.habitat
	diet.text = Profile.diet
	range.text = Profile.range
	fun_facts.text = Profile.fun_facts
	image_credit.text = Profile.image_credit
	rarity_display.texture = Profile.rarity_image
	
	if fun_facts.text == "":
		fun_fact_label.text = ""
	else:
		fun_fact_label.text = "FUN FACTS"
	fix_scroll_size(info_control)

# Changes the y scale of the node depending on how long the fun facts are
func fix_scroll_size(ControlNode: Control):
	info_control.custom_minimum_size.y = SCROLLSIZEMIN + fun_facts.get_content_height()
	
