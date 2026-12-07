extends TextureButton

func _ready() -> void:
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	Global.gametheme = Global.GameTheme.CYBERPUNK
