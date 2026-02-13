extends HitEffect
# Add Time 
# Whenever it hit a platform, the next round will last 0.1 seconds longer
# Whenever it hits another ball, the next round will last 0.1 seconds shorter

func get_round_timer() -> Timer:
	return get_tree().get_first_node_in_group("round_timer") as Timer

func on_hit_platform(platform : Platform, ball: Ball):
	var round_timer := get_round_timer()
	if round_timer == null:
		return
	round_timer.wait_time += ball.value / 10.0
	round_timer.wait_time = clamp(round_timer.wait_time, 1.0, 60.0)
	ball.hit_label(str(ball.value/10.0))
	ball.hit_sound(ball.resource.hit_audio)
	platform.add_score(0, ball)

func on_hit_ball(other_ball : Ball, ball : Ball):
	var round_timer := get_round_timer()
	if round_timer == null:
		return
	round_timer.wait_time -= ball.value / 10.0
	round_timer.wait_time = clamp(round_timer.wait_time, 1.0, 60.0)
	ball.hit_label(str("-", ball.value/10.0))
	ball.hit_sound(ball.resource.hit_audio)
