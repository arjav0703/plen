extends AnimatedButton

@export var frame_dir: String = "res://assets/settingicon_frames"
@export var frame_count: int = 26
@export var fps: float =26.0

var _frames: Array[Texture2D] = []
var _playing := false
var _frame_index := 0
var _elapsed := 0.0

func _ready() -> void:
	super._ready()
	_load_frames()
	mouse_entered.connect(_on_mouse_enter)
	mouse_exited.connect(_on_mouse_exit)
	pressed.connect(_on_pressed)
	

func _on_pressed() -> void:
	Global.settings_active = !Global.settings_active
	print("settings active: {a}".format({"a": Global.settings_active}))

func _load_frames() -> void:
	_frames.clear()
	for i in range(frame_count):
		var path := "%s/frame_%02d.png" % [frame_dir, i]
		var tex := load(path)
		if tex is Texture2D:
			_frames.append(tex)
	if not _frames.is_empty():
		texture_normal = _frames[0]

func _on_mouse_enter() -> void:
	if _frames.is_empty():
		return
	_playing = true
	#_frame_index = 0
	_elapsed = 0.0
	texture_normal = _frames[_frame_index]

func _on_mouse_exit() -> void:
	if _frames.is_empty():
		return
	_playing = false
	#_frame_index = 0
	_elapsed = 0.0
	texture_normal = _frames[_frame_index]


func _process(delta: float) -> void:
	if not _playing or _frames.is_empty():
		return
	_elapsed += delta
	var frame_time := 1.0 / maxf(fps, 0.001)
	while _elapsed >= frame_time:
		_elapsed -= frame_time
		_frame_index += 1
		if _frame_index >= _frames.size():
			_playing = false
			_frame_index = 0
			texture_normal = _frames[0]
			return
		texture_normal = _frames[_frame_index]
