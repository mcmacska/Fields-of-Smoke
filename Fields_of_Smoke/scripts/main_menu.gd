extends CanvasLayer

const main_game: String = "res://scenes/screens/main_game.tscn"
const settings: String = "res://scenes/screens/settings_menu.tscn"

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(main_game)
	

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file(settings)


func _on_quit_pressed() -> void:
	get_tree().quit()
