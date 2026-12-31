extends BaseWeapon

func _init():
	item_slot = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	accuracy = 0.01
	damage = 25
	fire_rate = 0.5
	reload_speed = 4.0
	current_ammo = 1
	clip_max_ammo = 1
	full_ammo = 100
	# recoil
	recoil_distance = -0.4
	recoil_speed = 20.0
	return_speed = 10.0
	# position
	hip_position = Vector3(0.2, 0.37, -0.25)
	ads_position = Vector3(0, 0.482, -0.12)
	wielder = get_parent()


func trigger_pressed(camera_trans: Transform3D):
	primary_action(camera_trans)
