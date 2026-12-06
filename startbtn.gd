extends TextureButton

signal start_requested


#func _input(event: InputEvent) -> void:
	#if event is InputEventKey:
		#if event.pressed and not event.echo:
			#if (
				#event.keycode == KEY_ENTER
				#or event.keycode == KEY_KP_ENTER
			#):
				#

func _ready() -> void:
	pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	start_requested.emit()
