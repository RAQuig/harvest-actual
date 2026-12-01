extends CharacterBody2D

@onready var interactArea: Area2D = $Area2D
@onready var animatedSprite: AnimatedSprite2D = $AnimatedSprite2D

var player_in_range: bool = false
var dialogue_step: int = 0

func _ready() -> void:
	if not interactArea.body_entered.is_connected(_on_area_2d_body_entered):
		interactArea.body_entered.connect(_on_area_2d_body_entered)
	if not interactArea.body_exited.is_connected(_on_area_2d_body_exited):
		interactArea.body_exited.connect(_on_area_2d_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and player_in_range:
		_interacted(Autobus.currentQuestPlayer)

func _interacted(questNum: float) -> void:
	if Autobus.player == null:
		return

	var GUI = Autobus.player.get_node_or_null("%GUI")
	var NPCText: RichTextLabel = Autobus.player.get_node_or_null("%RichTextLabel2")

	if GUI == null or NPCText == null:
		return

	# Prerequisite Check: Must have finished Quest 1
	if not Autobus.quest1Complete:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "Finish Quest 1 first before talking to me!\n\n' Press E to leave '"
			dialogue_step = 1
		else:
			GUI.visible = false
			dialogue_step = 0
		return

	# Check if Quest 2 is already marked complete
	if Autobus.quest2Complete:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "Thanks again for helping me with those monsters!\n\n' Press E to leave '"
			dialogue_step = 1
		else:
			GUI.visible = false
			dialogue_step = 0
		return

	# Quest 2 Initial Conversation
	if questNum == 2.0:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "I heard you helped out the village!\nThink you can defeat 20 more monsters for me?\n\n' Press E to continue '"
			dialogue_step = 1
		elif dialogue_step == 1:
			if Autobus.enemiesDefeated >= 20:
				NPCText.text = "You already did that!? Thanks!\n\n\n' Press E to leave '"
				dialogue_step = 3
			else:
				NPCText.text = "Thank you! Good luck out there!\n\n\n' Press E to leave '"
				dialogue_step = 2
		elif dialogue_step == 2:
			Autobus.currentQuestPlayer = 2.1
			Autobus.quest2progressORIGINAL = Autobus.enemiesDefeated
			GUI.visible = false
			dialogue_step = 0
		elif dialogue_step == 3:
			Autobus.quest2Complete = true
			Autobus.currentQuestPlayer = 3.0
			GUI.visible = false
			dialogue_step = 0

	# Quest 2 In Progress
	elif questNum == 2.1:
		var questProgress2 = Autobus.enemiesDefeated - Autobus.quest2progressORIGINAL
		if questProgress2 >= 20:
			if dialogue_step == 0:
				GUI.visible = true
				NPCText.text = "Amazing work! You beat all 20!\n\n' Press E to leave '"
				dialogue_step = 1
			else:
				Autobus.quest2Complete = true
				Autobus.currentQuestPlayer = 3.0
				GUI.visible = false
				dialogue_step = 0
		else:
			if dialogue_step == 0:
				GUI.visible = true
				NPCText.text = "You haven't beat 20 enemies yet. Come back when you have.\n\n' Press E to leave '"
				dialogue_step = 1
			else:
				GUI.visible = false
				dialogue_step = 0

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == Autobus.player:
		player_in_range = true
		var interactText = Autobus.player.get_node_or_null("%InteractText")
		if interactText:
			interactText.visible = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == Autobus.player:
		player_in_range = false
		dialogue_step = 0
		var interactText = Autobus.player.get_node_or_null("%InteractText")
		if interactText:
			interactText.visible = false
		if Autobus.player:
			var GUI = Autobus.player.get_node_or_null("%GUI")
			if GUI:
				GUI.visible = false
