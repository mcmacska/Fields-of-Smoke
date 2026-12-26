extends BaseHelper

class_name BaseAttack

const AIM_DOT_THRESHOLD := 0.98480775

func weapon_shooting():
	if weapon.full_ammo < 1:
		return
	
	if weapon.current_ammo < 1:
		weapon.reload()
	else:
		weapon.primary_action(muzzle.global_transform)


#func is_aiming_at_target(target: Node3D) -> bool:
	#var dir = target.global_position - global_position
	#if dir.length_squared() < 0.000001:
		#return false
	#
	#var to_target = dir.normalized()
	#var forward = -global_transform.basis.z
	#var dot = forward.dot(to_target)
	#
	##10 degrees tolerance
	#return dot > cos(deg_to_rad(10.0))
	
#func is_aiming_at_target(enemy: Node3D) -> bool:
	#var dir := enemy.global_position - global_position
	#var distance_squared := dir.length_squared()
#
	#if distance_squared < 0.000001:
		#return false
	#
	#return -global_basis.z.dot(dir) > AIM_DOT_THRESHOLD * sqrt(distance_squared)


func is_aiming_at_target(enemy: Node3D) -> bool:
	var dir := enemy.global_position - global_position
	var dot := -global_basis.z.dot(dir)

	if dot <= 0.0:
		return false

	return dot * dot > AIM_DOT_THRESHOLD * AIM_DOT_THRESHOLD * dir.length_squared()


#func rotate_towards_old(dir: Vector3, delta: float) -> void:
	#if dir.length_squared() < 0.000001:
		#return
	#var target_rotation := Basis.looking_at(dir, Vector3.UP).get_rotation_quaternion()
	#var current_rotation := global_basis.get_rotation_quaternion()
	#var weight := clampf(5.0 * delta, 0.0, 1.0)
	#global_basis = Basis(current_rotation.slerp(target_rotation, weight))


func rotate_towards(dir: Vector3, delta: float) -> void:
	if dir.length_squared() < 0.000001:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	global_rotation.y = lerp_angle(
		global_rotation.y,
		target_yaw,
		clampf(5.0 * delta, 0.0, 1.0)
	)
	

func take_damage(amount):
	health -= amount
	health_changed.emit(health, max_health)
	
	if health <= 0:
		died.emit()


func heal(amount):
	health += amount
	if health > max_health:
		health = max_health
	
	health_changed.emit(health, max_health)
