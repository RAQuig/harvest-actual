extends Label

func _ready() -> void:
	# Create a tween to animate position and opacity
	var tween = create_tween().set_parallel(true)
	
	# Float upward by 40 pixels over 0.6 seconds
	tween.tween_property(self, "position", position + Vector2(0, -40), 0.6)
	
	# Fade out alpha transparency to 0
	tween.tween_property(self, "modulate:a", 0.0, 0.6)
	
	# Delete the label when the animation finishes
	tween.chain().tween_callback(queue_free)

func set_text_value(value: String, is_healing: bool) -> void:
	text = value
	if is_healing:
		modulate = Color(0, 1, 0) # Bright green for healing
	else:
		modulate = Color(1, 0, 0) # Red for damage
