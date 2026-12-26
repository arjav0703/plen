extends Node

enum GameTheme {SKY, CYBERPUNK}

signal theme_changed(theme: GameTheme)

var _gametheme: GameTheme = GameTheme.SKY

var game_started := false
var settings_active := false
var show_speed := false

signal game_started_signal()

signal speed_toggle()


func toggle_speed() -> void:
	show_speed = !show_speed
	#print(show_speed)
	speed_toggle.emit()

var score := 0
signal score_changed(new_score: int)

var lifetime: float = 0.0
signal lifetime_changed(new_lifetime: float)

func lifetime_on_timer() -> void:
	if lifetime > 0.0:
		lifetime = maxf(0.0, lifetime - 0.1)
		lifetime_changed.emit(lifetime)


var activation_sound := AudioStreamPlayer.new()

func _ready() -> void:
	var lifetime_timer := Timer.new()
	lifetime_timer.wait_time = 0.1
	lifetime_timer.timeout.connect(lifetime_on_timer)
	add_child(lifetime_timer)
	lifetime_timer.start()

	add_child(activation_sound)
	activation_sound.stream = preload("res://assets/sound/denielcz-click-463080.mp3")


func add_lifetime(amount: float = 5.0) -> void:
	activation_sound.play()
	lifetime += amount
	lifetime_changed.emit(lifetime)

func lifetime_on_crash() -> void:
	lifetime = 0
	lifetime_changed.emit(lifetime)
	

func add_score(amount: int = 1) -> void:
	score += amount
	score_changed.emit(score)

func reset_score() -> void:
	score = 0
	score_changed.emit(score)

func reset_lifetime() -> void:
	lifetime = 0.0
	lifetime_changed.emit(lifetime)

var gametheme: GameTheme:
	get:
		return _gametheme
	set(value):
		if _gametheme == value:
			return
		_gametheme = value
		theme_changed.emit(value)
