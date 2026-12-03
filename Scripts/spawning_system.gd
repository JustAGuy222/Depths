extends Node2D

const OCEANLAYER: int = 4
const PLAINSLAYER: int = 1
const BEDSLAYER: int = 3
const SPRINGSLAYER: int = 2

const OCEANCAP: int = 50
const PLAINSCAP: int = 8
const BEDSCAP: int = 10
const SPRINGSCAP: int = 5

var OceanPopulation: int = 0
var PlainsPopulation: int = 0
var BedsPopulation: int = 0
var SpringsPopulation: int = 0

#-------------------------------Export Variables--------------------------------
@export_group("Open Ocean")
@export var OceanPolygon: NavigationRegion2D
@export var OceanCreatures: Array[Creature]
@export_subgroup("Coordinates")
@export var OceanMaxX: float
@export var OceanMaxY: float
@export var OceanMinX: float
@export var OceanMinY: float

@export_group("Abyssal Plains")
@export var PlainsPolygon: NavigationRegion2D
@export var PlainsCreatures: Array[Creature]
@export_subgroup("Coordinates")
@export var PlainsMaxX: float
@export var PlainsMaxY: float
@export var PlainsMinX: float
@export var PlainsMinY: float

@export_group("Biogenic Beds")
@export var BedsPolygon: NavigationRegion2D
@export var BedsCreatures: Array[Creature]
@export_subgroup("Coordinates")
@export var BedsMaxX: float
@export var BedsMaxY: float
@export var BedsMinX: float
@export var BedsMinY: float

@export_group("Hydrothermal Springs")
@export var SpringsPolygon: NavigationRegion2D
@export var SpringsCreatures: Array[Creature]
@export_subgroup("Coordinates")
@export var SpringsMaxX: float
@export var SpringsMaxY: float
@export var SpringsMinX: float
@export var SpringsMinY: float

#--------------------------------General Updates-------------------------------

var OpenOceanSpawnRates: Dictionary
var AbyssalPlainsSpawnRates: Dictionary
var BiogenicBedsSpawnRates: Dictionary
var SpringsSpawnRates: Dictionary

func _ready() -> void:
	Globals._creature_despawns.connect(creature_despawned)
	
	OpenOceanSpawnRates = generate_spawn_list(OceanCreatures)
	AbyssalPlainsSpawnRates = generate_spawn_list(PlainsCreatures)
	BiogenicBedsSpawnRates = generate_spawn_list(BedsCreatures)
	SpringsSpawnRates = generate_spawn_list(SpringsCreatures)

func _process(delta: float) -> void:
	check_spawns()

# Generates a dictionary based on the spawn rates of all the creatures in a biome
func generate_spawn_list(CreatureList: Array) -> Dictionary:
	var dict: Dictionary
	var current_index := 0
	
	for i in CreatureList.size():
		for r in CreatureList[i].spawn_weight:
			dict[current_index] = CreatureList[i]
			current_index += 1
	return dict
	
# -------------------------Creature Spawning System-----------------------------

# Populates the biomes if their populations are lower than their caps
func check_spawns():
	if OceanPopulation < OCEANCAP and !OceanCreatures.is_empty():
		var random_fish = rand_fish(OpenOceanSpawnRates)
		var random_coordinate := find_random_spawn_coordinate("Open Ocean", OceanMaxX, OceanMaxY, OceanMinX, OceanMinY, random_fish)
		spawn_creature(random_fish, "Open Ocean", random_coordinate)
		OceanPopulation += 1
		
	if PlainsPopulation < PLAINSCAP and !PlainsCreatures.is_empty():
		var random_fish = rand_fish(AbyssalPlainsSpawnRates)
		var random_coordinate := find_random_spawn_coordinate("Abyssal Plains", PlainsMaxX, PlainsMaxY, PlainsMinX, PlainsMinY, random_fish)
		spawn_creature(random_fish, "Abyssal Plains", random_coordinate)
		PlainsPopulation += 1
		
	if BedsPopulation < BEDSCAP and !BedsCreatures.is_empty():
		var random_fish = rand_fish(BiogenicBedsSpawnRates)
		var random_coordinate := find_random_spawn_coordinate("Biogenic Beds", BedsMaxX, BedsMaxY, BedsMinX, BedsMinY, random_fish)
		spawn_creature(random_fish, "Biogenic Beds", random_coordinate)
		BedsPopulation += 1
		
	if SpringsPopulation < SPRINGSCAP and !SpringsCreatures.is_empty():
		var random_fish = rand_fish(SpringsSpawnRates)
		var random_coordinate := find_random_spawn_coordinate("Hydro Springs", SpringsMaxX, SpringsMaxY, SpringsMinX, SpringsMinY, random_fish)
		spawn_creature(random_fish, "Hydro Springs", random_coordinate)
		SpringsPopulation += 1
		
# Checks if a creature despawns and adjusts the populations accordingly 
func creature_despawned(biome: int):
	if biome == OCEANLAYER:
		OceanPopulation -= 1
	elif biome == PLAINSLAYER:
		PlainsPopulation -= 1
	elif biome == BEDSLAYER:
		BedsPopulation -= 1
	elif biome == SPRINGSLAYER:
		SpringsPopulation -= 1

# ------------------------Creature Initiating System----------------------------

