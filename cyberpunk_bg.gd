extends Sprite2D

func update_sprite(gametheme: Global.GameTheme):
	if gametheme == Global.GameTheme.CYBERPUNK:
		visible = true
	else:
		visible = false


func _physics_process(delta: float) -> void:
	update_sprite(Global.gametheme)
