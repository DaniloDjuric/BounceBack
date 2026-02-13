extends PlatformHitEffect

func on_score(adder: int, ball : Ball, platform: Platform):
	Global.Score += adder
