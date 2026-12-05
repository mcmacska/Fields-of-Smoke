extends Node3D
@onready var debris = $Debris
@onready var sound = $Sound

func explode():
	debris.emitting = true
	sound.play()
	await get_tree().create_timer(0.8).timeout
	queue_free()
