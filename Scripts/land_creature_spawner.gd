extends Node2D

# ---------------------------VARIABLE DECLARATION-------------------------------

@export var Custom_ID: int
@export var spawn_list: Array[Creature]
@export var spawn_cap: int

var SpawnRates: Dictionary
var population: int

# -----------------------------GENERAL UPDATES---------------------------------

func _ready() -> void:
	Globals._crustacean_despawns.connect(on_crustacean_despawned)
	SpawnRates = generate_spawn_list(spawn_list)
	
func _process(delta: float) -> void:
	manage_spawning()

# Generates a spawn list acounting for the spawn rates based on the list of creatures
func generate_spawn_list(CreatureList: Array) -> Dictionary:
	var dict: Dictionary
	var current_index := 0
	
	for i in CreatureList.size():
		for r in CreatureList[i].spawn_weight:
			dict[current_index] = CreatureList[i]
			current_index += 1
	return dict

# ----------------------------SPAWN MANAGEMENT---------------------------------

# Decreases the population variable when a creature despawns
func on_crustacean_despawned(ID: int):
	if ID == Custom_ID:
		population -= 1

# Manages spawning the creatures
func manage_spawning():
	if population < spawn_cap:
		var chosen_creature = rand_creature(SpawnRates)
		if !is_hitbox_on_camera(chosen_creature):
			spawn_creature(chosen_creature)
			population += 1

# Checks if a creatures hitbox is visible to the camera.
func is_hitbox_on_camera(creature: Creature) -> bool:
	var hitbox_rect = creature.crustacean_hitbox
	var local_target: Vector2 = Vector2(0, hitbox_rect.size.y)
	var global_target = to_global(local_target)
	var transform := get_canvas_transform().affine_inverse()
	var viewport_rect := get_viewport_rect()
	var camera_top_left := transform * viewport_rect.position
	var camera_size := viewport_rect.size * transform.get_scale()
	var camera_rect := Rect2(camera_top_left, camera_size).grow(10)
	var creature_hitbox_rect: Rect2 = Rect2(global_target - (creature.hitbox_size / 2.0), creature.hitbox_size)
	
	return creature_hitbox_rect.intersects(camera_rect)



# Finds a random creature from the spawn list
func rand_creature(FishList: Dictionary) -> Creature:
	var random_num = randi_range(0, FishList.size() - 1)
	var random_fish: Creature = FishList[random_num]
	return random_fish
	
# Spawns a creature
func spawn_creature(creature: Creature):
	var creature_scene = creature.scene
	generate_creature(creature, creature_scene)

# Generates a creature and all its various properties
func generate_creature(creature: Creature, scene: PackedScene):
	var creature_instance = scene.instantiate()
	
	creature_instance.stop_time = creature.stop_timer
	creature_instance.despawn_time = creature.despawn_timer
	creature_instance.spawn_id = Custom_ID
	creature_instance.min_movement_distance = creature.min_movement_distance
	creature_instance.max_movement_distance = creature.max_movement_distance
	creature_instance.speed = creature.speed
	creature_instance.profile = creature.profile
	
	add_child(creature_instance)
	
	if creature_instance.Hitbox.shape:
		var hitbox_rect = creature.crustacean_hitbox
		creature_instance.Hitbox.shape = creature_instance.Hitbox.shape.duplicate()
		if creature_instance.Hitbox.shape is RectangleShape2D:
			creature_instance.Hitbox.shape.size = hitbox_rect.size
		creature_instance.Hitbox.position = hitbox_rect.position + (hitbox_rect.size / 2)
		
		creature_instance.position = Vector2(0, 0 + hitbox_rect.size.y)
	
	if creature_instance.ScanBox.shape:
		creature_instance.ScanBox.shape = creature_instance.ScanBox.shape.duplicate()
		creature_instance.ScanBox.shape.extents = Vector2(creature.hitbox_size)
	if creature_instance.sprites:
		creature_instance.sprites.sprite_frames = creature.sprite
	if creature.emmisive_sprite and creature_instance.EmmisiveSprite:
		creature_instance.EmmisiveSprite.sprite_frames = creature.emmisive_sprite
