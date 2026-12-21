extends Camera2D


@export var level_horizon_y: float = 324.0 

func _ready():
	top_level = true
	#global_position.y = level_horizon_y
	
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	
	ignore_rotation = false # Required so Camera2D actually rotates the viewport
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 1.0
	_noise.seed = randi()
	_base_offset = offset
	_base_rotation_deg = rotation_degrees

func _physics_process(_delta):
	if get_parent():
		global_position.x = get_parent().global_position.x + 550


@export_group("Handheld Drift")
@export var drift_speed: float = 0.8
@export var offset_amplitude: Vector2 = Vector2(10.0, 10.0)
@export var rotation_amplitude_deg: float = 0.7

@export_group("Impact Shake")
@export var shake_offset_max: Vector2 = Vector2(60.0, 50.0)
@export var shake_rotation_max_deg: float = 4.0
@export var trauma_decay: float = 1.6

var _noise := FastNoiseLite.new()
var _time: float = 0.0
var _trauma: float = 0.0
var _base_offset: Vector2
var _base_rotation_deg: float


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

func _process(delta: float) -> void:
	_time += delta * drift_speed
	_trauma = maxf(_trauma - trauma_decay * delta, 0.0)
	var shake := _trauma * _trauma

	var nx := _noise.get_noise_2d(_time, 1.3)
	var ny := _noise.get_noise_2d(_time, 17.7)
	var nr := _noise.get_noise_2d(_time, 43.1)

	var total_offset := Vector2(
		nx * (offset_amplitude.x + shake * shake_offset_max.x),
		ny * (offset_amplitude.y + shake * shake_offset_max.y)
	)
	offset = _base_offset + total_offset
	rotation_degrees = _base_rotation_deg + nr * (rotation_amplitude_deg + shake * shake_rotation_max_deg)
