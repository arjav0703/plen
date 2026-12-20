extends CharacterBody2D

signal crashed

@onready var fly_sprite = $"Fly Sprite"
@onready var collision_polygon: CollisionPolygon2D = $CollisionPolygon2D

@onready var speed_timer = $"Timer"

const SPEED := 300
const CRASH_FALL_SPEED = 420.0
const CRASH_FALL_ACCEL = 900.0
var is_crashed := false
var stall_velocity := 100

func _ready() -> void:
	velocity.x = SPEED
	fly_sprite.sprite_frames.set_animation_loop("crash", false)
	fly_sprite.animation_finished.connect(_on_animation_finished)
	
	speed_timer.timeout.connect(increment_speed)

func increment_speed() -> void:
	stall_velocity += 10

func _set_tilt(angle: float) -> void:
	fly_sprite.rotation = angle
	collision_polygon.rotation = angle

@onready var crash_sound = $"Crash Sound"
@onready var over_sound = $"Over Sound"
@onready var bg_music = $"../bg music"

func crash() -> void:
	if is_crashed:
		return

	is_crashed = true
	velocity = Vector2(max(velocity.x * 0.25, 60), CRASH_FALL_SPEED * 0.3)
	_set_tilt(deg_to_rad(12))

	fly_sprite.play("crash")
	bg_music.stop()
	crash_sound.play()
	over_sound.play()
	await get_tree().create_timer(1).timeout
	crashed.emit()

func _on_animation_finished() -> void:
	if fly_sprite.animation == "crash":
		fly_sprite.frame = fly_sprite.sprite_frames.get_frame_count("crash") - 1
		fly_sprite.pause()


func _physics_process(delta: float) -> void:
	if is_crashed:
		velocity.y = min(velocity.y + CRASH_FALL_ACCEL * delta, CRASH_FALL_SPEED)
		velocity.x = move_toward(velocity.x, 0, 120 * delta)
		_set_tilt(move_toward(fly_sprite.rotation, deg_to_rad(35), deg_to_rad(90) * delta))
		move_and_slide()
		return

	var plen_rotation = PI / 8
	if Input.is_action_pressed("ui_up"):
		_set_tilt(-plen_rotation)
	elif Input.is_action_pressed("ui_down"):
		_set_tilt(plen_rotation)
	else:
		_set_tilt(0.0)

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

	if velocity.x < stall_velocity:
		velocity.y += 250
		if velocity.x < 1:
			velocity.x = 0
	

	move_and_slide()

	if get_slide_collision_count() > 0:
		crash()
