extends Node2D

signal finished

var drawings_finished: int = 0

## The percentage at which the drawing will count as being completely drawn.
@export_range(0, 1, .1) var percentage: float = .7
## The scratch texture is split in a grid. Instead of checking real pixels, we check if regions of the texture have been erased, which saves processing time.
## A lower number saves more processing power but loses precision
@export_range(0, 100) var grid_size := 10

@export_category("References")
@export var drawings: Array[Sprite2D]
@export var transition_duration: float = 1
@onready var drawing_board: ColorRect = $DrawingBoard

func _ready() -> void:
	for drawing in drawings:
		drawing.hide()
	drawings[0].show()

	drawing_board.percentage = percentage
	drawing_board.grid_size = grid_size

func _on_drawing_finished() -> void:
	await _show_full_drawing().finished
	drawings_finished += 1
	if drawings_finished < drawings.size():
		drawings[drawings_finished].show()
		drawing_board.reset()
	else:
		finished.emit()

# TODO transition tween
func _show_full_drawing():
	var tween := create_tween()
	tween.tween_property(drawing_board, "color", Color.TRANSPARENT, transition_duration)
	return tween
