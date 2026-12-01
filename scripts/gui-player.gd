extends Control

@onready var quest1text : RichTextLabel = $%Q1
@onready var quest2text : RichTextLabel = $%Q2
@onready var quest3text : RichTextLabel = $%Q3
@onready var GUI = $'.'
var isTrackerOpen : bool = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("tracker") and isTrackerOpen == false:
		if Autobus.quest1Complete == true:
			quest1text.add_theme_color_override("default_color", Color("#00FF00"))
			quest1text.text = "COMPLETE"
		if Autobus.quest2Complete == true:
			quest2text.add_theme_color_override("default_color", Color("#00FF00"))
			quest2text.text = "COMPLETE"
		if Autobus.quest3Complete == true:
			quest3text.add_theme_color_override("default_color", Color("#00FF00"))
			quest3text.text = "COMPLETE"
		
		GUI.visible = true
		isTrackerOpen = true
	elif Input.is_action_just_pressed("tracker") and isTrackerOpen == true:
		GUI.visible = false
		isTrackerOpen = false
