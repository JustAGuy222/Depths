class_name Creature 
extends Resource

enum MovementMethods{
	Swim, ## Basic pathfinding; moves toward its target in a linear method, like normal fish
	Propel ## Moves toward its target in a series of movement bursts, like jellyfish or squids
	}

@export var scene: PackedScene ## All Bases; What the game will spawn when referring to your creature
@export var sprite: SpriteFrames ## All Bases; The visual file of your creature
@export var emmisive_sprite: SpriteFrames ## All Bases (OPTIONAL); SpriteFrames that will appear atop the creature and glow
@export var speed: int ## All Bases; The speed of your creature
@export var spawn_weight: int ## All Bases; How often your creature spawns

@export_group("Scanning")
@export var profile: CreatureProfile ## All Bases; The profile that will be added to the scan GUI when scanned
@export var hitbox_size: Vector2 = Vector2.ZERO ## All Bases; How large the creatures scannable hitbox is

@export_group("Timers")
@export var despawn_timer: float ## All Bases; How long it takes for the creature to despawn
@export var stop_timer: float ## All Bases; How long the creature stops for when its done pathfinding

@export_group("Base Dependent")
@export_subgroup("Crustacean Dependent")
@export var crustacean_hitbox: Rect2 ## Crustacean Base ONLY; The shape the creature uses for detecting collision
@export var max_movement_distance: float ## Crustacean Base ONLY; The maximum distance the creature can move
@export var min_movement_distance: float ## Crustacean Base ONLY; The minimum distance the creature can move

@export_subgroup("Fish Dependent")
@export var fish_movement: MovementMethods ## Fish Base ONLY; What movement type the creature will use
@export var movement_terminate_timer: float ## Fish Base ONLY; How long it takes for the game to force end the creatures pathfinding
@export var stop_oddity: int ## Fish Bases ONLY; The chance the creature has to start the stop timer
@export var RotateWhenMoving: bool = true ## Fish Bases ONLY; Disables the fishes rotation when unchecked
@export var propel_delay: float ## Propelling Fish Bases ONLY; How long creatures with the propelling movement type will take to propel again
