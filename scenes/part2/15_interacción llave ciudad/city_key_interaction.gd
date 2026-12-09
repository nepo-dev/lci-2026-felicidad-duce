extends Node2D

signal finished

func _on_hole_finished() -> void:
	finished.emit()
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
