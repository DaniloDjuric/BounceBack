extends Label

@onready var round_timer: Timer = %"Round Timer"
@onready var balls_node: Node = $"../../../Balls"
@onready var shop_animations: AnimationPlayer = $"../../../Shop UI/Shop Panel/AnimationPlayer"

func _process(delta: float) -> void:
	text = str("%0.1f" % round_timer.time_left)
