extends Camera2D
class_name CameraScript

var shake_strength: float
@export var dampening := 5.0

func screenShake(max_strength: float):
	shake_strength = max_strength

func _process(delta: float) -> void:

	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0, dampening*delta)
		offset = Global.random_vector2(-shake_strength, shake_strength, -shake_strength, shake_strength)


func _on_round_timer_timeout() -> void:
	offset = Vector2(0,0)


## SLOW ZOOM OUT WHEN THE SHOP / WALL SHOP APEARS
# IN BETWEEN ROUNDS
