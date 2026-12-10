extends Node2D

signal finished

var drawings_finished: int = 0

## The percentage at which the drawing will count as being completely drawn.
@export_range(0, 1, .1) var percentage: float = .7
## The scratch texture is split in a grid. Instead of checking real pixels, we check if regions of the texture have been erased, which saves processing time.
## A lower number saves more processing power but loses precision
@export_range(0, 100) var grid_size := 10
## For how long the drawing will be shown before loading the next one.
@export_range(0, 10) var time_to_show_drawing: float = 1

@export_category("References")
@export var drawings: Array[Sprite2D]
@export var transition_duration: float = 1
@onready var drawing_board: ColorRect = $DrawingBoard
@onready var _drawing_board_original_color: Color = drawing_board.color
@onready var tutorial_timer: Timer = $Layer/TutorialTimer

func _ready() -> void:
	for drawing in drawings:
		drawing.hide()
	drawings[0].show()

	drawing_board.percentage = percentage
	drawing_board.grid_size = grid_size

	$Layer.hide_layer()
	$Layer/AnimationPlayer.play("RESET")
	tutorial_timer.timeout.connect(_on_tutorial_timer_timeout)


func _on_drawing_finished() -> void:
	tutorial_timer.process_mode = Node.PROCESS_MODE_DISABLED
	await _show_full_drawing().finished
	await get_tree().create_timer(time_to_show_drawing).timeout

	drawings_finished += 1
	if drawings_finished < drawings.size():
		drawing_board.reset()
		drawing_board.color = Color.TRANSPARENT
		await _animate_new_drawing().finished
		await _animate_transition(drawings[drawings_finished]).finished
	else:
		finished.emit()
	tutorial_timer.process_mode = Node.PROCESS_MODE_INHERIT


func _animate_new_drawing() -> Tween:
	var tween := create_tween()
	tween.tween_property(drawing_board, "color", _drawing_board_original_color, transition_duration)
	return tween


func _animate_transition(painting) -> Tween:
	painting.show()
	painting.modulate = Color.TRANSPARENT
	var tween := create_tween()
	tween.tween_property(painting, "modulate", Color.WHITE, transition_duration)
	return tween

func _show_full_drawing() -> Tween:
	var tween := create_tween()
	tween.tween_property(drawing_board, "color", Color.TRANSPARENT, transition_duration)
	return tween


func _avoid_tutorial_from_showing():
	$Layer.modulate = Color.TRANSPARENT
	$Layer/AnimationPlayer.play("RESET")
	drawing_board._is_idle = false
	drawing_board._last_time_without_input = Time.get_ticks_msec()

func _on_tutorial_timer_timeout() -> void:
	$Layer.show_layer()
	$Layer/AnimationPlayer.play("tutorial")


func _on_drawing_board_received_input() -> void:
	await $Layer.hide_layer().finished
	$Layer/AnimationPlayer.play("RESET")
