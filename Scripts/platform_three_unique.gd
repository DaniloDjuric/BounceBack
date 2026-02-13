extends PlatformHitEffect

var unique_balls : Array[Ball] = []
var added_score : int = 0

# After 3 unique balls hit the platform,
# get 5X their values
func on_score(adder: int, ball : Ball, platform: Platform):
	if not unique_balls.has(ball):
		unique_balls.append(ball)
		added_score += adder
	if unique_balls.size() >= 3:
		Global.Score += added_score * 5
		unique_balls.clear()
