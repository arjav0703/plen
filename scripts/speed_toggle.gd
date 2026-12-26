extends CheckButton

func _ready() -> void:
	set_pressed_no_signal(Global.show_speed)
	pressed.connect(Global.toggle_speed)
