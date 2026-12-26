extends RichTextLabel

func _ready() -> void:
	Global.score_changed.connect(_on_score_changed)
	Global.hud_toggle.connect(_update_visibility)
	_update_visibility()
	#_on_score_changed(Global.score)

func _update_visibility() -> void:
	visible = Global.show_hud
	if visible:
		_on_score_changed(Global.score)

func _on_score_changed(new_score: int) -> void:
	text = "Score: %d" % new_score

#func _on_lifetime_changed(new_lifetime: float) -> void:
	#text = "lifetime: %.1fs" % new_lifetime
