extends HitEffect

func on_hit_ball(other_ball : Ball, ball : Ball):
	Global.Score += other_ball.value * (log(ball.value)/log(2)+1) # 1, 2, 3, 4, 5
	ball.hit_label(str(int(other_ball.value * (log(ball.value)/log(2)+1))))
	ball.hit_sound(ball.resource.hit_audio)
