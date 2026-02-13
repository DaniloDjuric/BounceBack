extends PlatformHitEffect

var last_hit : Ball
var combo_counter : int = 0

# If the same ball hits the platform 3 times in a row
# give 6X its value
func on_score(adder: int, ball : Ball, platform: Platform):
	if not last_hit: 
		last_hit = ball
	if ball == last_hit:
		combo_counter += 1
	else:
		# play sound or animation for reseting the combo
		last_hit = ball
	
	if combo_counter >= 3:
		# play sound or animation for cashing in
		print(last_hit)
		Global.Score += last_hit.value * 6
		combo_counter = 0
