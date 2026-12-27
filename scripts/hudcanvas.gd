extends RichTextLabel

@onready var player: CharacterBody2D = $"../../../Plen Body 2D"


func _ready() -> void:
	Global.hud_toggle.connect(_update_visibility)
	#Global.game_started_signal.connect(_update_visibility)
	_update_visibility()

func _process(_delta: float) -> void:
	if visible and is_instance_valid(player):
		_update_text()

func _update_visibility() -> void:
	visible = Global.show_hud
	if visible and is_instance_valid(player):
		_update_text()

func _update_text() -> void:
	var speed: float = player.velocity.x
	var stall_speed: float = player.stall_velocity
	if speed > (stall_speed + 100):
		text = "[color=green] Speed: %d [/color]" % int(speed/10)
	elif speed > (stall_speed + 50):
		text = "[color=yellow] Speed: %d [/color]" % int(speed/10)
	else:
		text = "[color=red] Speed: %d [/color]" % int(speed/10)
