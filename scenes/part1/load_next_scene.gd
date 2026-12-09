extends Node

var _already_loaded: bool = false
var part2: FrameworkNode

func _on_part_1_close_to_finish() -> void:
	if not _already_loaded:
		_already_loaded = true
		part2 = (load("res://scenes/part1/part2.tscn") as PackedScene).instantiate()
		part2.process_mode = Node.PROCESS_MODE_DISABLED
		get_tree().root.add_child(part2)


func _on_part_1_finished() -> void:
	part2.process_mode = Node.PROCESS_MODE_INHERIT
	part2.start()
