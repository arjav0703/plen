extends Sprite2D

var sky_texture = preload("res://assets/sky.png")
var cyberpunk_texture = preload("res://assets/cyberpunkparallax.png")



func update_sprite(gametheme: Global.GameTheme):
	if gametheme == Global.GameTheme.SKY:
		texture = sky_texture
	else:
		texture = cyberpunk_texture


func _ready() -> void:
	Global.theme_changed.connect(update_sprite)
	update_sprite(Global.gametheme)
