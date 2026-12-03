extends Camera2D

var shake_strength: float
var shake_fade: float
var rng = RandomNumberGenerator.new()
	
func shake_camera(magnitude: float, fade_time: float):
	shake_strength = magnitude
	shake_fade = fade_time
	
func terminate_camera_shaking():
	shake_strength = 0
	shake_fade = 0
	
func _process(delta: float) -> void:
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0, shake_fade * delta)
	offset = Vector2(rng.randf_range(-shake_strength, shake_strength), rng.randf_range(-shake_strength, shake_strength))
