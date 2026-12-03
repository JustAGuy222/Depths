extends Node2D

signal _creature_despawns(biome: int)
signal _crustacean_despawns(ID: int)
signal _creature_scanned(Profile: CreatureProfile)
signal _profile_pressed(Creature: Creature)
signal _popup_dissapear(popup_instance: popup)

var FoundFish: Array[CreatureProfile]
var is_on_mobile: bool

func _ready() -> void:
	is_on_mobile = is_mobile_or_tablet()
	if is_on_mobile:
		Input.emulate_touch_from_mouse = true
		
func is_mobile_or_tablet() -> bool:
	# Standard Godot web mobile checks
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	
	if OS.has_feature("web"):
		var is_ipad = JavaScriptBridge.eval("""
			(function() {
				return (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1) ||
					   (/iPad|iPhone|iPod/.test(navigator.userAgent));
			})();
		""")
		return bool(is_ipad)
	return false

func reset_found_fish():
	FoundFish.clear()
