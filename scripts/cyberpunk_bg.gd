extends Sprite2D

func update_sprite(gametheme: Global.GameTheme):
	if gametheme == Global.GameTheme.CYBERPUNK:
		visible = true
	else:
		visible = false


func _ready() -> void:
	Global.theme_changed.connect(update_sprite)
	update_sprite(Global.gametheme)
