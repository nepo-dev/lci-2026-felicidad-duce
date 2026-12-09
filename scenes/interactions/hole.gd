@tool
extends Area2D

signal finished

@export var radius: float = 200:
	set(value):
		if not is_node_ready():
			await ready
		shape.radius = value
		radius = value

@onready var shape: CircleShape2D = $CollisionShape2D.shape


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
	finished.emit()
