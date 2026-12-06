extends Node

enum GameTheme {SKY, CYBERPUNK}

signal theme_changed(theme: GameTheme)

var _gametheme: GameTheme = GameTheme.SKY

var game_started := false

var gametheme: GameTheme:
	get:
		return _gametheme
	set(value):
		if _gametheme == value:
			return
		_gametheme = value
		theme_changed.emit(value)
