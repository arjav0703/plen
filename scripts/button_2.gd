extends AnimatedButton

func _ready() -> void:
	super._ready()
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	Global.gametheme = Global.GameTheme.CYBERPUNK
