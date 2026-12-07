extends TextureButton

signal restart_requested

func _ready() -> void:
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	restart_requested.emit()
