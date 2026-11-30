extends RichTextLabel

@onready var textBox: RichTextLabel = $"."
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	textBox.add_theme_color_override("red", "#f20004")
	
