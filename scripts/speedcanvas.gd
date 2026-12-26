extends RichTextLabel

@onready var player: CharacterBody2D = $"../../../Plen Body 2D"


func _ready() -> void:
	Global.speed_toggle.connect(_update_visibility)
	#Global.game_started_signal.connect(_update_visibility)
	_update_visibility()

func _process(_delta: float) -> void:
	if visible and is_instance_valid(player):
		text = "Speed: %d" % int(player.velocity.x)

func _update_visibility() -> void:
	visible = Global.show_speed
	if visible and is_instance_valid(player):
		text = "Speed: %d" % int(player.velocity.x)
