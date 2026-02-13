extends Resource
class_name BallResource


@export var name : String = "new_ball"
@export var description : String = "Basic Ball"
@export var rarity: rarityEnum = rarityEnum.COMMON
@export var texture : Texture2D
@export var hit_audio : AudioStream

@export_category("On Hit Effect Scripts")
@export var on_hit_effects: Array[PackedScene]

@export_category("Additional Logic Components")
@export var extra_components : Array[PackedScene]

@export_category("Stats")
@export var modulate : Color 
@export var min_speed : int = 600
@export var max_speed : int = 1500
@export var value : int = 1
@export var price : int = 3
@export var gravity_modifier : float = 0.0
@export var scale : float = 1.0


enum rarityEnum {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC
}
