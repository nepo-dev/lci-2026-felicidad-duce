extends Line2D

@export var object_to_follow: Node2D
@export var max_points := 100

func _ready() -> void:
	clear_points()


func _process(_delta: float) -> void:
	add_point(object_to_follow.global_position - global_position)
	if points.size() > max_points:
		remove_point(0)


func reset() -> void:
	clear_points()
