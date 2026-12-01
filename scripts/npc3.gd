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

	# Prerequisite Check: Must have finished Quests 1 and 2
	if not Autobus.quest1Complete or not Autobus.quest2Complete:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "You need to finish Quests 1 and 2 before I can help you!\n\n' Press E to leave '"
			dialogue_step = 1
		else:
			GUI.visible = false
			dialogue_step = 0
		return

	# Check if Quest 3 is already marked complete
	if Autobus.quest3Complete:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "You've done everything we asked! Thank you, hero!\n\n' Press E to leave '"
			dialogue_step = 1
		else:
			GUI.visible = false
			dialogue_step = 0
		return

	# Quest 3 Initial Conversation
	if questNum == 3.0:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "You're unstoppable! Think you can clear out 30 monsters for our final push?\n\n' Press E to continue '"
			dialogue_step = 1
		elif dialogue_step == 1:
			if Autobus.enemiesDefeated >= 30:
				NPCText.text = "You already did that!? Thanks!\n\n\n' Press E to leave '"
				dialogue_step = 3
			else:
				NPCText.text = "We're counting on you!\n\n\n' Press E to leave '"
				dialogue_step = 2
		elif dialogue_step == 2:
			Autobus.currentQuestPlayer = 3.1
			Autobus.quest3progressORIGINAL = Autobus.enemiesDefeated
			GUI.visible = false
			dialogue_step = 0
		elif dialogue_step == 3:
			Autobus.quest3Complete = true
			Autobus.currentQuestPlayer = 4.0
			GUI.visible = false
			dialogue_step = 0

	# Quest 3 In Progress
	elif questNum == 3.1:
		var questProgress3 = Autobus.enemiesDefeated - Autobus.quest3progressORIGINAL
		if questProgress3 >= 30:
			if dialogue_step == 0:
				GUI.visible = true
				NPCText.text = "Incredible! The entire region is finally safe!\n\n' Press E to leave '"
				dialogue_step = 1
			else:
				Autobus.quest3Complete = true
				Autobus.currentQuestPlayer = 4.0
				GUI.visible = false
				dialogue_step = 0
		else:
			if dialogue_step == 0:
				GUI.visible = true
				NPCText.text = "You haven't beat 30 enemies yet. Come back when you have.\n\n' Press E to leave '"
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
