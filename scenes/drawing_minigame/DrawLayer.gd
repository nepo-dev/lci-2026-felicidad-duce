
extends ColorRect

signal finished
signal received_input
signal idle

## The percentage at which the drawing will count as being completely drawn.
@export_range(0, 1, .1) var percentage: float = .7
## The scratch texture is split in a grid. Instead of checking real pixels, we check if regions of the texture have been erased, which saves processing time.
## A lower number saves more processing power but loses precision
@export_range(0, 100) var grid_size := 10
@export var brush_texture: Texture2D
@export var brush_size: int = 35

@export_range(0,10) var time_to_go_idle: float = 4

@onready var _original_color: Color = color

@onready var _last_time_without_input: float = Time.get_ticks_msec()

var _scratch_texture: DrawableTexture2D
var _brush_material: ShaderMaterial

var _is_scratching := false

var _total_pixels := 0

var _erased_map: BitMap
var _last_position := Vector2.ZERO

var _is_active: bool = true
var _is_idle: bool = false


func _ready():
	reset()

	_brush_material = ShaderMaterial.new()
	_brush_material.shader = preload("res://scenes/drawing_minigame/brush.gdshader")

func reset():
	_is_active = true

	color = _original_color
	_scratch_texture = DrawableTexture2D.new()
	_scratch_texture.setup(
		int(size.x),
		int(size.y),
		DrawableTexture2D.DRAWABLE_FORMAT_RGBA8,
		_original_color
	)
	material.set_shader_parameter("mask_texture", _scratch_texture)

	_erased_map = BitMap.new()
	_erased_map.create(Vector2i(ceil(size.x / grid_size), ceil(size.y / grid_size)))
	_total_pixels = _erased_map.get_size().x * _erased_map.get_size().y


func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_is_scratching = event.pressed
			if _is_scratching:
				if _is_idle:
					_is_idle = false
					received_input.emit()
				_last_time_without_input = Time.get_ticks_msec()

			if _is_scratching:
				_last_position = get_local_mouse_position()
				erase_at(_last_position)

	if event is InputEventMouseMotion and _is_scratching:
		var current_position = get_local_mouse_position()

		erase_line(_last_position, current_position)
		_last_position = current_position


func erase_line(from: Vector2, to: Vector2):
	var distance = from.distance_to(to)
	var steps = int(distance / 5.0) + 1

	for i in range(steps):
		var point = from.lerp(to, float(i) / steps)
		erase_at(point)


func erase_at(pos: Vector2):
	var rect = Rect2i(
		int(pos.x) - brush_size,
		int(pos.y) - brush_size,
		brush_size * 2 + 1,
		brush_size * 2 + 1
	)

	_scratch_texture.blit_rect(
		rect,
		brush_texture,
		Color.WHITE,
		0,
		_brush_material
	)

	_update_completion(pos)


func _update_completion(pos: Vector2):
	var columns = ceili(size.x / float(grid_size))
	var rows = ceili(size.y / float(grid_size))

	var start_x = max(0, int(floor((pos.x - brush_size) / grid_size)))
	var end_x = min(columns, int(floor((pos.x + brush_size) / grid_size)) + 1)

	var start_y = max(0, int(floor((pos.y - brush_size) / grid_size)))
	var end_y = min(rows, int(floor((pos.y + brush_size) / grid_size)) + 1)

	for x in range(start_x, end_x):
		for y in range(start_y, end_y):
			if not _erased_map.get_bit(x, y):
				var point = Vector2(x * grid_size, y * grid_size)

				if point.distance_to(pos) <= brush_size:
					_erased_map.set_bit(x, y, true)

func _process(_delta: float) -> void:
	if _is_active:
		_check_completion()
		var time_since_input: float = Time.get_ticks_msec() - _last_time_without_input
		if not _is_idle and time_since_input >= time_to_go_idle * 1000:
			idle.emit()
			_is_idle = true

func _check_completion():
	var current_percentage = float(_erased_map.get_true_bit_count()) / _total_pixels
	if current_percentage >= percentage:
		_is_active = false
		finished.emit()
