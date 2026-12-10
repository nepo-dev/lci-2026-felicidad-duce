class_name LoadNextScene
extends FrameworkNode

@export_file("*.tscn") var next_scene

var _already_loaded: bool = false
var next_sequence: FrameworkNode

func load_scene() -> void:
	if not _already_loaded:
		_already_loaded = true
		next_sequence = (load("res://scenes/part1/next_sequence.tscn") as PackedScene).instantiate()
		next_sequence.process_mode = Node.PROCESS_MODE_DISABLED
		get_tree().root.add_child(next_sequence)

func start() -> void:
	next_sequence.process_mode = Node.PROCESS_MODE_INHERIT
	next_sequence.start()
