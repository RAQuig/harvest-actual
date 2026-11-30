extends Control

func _on_info_pressed() -> void:
	get_tree().change_scene_to_file("res://about.tscn")


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")
