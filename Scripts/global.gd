extends Node

signal gold_changed()

var rng = RandomNumberGenerator.new()

var Score : int = 0
var Score_requirement : int = 5

var _gold: int = 5
var Gold: int:
	get:
		return _gold
	set(value):
		_gold = value
		gold_changed.emit()

func random_vector2(minX:float, maxX:float,minY:float, maxY:float):
	return Vector2(rng.randf_range(minX, maxX),rng.randf_range(minY, maxY))

# Base of 5 every round
# Up to 5 from intrest (1 for every 5 saved)
# up to 5 from score (1 for every X of requirement) (req: 5 -> score: 10) == 1 extra gold
func calculate_gold():
	Gold += 5 + (clamp(floor(Gold/5), 0, 5)) + (clamp(floor((Score/Score_requirement)-1), 0, 5))
	
func can_afford(amount: int) -> bool:
	return Gold >= amount

func spend(amount: int) -> bool:
	if not can_afford(amount):
		return false
	Gold -= amount
	return true
