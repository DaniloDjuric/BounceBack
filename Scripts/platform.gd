extends StaticBody2D
class_name Platform

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var camera: Camera2D = $"../../Camera"

func add_score(adder: int, ball: Ball):
	for effect in get_children():
		if effect is PlatformHitEffect:
			effect.on_score(adder, ball, self)
	
	# Play animation and camera shake always (for now)
	animation_player.play("platform_hit")
	if camera is CameraScript:
		camera.screenShake(adder/10.0)
