extends HitEffect
# Add Gold

# VALUE% chance to generate a gold on platform hit
func on_hit_platform(platform : Platform, ball: Ball):
	platform.add_score(0, ball)
	if Global.rng.randi_range(1,100) <= ball.value:
		Global.Gold += 1
		ball.hit_label("1")
		ball.hit_sound(ball.resource.hit_audio)
