extends CharacterBody2D

signal crashed

@onready var fly_sprite = $"Fly Sprite"

const SPEED = 300
var is_crashed := false

func _ready() -> void:
	velocity.x = SPEED
	fly_sprite.sprite_frames.set_animation_loop("crash", false)
	fly_sprite.animation_finished.connect(_on_animation_finished)

func crash() -> void:
	if is_crashed:
		return
	is_crashed = true
	velocity = Vector2.ZERO
	fly_sprite.rotation_degrees = 0
	fly_sprite.play("crash")
	crashed.emit()

func _on_animation_finished() -> void:
	if fly_sprite.animation == "crash":
		fly_sprite.frame = fly_sprite.sprite_frames.get_frame_count("crash") - 1
		fly_sprite.pause()

func _physics_process(_delta: float) -> void:
	if is_crashed:
		return

	var plen_rotation = 3.14 / 8
	if Input.is_action_pressed("ui_up"):
		fly_sprite.rotation = -plen_rotation
	elif Input.is_action_pressed("ui_down"):
		fly_sprite.rotation = plen_rotation
	else:
		fly_sprite.rotation_degrees = 0

	if Input.is_action_pressed("ui_right"):
		fly_sprite.play("default")
	else:
		fly_sprite.stop()

	var lift := Input.get_axis("ui_up", "ui_down")
	if lift:
		velocity.y = lift * SPEED
	else:
		velocity.y = move_toward(velocity.y, 0, SPEED)

	if Input.is_action_pressed("ui_right"):
		velocity.x += 7
	elif Input.is_action_pressed("ui_left"):
		velocity.x += -10
	else:
		velocity.x += -1.5

	if velocity.x < 100:
		velocity.y += 250
		if velocity.x < 1:
			velocity.x = 0

	move_and_slide()

	if get_slide_collision_count() > 0:
		crash()
