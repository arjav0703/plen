extends Area2D


const SPEED = 300.0
@export var speed: float = 240.0

func _physics_process(delta: float) -> void:
	global_position.x -= speed * delta
