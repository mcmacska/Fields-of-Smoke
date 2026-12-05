extends Node

var particles_enabled: bool = true

const SETTINGS_PATH = "user://settings.cfg"


func _ready():
	load_settings()


func save_settings():
	var config = ConfigFile.new()
	config.set_value("graphics", "particles_enabled", particles_enabled)
	config.save(SETTINGS_PATH)


func load_settings():
	var config = ConfigFile.new()
	var error = config.load(SETTINGS_PATH)
	if error == OK:
		particles_enabled = config.get_value(
			"graphics",
			"particles_enabled",
			true
		)


func set_particles_enabled(value: bool):
	particles_enabled = value
	save_settings()
