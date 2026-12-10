extends Node2D

signal finished

@export var time_to_tutorial: float = 4
@onready var tutorial_timer: Timer = $TutorialTimer
@onready var animation: AnimationPlayer = $Sprite2D/AnimationPlayer

func _on_hole_finished() -> void:
	finished.emit()
	var ondas := $Ondas
	ondas.show()
	ondas.reparent(get_parent())
	$AnimationPlayer.reparent(get_parent())
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)


func _on_key_grabbed() -> void:
	tutorial_timer.stop()
	animation.play("RESET")

func _on_key_released() -> void:
	tutorial_timer.start()

func _on_tutorial_timer_timeout() -> void:
	animation.play("tutorial")
