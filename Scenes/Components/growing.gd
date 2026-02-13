extends Node2D

# Growing
func _ready() -> void:
	var parent_ball : Ball = get_parent()
	var visuals : Node2D = (parent_ball.get_child(0))
	parent_ball.ball_spawn.connect(scale_up.bind(parent_ball))

func scale_up(parent_ball : Ball):
	parent_ball.size_multiplier = (clamp((log(parent_ball.value)/log(2)+1)/2, 0.5, 5))
	parent_ball.update_scale()
