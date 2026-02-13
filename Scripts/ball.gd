extends RigidBody2D
class_name Ball

@export var resource : BallResource 

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var audio_stream_player: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var floating_ui: Node2D = $"../../Floating UI"
@onready var visuals: Node2D = $Visuals
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

signal ball_spawn

const popup_value_label = preload("res://Scenes/UI/pop_up_value.tscn")
# Caching the on hit effects 
# so the balls know them without going through the three every time they collide
var hit_effects : Array[HitEffect] = []
var value : int
var level : int 
var size_multiplier: float

func _ready() -> void:
	apply_resource()
	add_components()
	
func apply_resource():
	name = resource.name
	value = resource.value
	level = log(value)/log(2)
	gravity_scale = resource.gravity_modifier
	size_multiplier = resource.scale
	visuals.get_child(0).texture = resource.texture
	set_modulate(resource.modulate)

# Adds all the logic for on-hit-effects and other code based logic
func add_components():
	for effect_scene  in resource.on_hit_effects:
		var effect = effect_scene.instantiate() as HitEffect
		add_child(effect)
		hit_effects.append(effect)
	for component_scene in resource.extra_components:
		add_child(component_scene.instantiate())
		
func update_scale():
	visuals.scale = Vector2.ONE * size_multiplier
	collision_shape.scale = Vector2.ONE * size_multiplier

func activate():
	position = Global.random_vector2(-300, 300, -150, 150)
	visible = true
	sleeping = false
	freeze = false
	collision_layer = 1
	collision_mask = 1
	apply_impulse(Global.random_vector2(-1000, 1000, -500, 500))

func deactivate():
	visible = false
	linear_velocity = Vector2.ZERO
	sleeping = true
	freeze = true
	collision_layer = 0
	collision_mask = 0

# Clamping the speed and un-stucking
func _integrate_forces(state):
	# Keep the speed clamped between min and max 
	# (Fixing awkward collisions or for making different types of balls)
	var current_speed = state.linear_velocity.length()
	if current_speed > 0:
		state.linear_velocity = state.linear_velocity.normalized() * clamp(current_speed, resource.min_speed, resource.max_speed)
	# Un-stuck (if speed <= 0 somehow)
	else:
		state.linear_velocity = (Global.random_vector2(-100, 100, -100, 100)).normalized() * resource.min_speed

func _on_body_entered(body: Node) -> void:
	# Effects
	for effect in hit_effects:
		if body is Platform:
			effect.on_hit_platform(body, self)
		if body is Ball:
			effect.on_hit_ball(body, self)


# Summon pop-up label
func hit_label(label_text : String):
	var value_label_instance : Label = popup_value_label.instantiate()
	var spawn_position = global_position
	var ui_position = floating_ui.to_local(spawn_position)
	value_label_instance.add_theme_color_override("font_color", resource.modulate)
	value_label_instance.text = str(label_text)
	value_label_instance.position = ui_position - value_label_instance.size/2
	floating_ui.add_child(value_label_instance)

# Play Randomized Audio
func hit_sound(audio : AudioStream):
	audio_stream_player.stream = audio
	audio_stream_player.pitch_scale = Global.rng.randf_range(0.9, 1.2)
	audio_stream_player.play()

func pop():
	animation_player.play("ball_pop")

func spawn():
	animation_player.play_backwards("ball_pop")
	ball_spawn.emit()
