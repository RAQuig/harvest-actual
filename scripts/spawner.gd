extends Node2D

@export var enemy_scene: PackedScene
@onready var timer: Timer = get_node_or_null("Timer")

func _ready() -> void:
	if timer:
		timer.timeout.connect(_on_timer_timeout)
	else:
		print("Error: Timer node is missing from the spawner scene!")

func _on_timer_timeout() -> void:
	if not enemy_scene:
		return
	
	var enemy = enemy_scene.instantiate()
	enemy.global_position = _get_random_offscreen_position()
	get_tree().current_scene.add_child(enemy)

func _get_random_offscreen_position() -> Vector2:
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return global_position
	
	var angle = randf() * TAU
	var distance = randf_range(700, 1000)
	return player.global_position + Vector2(cos(angle), sin(angle)) * distance


func _on_area_2d_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
