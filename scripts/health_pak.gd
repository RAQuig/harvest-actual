extends Node2D

func _ready() -> void:
	Autobus._player_damaged.connect(_damage_player)
	
func _damage_player(body: Node2D):
	Autobus._player_damaged.emit(-10)

func _on_healthPak_touched(body: Node2D):
	if body.name == "CharacterBody2D" or body.is_in_group("Player"):
		if body.has_method("take_damage"):
			# Pass -20 to heal the player (supporting overheal)
			body.take_damage(-20)
		
		queue_free()

var float_text_scene = preload("res://scenes/floating_text.tscn")

func _on_body_entered(body: Node2D) -> void:
	if body.name == "CharacterBody2D" or body.is_in_group("Player"):
		if body.has_method("take_damage"):
			body.take_damage(-20)
			
			# Spawn floating text
			var float_text = float_text_scene.instantiate()
			float_text.global_position = body.global_position + Vector2(-15, -30)
			get_tree().current_scene.add_child(float_text)
			float_text.set_text_value("+20", true)
		
		queue_free()
