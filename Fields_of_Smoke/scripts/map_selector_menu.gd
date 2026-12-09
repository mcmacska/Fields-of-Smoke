extends CanvasLayer

const main_game: String = "res://scenes/screens/main_game.tscn"
const main_menu: String = "res://scenes/screens/main_menu.tscn"

var selected_map: String = "res://scenes/screens/main_game.tscn"

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(selected_map)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(main_menu)


func _on_map_1_pressed() -> void:
	selected_map = "res://scenes/screens/main_game.tscn"


func _on_map_2_pressed() -> void:
	selected_map = "res://scenes/screens/map_2.tscn"


func _on_map_3_pressed() -> void:
	selected_map = "res://scenes/screens/map_3.tscn"


func _on_test_pressed() -> void:
	selected_map = "res://scenes/screens/test_game.tscn"
