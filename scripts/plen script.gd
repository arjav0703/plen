extends CharacterBody2D

signal crashed

@onready var fly_sprite = $"Fly Sprite"
@onready var collision_polygon: CollisionPolygon2D = $CollisionPolygon2D

@onready var speed_timer = $"Timer"
@onready var camera: Camera2D = $Camera2D

# Highest point of the hitbox, relative to the CollisionPolygon2D node.
var _hitbox_top_local := 0.0

const SPEED := 300
const CRASH_FALL_SPEED = 420.0
const CRASH_FALL_ACCEL = 900.0
var is_crashed := false
var stall_velocity := 100

const TILT_SPEED = deg_to_rad(60)
const MAX_TILT = deg_to_rad(30)

func _ready() -> void:
	velocity.x = SPEED
	for point in collision_polygon.polygon:
		_hitbox_top_local = minf(_hitbox_top_local, point.y)
	fly_sprite.sprite_frames.set_animation_loop("crash", false)
	fly_sprite.animation_finished.connect(_on_animation_finished)
	
	speed_timer.timeout.connect(increment_speed)

func increment_speed() -> void:
	stall_velocity += 2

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

	var plen_rotation = 0
	var tilt_input := Input.get_axis("up", "down")
	var tilt := clampf(fly_sprite.rotation + tilt_input * TILT_SPEED * delta, -MAX_TILT, MAX_TILT)
	_set_tilt(tilt)
	
	velocity.y = sin(fly_sprite.rotation) * SPEED * 2

	if Input.is_action_pressed("right"):
		fly_sprite.play("default")
	else:
		fly_sprite.stop()


	if Input.is_action_pressed("right"):
		velocity.x += 7
	elif Input.is_action_pressed("left"):
		velocity.x += -10
	else:
		velocity.x += -1.5

	if velocity.x < stall_velocity:
		velocity.y += 400
		_set_tilt(move_toward(fly_sprite.rotation, MAX_TILT, TILT_SPEED * delta))
		if velocity.x < 1:
			velocity.x = 0

	var view_top := camera.get_screen_center_position().y - get_viewport_rect().size.y / camera.zoom.y / 2.0
	var plane_top := collision_polygon.global_position.y + _hitbox_top_local
	if plane_top <= view_top and velocity.y < 0:
		velocity.y = 0

	move_and_slide()

	if get_slide_collision_count() > 0:
		crash()
