extends CheckButton

func _ready() -> void:
	set_pressed_no_signal(Global.show_hud)
	pressed.connect(Global.toggle_hud)
