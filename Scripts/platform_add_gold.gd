extends PlatformHitEffect

func on_score(adder: int, ball : Ball, platform: Platform):
	if Global.rng.randi_range(1,100) <= adder:
		Global.Gold += 1
