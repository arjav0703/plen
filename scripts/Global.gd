extends Node

enum GameTheme {SKY, CYBERPUNK}

signal theme_changed(theme: GameTheme)

var _gametheme: GameTheme = GameTheme.SKY

var game_started := false

var score := 0
signal score_changed(new_score: int)

func add_score(amount: int = 1) -> void:
	score += amount
	score_changed.emit(score)

func reset_score() -> void:
	score = 0
	score_changed.emit(score)

var gametheme: GameTheme:
	get:
		return _gametheme
	set(value):
		if _gametheme == value:
			return
		_gametheme = value
		theme_changed.emit(value)
