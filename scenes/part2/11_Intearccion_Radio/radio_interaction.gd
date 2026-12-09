extends Node2D

signal finished

func _on_hole_finished() -> void:
	finished.emit()
	var ondas := $Ondas
	ondas.show()
	ondas.reparent(get_parent())
	$AnimationPlayer.reparent(get_parent())
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
