extends Node2D

@export var Sprite: Sprite2D
@export var HideTimer: Timer
@export var HidingTime: int
@export var hiding_particles: PackedScene

var hiding: bool = false

func _on_retreat_area_body_entered(body: Node2D) -> void:
	if body is Player:
		HideTimer.stop()
		hiding = true
		Sprite.frame = 0
		spawn_hiding_particles()

func _on_retreat_area_body_exited(body: Node2D) -> void:
	if body is Player and hiding:
		HideTimer.wait_time = HidingTime
		HideTimer.start()

func _on_hide_timer_timeout() -> void:
	if hiding:
		Sprite.frame = 1
		hiding = false
		
func spawn_hiding_particles():
	var bubbles = hiding_particles.instantiate()
	add_child(bubbles)
	await get_tree().create_timer(bubbles.lifetime).timeout
	bubbles.queue_free()
