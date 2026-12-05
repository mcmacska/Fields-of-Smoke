extends CanvasLayer

@onready var particles_button = %ParticlesCheckButton

func _ready():
	particles_button.button_pressed = GlobalSettings.particles_enabled

const main_menu: String = "res://scenes/screens/main_menu.tscn"

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(main_menu)


func _on_particles_check_button_toggled(toggled_on: bool) -> void:
	GlobalSettings.set_particles_enabled(toggled_on)
