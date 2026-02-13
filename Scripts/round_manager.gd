extends Node2D
class_name RoundManager

@onready var round_timer: Timer = %"Round Timer"

@onready var balls_node: Node = $"../Balls"
@onready var shop_menu_animations: AnimationPlayer = $"../Shop UI/Shop Panel/AnimationPlayer"
@onready var game_over_animator: AnimationPlayer = $"../Game Over Screen/AnimationPlayer"
@onready var go_next_button: Button = $"../Shop UI/Shop Panel/HBoxContainer/VBoxContainer/HBoxContainer/Go Next"

# Upgrading (idealy to be moved to the shop or separate script)
@onready var upgrades_container: HBoxContainer = $"../Shop UI/Owned Balls Panel/HBoxContainer"
@export var upgradeable_ball_slot : PackedScene
var instantiated_upgrade_slots : Array[MenuButton]

const BASIC_BALL = preload("res://Scenes/basic_ball.tscn")

signal ball_upgraded(ball : Ball)
signal round_changed

var current_balls: Array[Ball] = []
var round_count : int = 0:
	set(value):
		if value != round_count:
			round_changed.emit()
			round_count = value

func _process(delta: float) -> void:
	go_next_button.disabled = current_balls.is_empty()

#TODO move all the upgrading logic into the shop (no UI elements or Gold should be in the manager)
func add_upgrade_slot(ball: Ball):
	var upgrade_instance : MenuButton = upgradeable_ball_slot.instantiate()
	upgrade_instance.icon = ball.resource.texture
	upgrade_instance.modulate = ball.resource.modulate
	upgrade_instance.text = str(ball.value)
	upgrade_instance.get_child(0).text = ball.name
	upgrade_instance.about_to_popup.connect(_on_upgrade_menu_popup.bind(upgrade_instance, ball))
	instantiated_upgrade_slots.append(upgrade_instance)
	upgrades_container.add_child(upgrade_instance)
	print(instantiated_upgrade_slots)

func update_upgrade_slot(upgrade_slot : MenuButton, ball : Ball):
	upgrade_slot.text = str(ball.value)

func _on_upgrade_menu_popup(opened_menu : MenuButton, ball : Ball) -> void:
	var current_popup = opened_menu.get_popup()
	current_popup.id_pressed.connect(dropdown_actions.bind(ball, opened_menu))
	current_popup.set_item_text(0, str("Upgrade: ", ball.value))
	current_popup.set_item_text(1, str("Sell: ", ball.value))
	
func dropdown_actions(action_id : int, ball : Ball, opened_menu : MenuButton):
	match action_id:
		0:
			ball_upgraded.emit(ball)
			update_upgrade_slot(opened_menu, ball)
		1: 
			sell_ball(ball, opened_menu)

func sell_ball(ball : Ball, menu : MenuButton):
	Global.Gold += round(ball.value) 
	# Erase from respective Arrays
	current_balls.erase(ball)
	instantiated_upgrade_slots.erase(menu)
	# Delete fully
	ball.queue_free()
	menu.queue_free()
	
func buy_ball(ball_res : BallResource) -> bool:
	if current_balls.size() >= 10:
		return false
	## The ball is instantly instantiated, so it exists in the scene and it's values can be referenced
	# in case of upgrades, selling, etc...
	# The pop() animation is autoplayed so it will not exist unil round start
	var new_ball_instance : Ball = BASIC_BALL.instantiate()
	new_ball_instance.resource = ball_res 
	balls_node.add_child(new_ball_instance)
	current_balls.append(new_ball_instance)
	add_upgrade_slot(new_ball_instance)
	return true

# Keeps the speed and color of the left ball, adding the effects of the right 
func merge_balls(ball_res_1 : BallResource, ball_res_2 : BallResource) -> bool:
	var combined_resource : BallResource = ball_res_1.duplicate()
	for effect : PackedScene in ball_res_2.on_hit_effects:
		combined_resource.on_hit_effects.append(effect)
	for component : PackedScene in ball_res_2.extra_components:
		combined_resource.extra_components.append(component)
	combined_resource.gravity_modifier +=  ball_res_2.gravity_modifier
	return buy_ball(combined_resource)

func _on_go_next_pressed() -> void:
	shop_menu_animations.play_backwards("shop_fade_in")
	start_round()

	# Begining of Round
func start_round():
	round_count += 1
	Global.Score = 0
	round_timer.start()
	for ball : Ball in current_balls:
		ball.spawn()

	# End of Round
func _on_timer_timeout() -> void:
	for ball : Ball in balls_node.get_children():
		ball.pop()
	if Global.Score >= Global.Score_requirement:
		Global.calculate_gold()
		shop_menu_animations.play("shop_fade_in")
		Global.Score_requirement = (round_count+1)**2 + 4**(round_count)
	else:
		game_over_animator.play("game_over")
	# Show you what the req will be in the next round so you can prep

func _on_restart_pressed() -> void:
	Global.Gold = 5
	Global.Score = 0
	Global.Score_requirement = 5
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().quit()
