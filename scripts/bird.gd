extends Area2D


@onready var bird_sprite = $"Bird Sprite"
@onready var cyberplen_sprite = $"Cyberplen"
@onready var collision_polygon: CollisionPolygon2D = $CollisionPolygon2D

# The hitbox sits far from this node's origin, so measure its back edge once.
var _hitbox_right_local := 0.0


const SPEED = 300.0

func _ready() -> void:
	for point in collision_polygon.polygon:
		_hitbox_right_local = maxf(_hitbox_right_local, point.x)
	if Global.gametheme == Global.GameTheme.SKY:
		bird_sprite.play("default")
		cyberplen_sprite.visible = false
	else:
		cyberplen_sprite.play("default")
		bird_sprite.visible = false


@export var speed: float = 240.0


func _physics_process(delta: float) -> void:
	global_position.x -= speed * delta

	var camera := get_viewport().get_camera_2d()
	if camera:
		var left_edge := (
			camera.get_screen_center_position().x
			- get_viewport_rect().size.x / camera.zoom.x / 2.0
			- 100.0
		)
		if hitbox_right_x() < left_edge:
			queue_free()


# Global x of the back (rightmost) edge of the hitbox.
func hitbox_right_x() -> float:
	return collision_polygon.global_position.x + _hitbox_right_local
