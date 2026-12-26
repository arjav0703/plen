extends CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pass


func _process(delta: float) -> void:
	if Global.settings_active:
		show()
	else:
		hide()
		
