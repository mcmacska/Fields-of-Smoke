extends CanvasLayer

const map_selector: String = "res://scenes/screens/map_selector_menu.tscn"
const settings: String = "res://scenes/screens/settings_menu.tscn"

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(map_selector)
	

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file(settings)


func _on_quit_pressed() -> void:
	get_tree().quit()
