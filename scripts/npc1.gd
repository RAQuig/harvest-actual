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

	# Check if Quest 1 is already marked complete
	if Autobus.quest1Complete:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "Thanks again for clearing out those monsters! The village is safe now.\n\n' Press E to leave '"
			dialogue_step = 1
		else:
			GUI.visible = false
			dialogue_step = 0
		return

	# Quest 1 Initial Conversation
	if questNum == 1.0 or questNum == 0.0:
		if dialogue_step == 0:
			GUI.visible = true
			NPCText.text = "Hello traveller!\nCould I ask a favour of you? I'm scared to leave the village.\nThere's monsters out there!\n\nCan you kill some of them for me?\n\n' Press E to continue '"
			dialogue_step = 1
		elif dialogue_step == 1:
			# Check if the player already defeated 10+ enemies before talking to the NPC
			if Autobus.enemiesDefeated >= 10:
				NPCText.text = "You already did that!? Thanks!\n\n\n' Press E to leave '"
				dialogue_step = 3
			else:
				NPCText.text = "Thank you!\n\n\n' Press E to leave '"
				dialogue_step = 2
		elif dialogue_step == 2:
			# Standard quest start
			Autobus.currentQuestPlayer = 1.1
			Autobus.quest1progressORIGINAL = Autobus.enemiesDefeated
			GUI.visible = false
			dialogue_step = 0
		elif dialogue_step == 3:
			# Instant quest completion
			Autobus.quest1Complete = true
			Autobus.currentQuestPlayer = 2.0
			GUI.visible = false
			dialogue_step = 0

	# Quest 1 In Progress
	elif questNum == 1.1:
		var questProgress1 = Autobus.enemiesDefeated - Autobus.quest1progressORIGINAL
		if questProgress1 >= 10:
			if dialogue_step == 0:
				GUI.visible = true
				NPCText.text = "Thank you! Now I can live in peace.\n\n' Press E to leave '"
				dialogue_step = 1
			else:
				Autobus.quest1Complete = true
				Autobus.currentQuestPlayer = 2.0
				GUI.visible = false
				dialogue_step = 0
		else:
			if dialogue_step == 0:
				GUI.visible = true
				NPCText.text = "You haven't beat 10 enemies yet. Come back when you have.\n\n'Press E to leave'"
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
