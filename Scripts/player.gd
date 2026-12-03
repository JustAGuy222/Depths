extends CharacterBody2D
class_name Player

signal _player_damaged

@onready var Scanner: CollisionPolygon2D = $Scanner/CollisionPolygon2D
@onready var PointLight: PointLight2D = $Light/PointLight2D
@onready var BubbleParticles: CPUParticles2D = $Bubbles
@onready var CollisionShape: CollisionShape2D = $CollisionShape2D
@onready var Animator: AnimationPlayer = $AnimationPlayer
@onready var LightNode: Node2D = $Light
@export var transition_scene: PackedScene
@export var Hud: CanvasLayer
@export var Sprite: Sprite2D
@export var Camera: Camera2D
@export var HeatDetector: Area2D
@export var BurnTimer: Timer
@export var DebrisParticles: PackedScene
@export var ExplosionDebrisParticles: PackedScene

const SPEED = 30
const ACCEL = 3
const WALL_IMPACT_SPEED = 29.9

var health: int = 3
var target_angle: int
var input: Vector2
var hit_wall: bool = false
var animating: bool = true
var heat_timer: float = 0.0
var heat_timer_max: float = 400.0

func _ready() -> void:
	if OS.has_feature("public_version"):
		Camera.position_smoothing_enabled = false
		position = Vector2(0, 0)
	play_intro_animation()

func _process(delta: float) -> void:
	var overlapping_areas = HeatDetector.get_overlapping_areas()
	for area in overlapping_areas:
		if area is heat_area and !animating:
			heat_up()
		else:
			cool_down()
	if overlapping_areas.is_empty():
		cool_down()
	if animating:
		CollisionShape.disabled = true
		Scanner.disabled = true
	else:
		CollisionShape.disabled = false
		Scanner.disabled = false

func get_input():
	input.x = Input.get_action_strength("sub_right") - Input.get_action_strength("sub_left")
	input.y = Input.get_action_strength("sub_down") - Input.get_action_strength("sub_up")
	return input.normalized()
	
func _physics_process(delta: float) -> void:
	var playerInput = get_input()
	var current_speed = velocity.length()
	if !animating:
		velocity = lerp(velocity, playerInput * SPEED, delta * ACCEL)
		rotation_manager(delta)
		move_and_slide()
	
	if is_on_wall():
		var collision = get_last_slide_collision()
		if current_speed >= WALL_IMPACT_SPEED:
			damage_player()
			if collision:
				var contact_point: Vector2 = collision.get_position()
				spawn_debris(contact_point)
	if !BurnTimer.is_stopped() and heat_timer < heat_timer_max:
		BurnTimer.stop()
		
	if !get_input() == Vector2(0, 0) and !animating:
		BubbleParticles.emitting = true
	else:
		BubbleParticles.emitting = false

# Plays the players intro animation
func play_intro_animation():
	Hud.visible = false
	animating = true
	Animator.play("Spawn")
	await Animator.animation_finished
	Hud.visible = true
	fade_in_hud(0.5)
	animating = false
	Camera.position_smoothing_enabled = true

# Starts the players death animation
func initiate_death_animation():
	animating = true
	Animator.play("Death")
	Camera.shake_camera(1.8, 3)
	fade_out_hud(1)
	await get_tree().create_timer(0.5).timeout
	Camera.shake_camera(0.01, -3)

# What is run after the player implodes in the death animation
func after_player_crushed():
	spawn_explosion_debris(global_position)
	Camera.terminate_camera_shaking()
	Camera.shake_camera(3, 2)
	await get_tree().create_timer(2).timeout
	restart_game()
	
func restart_game():
	var transition = transition_scene.instantiate()
	Hud.add_child(transition)
	transition.global_position = Vector2(570.0,321.0)
	transition.scale = Vector2(4.591, 4.62)
	transition.get_child(0).play("in")
	await get_tree().create_timer(0.5).timeout
	Globals.reset_found_fish()
	get_tree().reload_current_scene()
	
# Makes the hud fade in
func fade_in_hud(Speed: float):
	for child in Hud.get_children():
		if !child is ScanMenu:
			var tween = create_tween()
			child.modulate.a = 0.0 
			tween.tween_property(child, "modulate:a", 1.0, Speed)

# Makes the hud fade out
func fade_out_hud(Speed: float):
	for child in Hud.get_children():
		var tween = create_tween()
		child.modulate.a = 1.0
		tween.tween_property(child, "modulate:a", 0, Speed)

## Starts the players heat timer
func heat_up():
	if !heat_timer >= heat_timer_max:
		heat_timer += 1
	elif BurnTimer.is_stopped():
		BurnTimer.start()

## Stops the players heat timer and decreases it
func cool_down():
	if !heat_timer <= 0:
		heat_timer -= 0.5

## Properly rotates the player and particle emitter depending on what keys the player is pressing
func rotation_manager(delta: float) -> void:
	var input: Vector2 = get_input()

	if input.length() > 0.1:
		if input.x > 0.1:
			Sprite.flip_h = true
			if Globals.is_on_mobile:
				LightNode.rotation_degrees = 0
				Scanner.rotation_degrees = 0
		elif input.x < -0.1:
			Sprite.flip_h = false
			if Globals.is_on_mobile:
				LightNode.rotation_degrees = -180
				Scanner.rotation_degrees = -180
		var going_right: bool = Sprite.flip_h
		
		if input.y > 0.3:
			target_angle = 15 if going_right else -15
			BubbleParticles.rotation_degrees = 18 if going_right else -18
			BubbleParticles.position = Vector2(-15 if going_right else 15, -4)
		elif input.y < -0.3:
			target_angle = -15 if going_right else 15
			BubbleParticles.rotation_degrees = 18 if going_right else -18
			BubbleParticles.position = Vector2(-15 if going_right else 15, 4)
		else:
			target_angle = 0
			BubbleParticles.rotation_degrees = 0 if going_right else -180
			BubbleParticles.position = Vector2(-15 if going_right else 15, 0)

	Sprite.global_rotation = lerp_angle(Sprite.global_rotation, deg_to_rad(target_angle), 10 * delta)


## Damages the player if they heat up too much
func _on_burn_timer_timeout() -> void:
	damage_player()

## Spawns the debris particles
func spawn_debris(Position: Vector2):
	var debris_instance = DebrisParticles.instantiate()
	get_parent().add_child(debris_instance)
	debris_instance.global_position = Position
	await get_tree().create_timer(debris_instance.lifetime).timeout
	debris_instance.queue_free()

# Spanws the ROV explosion debris particles
func spawn_explosion_debris(Position: Vector2):
	var debris_instance = ExplosionDebrisParticles.instantiate()
	get_parent().add_child(debris_instance)
	debris_instance.global_position = Position
	await get_tree().create_timer(debris_instance.lifetime).timeout
	debris_instance.queue_free()

# Damages the player, and kills them if their health drops to 0 hearts
func damage_player():
	if health > 1:
		Camera.shake_camera(1.8, 3)
		_player_damaged.emit()
		health -= 1
	else:
		_player_damaged.emit()
		initiate_death_animation()
