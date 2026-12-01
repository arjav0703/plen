extends Sprite2D

var sky_texture = preload("res://sky.png")
var cyberpunk_texture = preload("res://cyberpunkparallax.png")



func update_sprite(gametheme: Global.GameTheme):
	if gametheme == Global.GameTheme.SKY:
		texture = sky_texture
	else:
		texture = cyberpunk_texture


func _physics_process(delta: float) -> void:
	update_sprite(Global.gametheme)
