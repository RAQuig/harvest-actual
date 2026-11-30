extends Node

const instaKill: int = 9223372036854775807
var enemiesDefeated: int = 0
var XP = 0

signal _enemy_damaged(damage_int: int)
signal _player_damaged(damage_int: int)
signal _enemy_defeated()



func _process(delta: float) -> void:
	if Input.is_action_just_pressed("dev_kill"):
		_kill_player()
		
func _kill_player():
	_player_damaged.emit(instaKill)
	print("Killed with amount of damage: ", instaKill)
	print("You found the secret ending!")
	pass

func trigger_group_bounce_back(impact_position: Vector2, force: float = 400.0) -> void:
	for player in get_tree().get_nodes_in_group("player"):
		if player.has_method("bounce_away_from"):
			player.bounce_away_from(impact_position, force)
			
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("bounce_away_from"):
			enemy.bounce_away_from(impact_position, force)

func enemy_trigger_bounce_back(impact_position: Vector2, force: float = 400.0):
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("bounce_away_from"):
			enemy.bounce_away_from(impact_position, force)
