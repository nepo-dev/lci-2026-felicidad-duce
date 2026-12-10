extends CanvasLayer

@onready var button: Control = %Button
@onready var animation: AnimationPlayer = $Control/AnimationPlayer

var _is_showing: bool = false
var _tween: Tween

func _ready() -> void:
	animation.play("RESET")


func show_button() -> void:
	if not _is_showing:
		_is_showing = true
		animation.play("slide")


func hide_button() -> void:
	if not _is_showing:
		return
	_is_showing = false
	if _tween:
		_tween.stop()
	_tween = create_tween()
	_tween.tween_property(button, "modulate", Color.TRANSPARENT, 1)
	_tween.finished.connect(animation.stop)
