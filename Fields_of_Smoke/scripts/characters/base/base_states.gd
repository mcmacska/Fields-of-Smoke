extends BaseAttack

class_name BaseStates

enum State {
	PATROL,
	CHASE,
	ATTACK,
	CAPTURE
}

# navigation
@export var nav_agent_3d: NavigationAgent3D
var NAV_TIME: float = randf_range(1.5, 1.7)
var nav_timer: float = NAV_TIME

#const SMOOTHING_FACTOR: float = 0.1

var current_state = State.PATROL
var current_point_index := 0
var target
var base

# attack
var WAIT_TIME_BEFORE_ATTACK: float = randf_range(0.2, 0.3)
var VISION_TIME: float = randf_range(0.25, 0.5)
var CAPTURE_TIME: float = randf_range(0.5, 1.0)
var wait_timer: float = WAIT_TIME_BEFORE_ATTACK
var vision_timer = VISION_TIME
var caption_timer = CAPTURE_TIME

var ROTATE_TIME: float = randf_range(0.025, 0.05)
var rotate_timer: float = ROTATE_TIME


func update_state(delta):
	nav_timer -= delta
	vision_timer -= delta
	caption_timer -= delta
	if vision_timer <= 0.0:
		target = get_closest_target()
		vision_timer = VISION_TIME
	if caption_timer <= 0.0:
		base = get_closest_base()
		caption_timer = CAPTURE_TIME
	
	# if it can see the target, attack it
	if target:
		if global_position.distance_squared_to(target.global_position) < attack_range:
			current_state = State.ATTACK
		else:
			current_state = State.CHASE
	elif base && should_capture:
		current_state = State.CAPTURE
	else:
		# go back to patrolling
		current_state = State.PATROL
	
	match current_state:
		State.CHASE:
			chase(delta)
		State.ATTACK:
			attack(delta)
		State.CAPTURE:
			capture(delta)
		State.PATROL:
			patrol(delta)


func chase(delta):
	if not target:
		return Vector3.ZERO

	# tell navigation agent where we want to go
	if nav_timer > 0.0:
		return
	
	nav_timer = NAV_TIME
	set_target(target.global_position)
	
	# Navigation is finished / no path available.
	if nav_agent_3d.is_navigation_finished():
		velocity = Vector3.ZERO
		return
	# get the next point along the navigation path.
	var next_position := nav_agent_3d.get_next_path_position()
	# move toward that point instead of directly toward base.
	var dir := global_position.direction_to(next_position)
	
	rotate_timer -= delta
	if rotate_timer <= 0.0:
		rotate_towards(dir, delta)
		rotate_timer = ROTATE_TIME
	
	velocity = dir.normalized() * speed


func attack(delta):
	if not is_instance_valid(target):
		return
		
	if target.is_dead:
		targets.erase(target)
		target = null
		return
	
	# always rotate smoothly
	var dir = target.global_position - global_position
	rotate_timer -= delta
	if rotate_timer <= 0.0:
		rotate_towards(dir, delta)
		rotate_timer = ROTATE_TIME

	velocity = Vector3.ZERO
	
	wait_timer -= delta
	# wait before attacking
	if wait_timer > 0.0:
		return
	
	if is_aiming_at_target(target):
		#weapon_shooting()
		pass
	wait_timer = WAIT_TIME_BEFORE_ATTACK
	

func capture_1(delta):
	if not base:
		return

	if nav_timer > 0.0:
		return

	nav_timer = NAV_TIME
	set_target(base.global_position)
	
	# stop when close enough
	if global_position.distance_squared_to(base.global_position) < 4.0:
		velocity = Vector3.ZERO
		return

	if nav_agent_3d.is_navigation_finished():
		velocity = Vector3.ZERO
		return

	var next_position = nav_agent_3d.get_next_path_position()
	var dir = global_position.direction_to(next_position)

	velocity = dir * speed
	

func capture(delta):
	if not base:
		return
	# tell navigation agent where we want to go
	if nav_timer > 0.0:
		return

	nav_timer = NAV_TIME
	set_target(base.global_position)
	
	# stop when close enough
	if global_position.distance_squared_to(base.global_position) < 4.0:
		velocity = Vector3.ZERO
		return
	# Navigation is finished / no path available.
	if nav_agent_3d.is_navigation_finished():
		velocity = Vector3.ZERO
		return
	# get the next point along the navigation path.
	var next_position: Vector3 = nav_agent_3d.get_next_path_position()
	# move toward that point instead of directly toward base.
	var dir: Vector3 = global_position.direction_to(next_position)
	
	rotate_timer -= delta
	if rotate_timer <= 0.0:
		rotate_towards(dir, delta)
		rotate_timer = ROTATE_TIME

	velocity = dir * speed


func patrol(delta):
	if patrol_points.is_empty():
		return
	
	var patrol_target = patrol_points[current_point_index]
	var dir = (patrol_target.global_position - global_position)
	if dir.length_squared() < 0.000001:
		return # prevent invalid basis
	
	rotate_timer -= delta
	if rotate_timer <= 0.0:
		rotate_towards(dir, delta)
		rotate_timer = ROTATE_TIME
		
	if dir.length() < 5:
		current_point_index = (current_point_index + 1) % patrol_points.size()
		return
	
	velocity = dir.normalized() * speed


func set_target(target_position: Vector3):
	nav_agent_3d.target_position = target_position
