extends HitEffect
# Add value to Score

func on_hit_platform(platform : Platform, ball: Ball):
	ball.hit_label(str(ball.value))
	ball.hit_sound(ball.resource.hit_audio)
	platform.add_score(ball.value, ball)
