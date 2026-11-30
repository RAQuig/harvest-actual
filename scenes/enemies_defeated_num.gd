extends RichTextLabel

@onready var textBox = $"."

func _ready() -> void:
	textBox.text = (str(Autobus.enemiesDefeated))
