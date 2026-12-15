extends Sprite2D

@onready var regular_texture = preload("res://assets/ground.png")
@onready var cyberpunk_texture = preload("res://assets/cyberpunk ground.png")

func update_sprite(gametheme: Global.GameTheme):
	if gametheme == Global.GameTheme.SKY:
		texture = regular_texture
	elif gametheme == Global.GameTheme.CYBERPUNK:
		texture = cyberpunk_texture


func _ready() -> void:
	Global.theme_changed.connect(update_sprite)
	update_sprite(Global.gametheme)
