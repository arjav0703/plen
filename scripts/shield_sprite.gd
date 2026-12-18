extends Sprite2D

func _process(delta: float) -> void:
	if Global.lifetime > 0:
		texture = preload("res://assets/guard fx.png")
	else:
		texture = null
