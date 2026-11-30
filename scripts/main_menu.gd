extends Control


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://how2play.tscn")


func _on_setting_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_about_pressed() -> void:
	get_tree().change_scene_to_file("res://mit.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
