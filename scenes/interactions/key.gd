@tool
extends CharacterBody2D

signal grabbed
signal released

## Makes it so that the key can only be moved vertically.
@export var lock_x: bool = false
## Makes it so that the key can only be moved horizontally.
@export var lock_y: bool = false
## If enabled, the item will be grabbed from any click on the screen. When
## disabled it will only be grabbed when the click is close to the key.
@export var grab_from_all_screen: bool = false

@export var limits: Rect2:
	set(value):
		limits = value
		queue_redraw()

@onready var dragDetectionArea: CollisionShape2D = $DragDetectionArea/CollisionShape2D
@onready var _original_transform: Transform2D = global_transform
var _is_dragging: bool = false

func _input(ev: InputEvent):
	if process_mode == Node.PROCESS_MODE_DISABLED:
		return
	if ev is InputEventMouseButton:
		if not _is_dragging and ev.is_pressed() \
			and (grab_from_all_screen or _is_mouse_inside_rect()):
			# TODO check if mouse is inside area before starting drag
			_is_dragging = true
			grabbed.emit()
		elif _is_dragging and not ev.is_pressed():
			release()

func release() -> void:
	released.emit()
	_is_dragging = false
	global_transform = _original_transform
	queue_redraw()


func _is_mouse_inside_rect() -> bool:
	var distance := get_global_mouse_position().distance_to(dragDetectionArea.global_position)
	var radius := (dragDetectionArea.shape as CircleShape2D).radius
	return distance <= radius


func _process(_delta: float) -> void:
	if _is_dragging:
		var new_position := get_global_mouse_position()
		if lock_x:
			new_position.x = global_position.x
		if lock_y:
			new_position.y = global_position.y

		var adjusted_limit: Rect2 = _original_transform * limits
		global_position = new_position.clamp(
			adjusted_limit.position,
			adjusted_limit.end
		)
		if _should_draw():
			queue_redraw()

func _should_draw() -> bool:
	if not is_inside_tree(): # safe-guard for 1st frame, where the node tree isn't initialized yet
		return false
	return get_tree().debug_collisions_hint or Engine.is_editor_hint()

func _draw() -> void:
	if _should_draw():
		var adjusted_limit: Rect2 = transform.inverse() * _original_transform * limits
		draw_rect(adjusted_limit, Color.MAGENTA, false, 2.0)
