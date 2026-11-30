extends Control

func _on_restart_pressed() -> void:
	get_tree().change_scene_to_file("res://game.scn")


func _on_quit_pressed() -> void:
	print("Qutting...")
	get_tree().quit()
