extends Node2D

signal finished

@export_range(0, 4) var appear_transition_time: float = 1
@export_range(0, 4) var disappear_transition_time: float = 1
@export_range(0, 4) var happy_transition_time: float = 1
@export var transition_curve: Tween.TransitionType = Tween.TRANS_LINEAR
@export var client_list: Array[Client]
@export var time_to_tutorial: float

@onready var client: Sprite2D = $Client
@onready var client_satisfied: Sprite2D = $Client2
@onready var key = $Key
@onready var patron: Sprite2D = $Key/Patron
@onready var patron_origin: Node2D = $PatronOrigin
@onready var tutorial_timer: Timer = $TutorialTimer
var _current_client: int = 0
var _is_transitioning: bool = false


func _ready() -> void:
	key.release()
	_patron_appear()
	_change_to_next_client()


func _on_client_satisfied() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	key.process_mode = Node.PROCESS_MODE_DISABLED
	await _client_transition_to_happy().finished
	await get_tree().create_timer(1).timeout
	_patron_disappear()
	await _client_disappear().finished
	await get_tree().create_timer(1).timeout

	_current_client += 1
	if _current_client >= client_list.size():
		finished.emit()
		return
	_change_to_next_client()

	key.release()
	key.process_mode = Node.PROCESS_MODE_INHERIT

	await _client_appear().finished
	await _patron_appear().finished
	_is_transitioning = false


func _change_to_next_client() -> void:
	client.texture = client_list[_current_client].default
	client_satisfied.texture = client_list[_current_client].satisfied
	client_satisfied.modulate = Color.TRANSPARENT
	_client_appear()


func _client_transition_to_happy() -> Tween:
	var tween := create_tween()
	tween.set_trans(transition_curve)
	tween.tween_property(client_satisfied, "modulate", Color.WHITE, happy_transition_time)
	return tween


func _client_appear() -> Tween:
	var tween := create_tween()
	tween.set_trans(transition_curve)
	tween.tween_property(client, "modulate", Color.WHITE, appear_transition_time)
	return tween


func _client_disappear() -> Tween:
	var tween := create_tween()
	tween.set_parallel()
	tween.set_trans(transition_curve)
	tween.tween_property(client, "modulate", Color.TRANSPARENT, appear_transition_time)
	tween.tween_property(client_satisfied, "modulate", Color.TRANSPARENT, appear_transition_time)
	return tween


func _patron_appear() -> Tween:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	key.modulate = Color.WHITE
	key.global_position = patron_origin.global_position

	tween.tween_property(key, "global_position", key._original_transform * Vector2.ZERO, appear_transition_time)
	return tween


func _patron_disappear() -> Tween:
	var tween := create_tween()
	tween.set_parallel()
	tween.tween_property(key, "position", key.position + Vector2(0, 1500), appear_transition_time)
	tween.tween_property(key, "modulate", Color.TRANSPARENT, appear_transition_time)

	return tween

func _on_key_grabbed() -> void:
	tutorial_timer.stop()
	$AnimationPlayer.play("RESET")

func _on_key_released() -> void:
	tutorial_timer.start()

func _on_tutorial_timer_timeout() -> void:
	$AnimationPlayer.play("tutorial")
