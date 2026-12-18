extends RichTextLabel

func _ready() -> void:
	Global.score_changed.connect(_on_score_changed)
	_on_score_changed(Global.score)

	#Global.lifetime_changed.connect(_on_lifetime_changed)
	#_on_lifetime_changed(Global.lifetime)

func _on_score_changed(new_score: int) -> void:
	text = "Score: %d" % new_score

#func _on_lifetime_changed(new_lifetime: float) -> void:
	#text = "lifetime: %.1fs" % new_lifetime
