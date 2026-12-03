extends Resource
class_name CreatureProfile

@export var name: String
@export var scientific_name: String
@export var rarity_image: CompressedTexture2D
@export var profile_icon: CompressedTexture2D
@export var selected_profile_icon: CompressedTexture2D
@export var real_image: CompressedTexture2D
@export var image_credit: String

@export_group("Bio")
@export var animal_type: String
@export var size: String
@export var depth: String
@export var habitat: String
@export var diet: String
@export var range: String
@export_multiline var fun_facts: String
