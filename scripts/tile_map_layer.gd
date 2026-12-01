extends TileMapLayer

@onready var tilemap = $'../TileMapLayer'

func _ready() -> void:
	tilemap.collision_enabled = true

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		tilemap.visible = false
		tilemap.collision_enabled = false


func _on_area_2d_body_exited(body: Node2D) -> void:
	tilemap.visible = true
	tilemap.collision_enabled = true
