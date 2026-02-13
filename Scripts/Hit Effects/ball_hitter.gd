extends HitEffect

func on_hit_ball(other_ball : Ball, ball : Ball):
	Global.Score += ball.value + other_ball.value
	ball.hit_label(str(ball.value))
	ball.hit_label(str(other_ball.value))
	ball.hit_sound(ball.resource.hit_audio)
