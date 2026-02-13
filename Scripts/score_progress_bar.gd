extends ProgressBar

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var extra_money_progress_bar: ProgressBar = $"Extra Money Progress Bar"
const CASH_BOUNCE_SFX = preload("res://Cash Bounce SFX.wav")

func _process(_delta: float) -> void:
	max_value = Global.Score_requirement
	value = Global.Score
	
	extra_money_progress_bar.max_value = Global.Score_requirement * 5
	extra_money_progress_bar.value = Global.Score - Global.Score_requirement
