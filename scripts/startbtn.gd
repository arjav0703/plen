extends TextureButton

signal start_requested

func _ready() -> void:
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	start_requested.emit()
