extends CharacterBody2D

const DRAG: float = 2
const ROTATION_SPEED: float = 1
const ACCEL = 2.0
const DEACCEL = 0.5

@onready var NavAgent := $NavigationAgent2D as NavigationAgent2D
@onready var Sprite := $Sprite as AnimatedSprite2D
@onready var EmmisiveSprite := $Sprite/Emmisive as AnimatedSprite2D
@onready var Hitbox := $ScanBody/CollisionShape2D
@onready var DespawnTimer := $Timers/DespawnTimer
@onready var TerminationTimer := $Timers/PathfindingTerminateTimer
@onready var StopTimer := $Timers/StopTimer
@onready var PropelTimer := $Timers/PropelDelay
@onready var ScanBody := $ScanBody

var movement: int
var speed: float
var despawn_time: float
var terminate_time: float
var stop_time: float
var stop_oddity: int
var propel_delay: float
var navLayer: int
var Rotate: bool
var MaxPathfindingX: float
var MaxPathfindingY: float
var MinPathfindingX: float
var MinPathfindingY: float
var fish_profile: CreatureProfile

var hitbox_size: Vector2
var camera_rect: Rect2
var camera_rect_extended: Rect2
var fish_hitbox_rect: Rect2
var is_on_camera: bool = false
var stopped: bool = false
var propelling: bool = true

func _ready() -> void:
	NavAgent.set_navigation_layer_value(navLayer, true)
	hitbox_size = Vector2(Hitbox.shape.extents)
	NavAgent.target_position = find_random_point(MaxPathfindingX, MaxPathfindingY)
	
	DespawnTimer.wait_time = despawn_time
	DespawnTimer.start()
	TerminationTimer.wait_time = randf_range(terminate_time, terminate_time + 5)
	TerminationTimer.start()
	ScanBody.profile = fish_profile
	
	if movement == 1:
		PropelTimer.wait_time = propel_delay
		PropelTimer.start()
	if EmmisiveSprite.sprite_frames == null:
		EmmisiveSprite.queue_free()
	
func _physics_process(delta: float) -> void:
	if movement == 0:
		swim_movement(delta)
	else:
		propel_movement(delta)
	move_and_slide()
	
func _process(delta: float) -> void:
	camera_rect = get_canvas_transform().affine_inverse() * get_viewport_rect()
	camera_rect_extended = camera_rect.grow(8)
	fish_hitbox_rect = Rect2(position - (hitbox_size / 2.0), hitbox_size)
	
	if is_on_camera == false:
		if fish_hitbox_rect.intersects(camera_rect_extended):
			is_on_camera = true
			DespawnTimer.stop()
			DespawnTimer.wait_time = despawn_time
	else:
		if !fish_hitbox_rect.intersects(camera_rect_extended):
			is_on_camera = false
			DespawnTimer.start()

func swim_movement(delta: float):
		var target_angle = velocity.angle()
		var next_path_pos := NavAgent.get_next_path_position()
		var dir := global_position.direction_to(next_path_pos)
		if !stopped:
			Sprite.play("swim")
			if !EmmisiveSprite.sprite_frames.get_animation_names().is_empty():
				EmmisiveSprite.play("swim")
			velocity = lerp(velocity, dir * speed, delta * ACCEL)
		else:
			Sprite.play("default")
			if !EmmisiveSprite.sprite_frames.get_animation_names().is_empty():
				EmmisiveSprite.play("default")
			velocity = lerp(velocity, Vector2.ZERO, delta * DEACCEL)
		if NavAgent.is_navigation_finished() and !stopped:
			change_pathfinding_location()
		if Rotate:
			if !stopped:
				rotation = lerp_angle(rotation, target_angle, ROTATION_SPEED * delta)
			upside_down_check()

func propel_movement(delta: float):
	var next_path_pos := NavAgent.get_next_path_position()
	var direction: Vector2 = global_position.direction_to(next_path_pos)
	var target_angle: float = direction.angle()
	velocity = velocity.move_toward(Vector2.ZERO, DRAG * delta)
	if propelling and !stopped:
		PropelTimer.wait_time = propel_delay
		PropelTimer.start()
		
		velocity = direction * speed
		Sprite.play("swim")
		if !EmmisiveSprite.sprite_frames.get_animation_names().is_empty():
			EmmisiveSprite.play("swim")
		propelling = false
	
	if NavAgent.is_navigation_finished() and !stopped:
		change_pathfinding_location()
	if Rotate:
		upside_down_check()
		if !stopped:
			rotation = lerp_angle(rotation, target_angle, ROTATION_SPEED * delta)

func _on_propel_delay_timeout() -> void:
	propelling = true

# Emits a signal when the fish despawns
func _on_despawn_timer_timeout() -> void:
	if !fish_hitbox_rect.intersects(camera_rect_extended):
		queue_free()
		Globals._creature_despawns.emit(navLayer)

# Terminates the fishes pathfinding if they take too long
func _on_pathfinding_terminate_timer_timeout() -> void:
	change_pathfinding_location()

# Used to change where the fish is pathfinding
func change_pathfinding_location():
	if randi_range(0, 100) > stop_oddity:
		TerminationTimer.stop()
		TerminationTimer.wait_time = randf_range(terminate_time, terminate_time + 2)
		NavAgent.target_position = find_random_point(MaxPathfindingX, MaxPathfindingY)
		TerminationTimer.start()
	else:
		stopped = true
		NavAgent.target_position = global_position
		start_stop_timer()

# Starts the stop timer
func start_stop_timer():
	StopTimer.stop()
	if stop_time > 0:
		StopTimer.wait_time = stop_time
	else:
		StopTimer.stop()
		TerminationTimer.stop()
		TerminationTimer.wait_time = randf_range(terminate_time, terminate_time + 2)
		NavAgent.target_position = find_random_point(MaxPathfindingX, MaxPathfindingY)
		TerminationTimer.start()
		stopped = false
	StopTimer.start()
	
# Resumes fish movement when the stop timer has concluded
func _on_stop_timer_timeout() -> void:
	StopTimer.stop()
	TerminationTimer.stop()
	TerminationTimer.wait_time = randf_range(terminate_time, terminate_time + 2)
	NavAgent.target_position = find_random_point(MaxPathfindingX, MaxPathfindingY)
	TerminationTimer.start()
	stopped = false

# Finds a random point within set boundries
func find_random_point(MaxPathfindingX, MaxPathfindingY) -> Vector2:
	var random_x = randf_range(MinPathfindingX, MaxPathfindingX)
	var random_y = randf_range(MinPathfindingY, MaxPathfindingY)
	var final_position: Vector2 = Vector2(random_x, random_y)
	
	return final_position

# Checks if the fish is upside-down, and flips it accordingly
func upside_down_check() -> void:
	if rotation < 1.05 and rotation > -1.05:
		Sprite.flip_v = false
		EmmisiveSprite.flip_v = false
	else:
		Sprite.flip_v = true
		EmmisiveSprite.flip_v = true
