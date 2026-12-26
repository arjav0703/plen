extends Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if not Global.game_started:
		return

	if event.is_action_pressed("esc"):
		get_tree().paused = not get_tree().paused
		Global.settings_active = get_tree().paused
		get_viewport().set_input_as_handled()
