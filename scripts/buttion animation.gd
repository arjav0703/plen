class_name AnimatedButton
extends TextureButton


var tween: Tween

func _ready() -> void:
	pivot_offset = size / 2.0
	
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)

func _on_button_down() -> void:
	_animate_button(Vector2(0.9, 0.9), -3.0) # Shrink slightly and tilt

func _on_button_up() -> void:
	_animate_button(Vector2(1.0, 1.0), 0.0)  # Return to normal

func _animate_button(target_scale: Vector2, target_rotation: float) -> void:
	if tween and tween.is_running():
		tween.kill()
		
	tween = create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(self, "scale", target_scale, 0.1)
	tween.tween_property(self, "rotation_degrees", target_rotation, 0.1)