# Generates a random coordinate for the creature
func find_random_spawn_coordinate(Biome: String, MaxX: float, MaxY: float, MinX: float, MinY: float, Fish: Creature) -> Vector2:
	var biome_polygon = find_vector2array_from_navregion(find_biome_polygon(Biome))
		
	var camera = get_canvas_transform().affine_inverse() * get_viewport_rect()
	var camera_rect = camera.grow(8)
	var randX := randf_range(MinX, MaxX)
	var randY := randf_range(MinY, MaxY)
	var random_coor := Vector2(randX, randY)
	var fish_hitbox_rect: Rect2 = Rect2(random_coor - (Fish.hitbox_size / 2.0), Fish.hitbox_size)

	while !Geometry2D.is_point_in_polygon(random_coor, biome_polygon) or camera_rect.has_point(random_coor) or fish_hitbox_rect.intersects(camera_rect):
		randX = randf_range(MinX, MaxX)
		randY = randf_range(MinY, MaxY)
		random_coor = Vector2(randX, randY)
		fish_hitbox_rect = Rect2(random_coor - (Fish.hitbox_size / 2.0), Fish.hitbox_size)
	

	return random_coor


# Generates a PackedVector2Array from a NavigationReigon
# Used for checking if a point is within the biome reigon
func find_vector2array_from_navregion(NavRegion: NavigationRegion2D) -> PackedVector2Array:
	var nav_poly = NavRegion.navigation_polygon
	var global_vertices = PackedVector2Array()

	var local_outline = nav_poly.get_outline(0) 
	for vertex in local_outline:
		global_vertices.append(NavRegion.global_transform * vertex)
	
	return global_vertices

# Finds the biome polygon based on a string
func find_biome_polygon(Biome: String) -> NavigationRegion2D:
	if Biome == "Open Ocean":
		return OceanPolygon
	elif Biome == "Abyssal Plains":
		return PlainsPolygon
	elif Biome == "Biogenic Beds":
		return BedsPolygon
	elif Biome == "Hydro Springs":
		return SpringsPolygon
	else:
		return OceanPolygon

# Finds a random fish from a list
func rand_fish(FishList: Dictionary) -> Creature:
	var random_num = randi_range(0, FishList.size() - 1)
	var random_fish: Creature = FishList[random_num]
	return random_fish
	
# Spawns a creature
func spawn_creature(random_fish: Creature, Biome: String, Coordinates: Vector2):
	var CreatureScene = random_fish.scene
	if CreatureScene == load("res://Scenes/Fish.tscn"):
		create_fish(random_fish, Biome, Coordinates, CreatureScene)
	
func create_fish(random_fish: Creature, Biome: String, Coordinates: Vector2, CreatureScene: PackedScene):
	var fish_instance = CreatureScene.instantiate()
	
	if Biome == "Open Ocean":
		fish_instance.navLayer = OCEANLAYER
		fish_instance.MaxPathfindingX = OceanMaxX
		fish_instance.MaxPathfindingY = OceanMaxY
		fish_instance.MinPathfindingX = OceanMinX
		fish_instance.MinPathfindingY = OceanMinY
	elif Biome == "Abyssal Plains":
		fish_instance.navLayer = PLAINSLAYER
		fish_instance.MaxPathfindingX = PlainsMaxX
		fish_instance.MaxPathfindingY = PlainsMaxY
		fish_instance.MinPathfindingX = PlainsMinX
		fish_instance.MinPathfindingY = PlainsMinY
	elif Biome == "Biogenic Beds":
		fish_instance.navLayer = BEDSLAYER
		fish_instance.MaxPathfindingX = BedsMaxX
		fish_instance.MaxPathfindingY = BedsMaxY
		fish_instance.MinPathfindingX = BedsMinX
		fish_instance.MinPathfindingY = BedsMinY
	elif Biome == "Hydro Springs":
		fish_instance.navLayer = SPRINGSLAYER
		fish_instance.MaxPathfindingX = SpringsMaxX
		fish_instance.MaxPathfindingY = SpringsMaxY
		fish_instance.MinPathfindingX = SpringsMinX
		fish_instance.MinPathfindingY = SpringsMinY

	fish_instance.speed = random_fish.speed
	fish_instance.Rotate = random_fish.RotateWhenMoving
	fish_instance.despawn_time = random_fish.despawn_timer
	fish_instance.terminate_time = random_fish.movement_terminate_timer
	fish_instance.stop_time = random_fish.stop_timer
	fish_instance.stop_oddity = random_fish.stop_oddity
	fish_instance.propel_delay = random_fish.propel_delay
	fish_instance.fish_profile = random_fish.profile
	fish_instance.movement = random_fish.fish_movement
	add_child(fish_instance)
	
	if fish_instance.Sprite:
		fish_instance.Sprite.sprite_frames = random_fish.sprite
	if random_fish.emmisive_sprite and fish_instance.EmmisiveSprite:
		fish_instance.EmmisiveSprite.sprite_frames = random_fish.emmisive_sprite
	if fish_instance.Hitbox.shape:
		fish_instance.Hitbox.shape = fish_instance.Hitbox.shape.duplicate()
		fish_instance.Hitbox.shape.extents = Vector2(random_fish.hitbox_size)
	fish_instance.position = Vector2(Coordinates)
