extends Control
class_name Shop

@onready var left_buy_button: Button = $"Shop Panel/HBoxContainer/VBoxContainer/Buy Options/BorderPanelL/Left Buy"
@onready var right_buy_button: Button = $"Shop Panel/HBoxContainer/VBoxContainer/Buy Options/BorderPanelR/Right Buy"
@onready var refresh_button: Button = $"Shop Panel/HBoxContainer/VBoxContainer/HBoxContainer/Refresh"
@onready var round_manager: RoundManager = $"../Round Manager"
@onready var wall_upgrade_button: Button = $"Shop Panel/HBoxContainer/Win Explained/VBoxContainer/Wall Upgrade"

@export var ball_database : BallDatabase
@export var wall_upgrades : Array[PackedScene]

@onready var upgrades_container: HBoxContainer = $"Owned Balls Panel/HBoxContainer"

const RARITY_WEIGHTS := {
	BallResource.rarityEnum.COMMON: 60,
	BallResource.rarityEnum.UNCOMMON: 25,
	BallResource.rarityEnum.RARE: 10,
	BallResource.rarityEnum.EPIC: 5
}
const RARITY_COLORS := {
	BallResource.rarityEnum.COMMON: Color(0.45, 0.45, 0.6),
	BallResource.rarityEnum.UNCOMMON: Color(0.5, 0.8, 0.5),
	BallResource.rarityEnum.RARE: Color(0.869, 0.495, 0.593),
	BallResource.rarityEnum.EPIC: Color(0.804, 0.571, 0.332)
}


var left_ball : BallResource
var right_ball : BallResource
var refresh_price : int = 1

func _ready() -> void:
	# Whenever Gold changes, check availability
	Global.gold_changed.connect(check_availability)
	generate_shop()
	check_availability()

func check_availability() -> void:
	left_buy_button.disabled = Global.Gold < left_ball.price
	right_buy_button.disabled = Global.Gold < right_ball.price
	refresh_button.disabled = Global.Gold < refresh_price or round_manager.round_count == 0
	
func generate_shop():
	left_ball = weightedroll()
	right_ball = weightedroll()
	while right_ball == left_ball:
		right_ball = weightedroll()

	left_buy_button.text = str(left_ball.name, " : ", left_ball.price)
	right_buy_button.text = str(right_ball.name, " : ", right_ball.price)
	left_buy_button.icon = left_ball.texture
	right_buy_button.icon = right_ball.texture
	left_buy_button.modulate = left_ball.modulate
	right_buy_button.modulate = right_ball.modulate
	apply_rarity_border(left_buy_button, left_ball.rarity)
	apply_rarity_border(right_buy_button, right_ball.rarity)
	left_buy_button.tooltip_text = left_ball.description
	right_buy_button.tooltip_text = right_ball.description

#	wall_upgrade_button

### !!! Fix the "First round exception by making a separate shop for the first round 
func _on_left_buy_pressed() -> void:
	if round_manager.buy_ball(left_ball):
		Global.Gold -= left_ball.price

func _on_right_buy_pressed() -> void:
	if round_manager.buy_ball(right_ball):
		Global.Gold -= right_ball.price

func apply_rarity_border(button: Button, rarity: int) -> void:
	var color: Color = RARITY_COLORS[rarity]

	var style := StyleBoxFlat.new()
	style.set_border_width_all(5)
	style.border_color = color
	style.bg_color = Color(0, 0, 0, 0) # transparent
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8

	button.get_parent().add_theme_stylebox_override("panel", style)

# Rarity check - chance to reroll the pick depending on rarity:
func weightedroll() -> BallResource:
	var total_weight := 0
	for ball : BallResource in ball_database.ball_resources:
		total_weight += RARITY_WEIGHTS[ball.rarity]
	var roll := Global.rng.randi_range(1, total_weight)
	var cumulative := 0
	for ball : BallResource in ball_database.ball_resources:
		cumulative += RARITY_WEIGHTS[ball.rarity]
		if roll <= cumulative:
			return ball
	return null

func _on_refresh_pressed() -> void:
	generate_shop()
	Global.Gold -= refresh_price
	refresh_price += 1
	check_availability()
	refresh_button.text = str("Refresh: ", refresh_price)

func _on_round_manager_ball_upgraded(ball: Ball) -> void:
	if Global.Gold >= ball.value and ball.level <= 5:
		Global.Gold -= ball.value
		ball.value *= 2
		ball.level = log(ball.value)/log(2)
	else:
		print("Unable to upgrade")

func _on_round_timer_timeout() -> void:
	refresh_price = 1
	refresh_button.text = str("Refresh: ", refresh_price)
	generate_shop()
	check_availability()


func _on_merge_pressed() -> void:
	if round_manager.merge_balls(left_ball, right_ball):
		Global.Gold -= 1


func _on_wall_upgrade_pressed() -> void:
	pass # Replace with function body.
