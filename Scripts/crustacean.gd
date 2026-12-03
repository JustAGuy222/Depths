extends CharacterBody2D

@onready var MovementTimerObject = $Timers/Movement
@onready var Hitbox = $CollisionShape2D
@onready var ScanBox = $ScanBody/CollisionShape2D
@onready var ScanBod = $ScanBody
@onready var DespawnTimerObject = $Timers/DespawnTimer
@onready var StopTimerObject = $Timers/StopTimer
@onready var sprites = $AnimatedSprite2D
@onready var EmmisiveSprites = $AnimatedSprite2D/EmmisiveSprite

var profile: CreatureProfile
var speed: int
var spawn_id: int
var direction: int
var is_on_camera: bool = false
var moving: bool = false
var moving_animation: bool = false
var min_movement_distance: int
var max_movement_distance: int
var hitbox_size: Vector2
var hitbox_rect: Rect2
var camera_rect: Rect2
var camera_rect_extended: Rect2

var despawn_time: float
var movement_time: float
var stop_time: float

func _ready() -> void:
	ScanBod.profile = profile
	DespawnTimerObject.wait_time = despawn_time
	DespawnTimerObject.start()
	initiate_movement()

func _physics_process(delta: float) -> void:
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	if moving:
		if is_on_wall():
			bounce_off_wall()
		position.x += direction * speed * delta
	else:
		position.x = 0
	move_and_slide()
	
	if moving_animation:
		sprites.play("Walking")
		if !EmmisiveSprites.sprite_frames.get_animation_names().is_empty():
			EmmisiveSprites.play("Walking")
	else:
		sprites.play("default")
		if !EmmisiveSprites.sprite_frames.get_animation_names().is_empty():
			EmmisiveSprites.play("default")
	
func _process(delta: float) -> void:
	var transform := get_canvas_transform().affine_inverse()
	var viewport_rect := get_viewport_rect()
	var camera_top_left := transform * viewport_rect.position
	var camera_size := viewport_rect.size * transform.get_scale()
	camera_rect = Rect2(camera_top_left, camera_size)
	camera_rect_extended = camera_rect.grow(8)
	hitbox_rect = Rect2(global_position - (hitbox_size / 2.0), hitbox_size)

	if is_on_camera == false:
		if hitbox_rect.intersects(camera_rect_extended):
			is_on_camera = true
			DespawnTimerObject.stop()
			DespawnTimerObject.wait_time = despawn_time
	else:
		if !hitbox_rect.intersects(camera_rect_extended):
			is_on_camera = false
			DespawnTimerObject.start()

# Makes the creature start moving in a random direction for a random amount of time
func initiate_movement():
	var movement_distance = randf_range(min_movement_distance, max_movement_distance)
	var choose_direction = randi_range(0, 1)
	movement_time = movement_distance
	if choose_direction == 0:
		sprites.flip_h = true
		direction = -1
	else:
		sprites.flip_h = false
		direction = 1
	MovementTimerObject.wait_time = movement_time
	MovementTimerObject.start()
	moving = true
	moving_animation = true

# Finds when the movement stops, and starts the movement delay
func _on_movement_timeout() -> void:
	MovementTimerObject.stop()
	
	moving_animation = false
	direction = 0
	StopTimerObject.wait_time = randf_range(stop_time - 1, stop_time + 1)
	StopTimerObject.start()

# Initiates the movement when the movement delay ends
func _on_stop_timer_timeout() -> void:
	initiate_movement()

# Despawns the creature
func _on_despawn_timer_timeout() -> void:
	queue_free()
	Globals._crustacean_despawns.emit(spawn_id)

# Turns the creature around when it hits a wall
func bounce_off_wall():
	if direction == -1:
		sprites.flip_h = true
		EmmisiveSprites.flip_h = true
		direction = 1
	elif direction == 1:
		sprites.flip_h = false
		EmmisiveSprites.flip_h = false
		direction = -1
