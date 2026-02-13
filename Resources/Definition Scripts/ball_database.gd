@tool
extends Resource
class_name BallDatabase

@export var ball_resources: Array[BallResource] = []
@export var starting_ball_resources : Array[BallResource] = []

@export_dir var source_folder: String

@export var rebuild_database := false:
	set(value):
		if value:
			_rebuild()
			rebuild_database = false

func _rebuild():
	if source_folder == "":
		push_warning("BallDatabase: source_folder is empty")
		return

	ball_resources.clear()

	var dir := DirAccess.open(source_folder)
	if dir == null:
		push_error("BallDatabase: Could not open folder: " + source_folder)
		return

	dir.list_dir_begin()
	var file := dir.get_next()
	while file != "":
		if file.ends_with(".tres"):
			var res = load(source_folder + "/" + file)
			if res is BallResource:
				ball_resources.append(res)
		file = dir.get_next()
	dir.list_dir_end()

	for ball in ball_resources:
		if ball.price <= 3:
			starting_ball_resources.append(ball)
		
	emit_changed()
	print("BallDatabase rebuilt. \nFound ", ball_resources.size(), " balls.")
	print(starting_ball_resources.size(), " qualify for the starting shop.")
