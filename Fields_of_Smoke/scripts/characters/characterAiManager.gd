extends Node3D

class_name CharacterAiManager

var target
var bases: Array[Node]

var selected_base: Node3D

@export var friends_group_name: String = ""
@export var enemies_group_name: String = ""

# spawn
@export var character: PackedScene
@export var spawn_count: int = 4
@export var spawn_radius: float = 8.0

# movement
@export var squad_speed := 4.0
@export var formation_spacing := 2.0

# navigation
@export var nav_agent_3d: NavigationAgent3D
var NAV_TIME: float = randf_range(1.5, 1.7)
var nav_timer: float = NAV_TIME

#var fall_speed: float = 0.0

#var is_dead = false
#signal died()

func _ready():
	bases = get_tree().get_nodes_in_group("capture_points")
	for i in range(spawn_count):
		initCharacter()


func _input(event):
	pass


func _process(delta):
	pass


func _physics_process(delta: float) -> void:
	pass


func capture(delta):
	if not selected_base:
		return
	if nav_agent_3d.is_navigation_finished():
		#velocity = Vector3.ZERO
		return
	# tell navigation agent where we want to go
	if nav_timer > 0.0:
		return
			
	nav_timer = NAV_TIME
	set_target(selected_base.global_position)
	
	# stop when close enough
	if global_position.distance_squared_to(selected_base.global_position) < 4.0:
		#velocity = Vector3.ZERO
		return
	# Navigation is finished / no path available.

	# get the next point along the navigation path.
	var next_position: Vector3 = nav_agent_3d.get_next_path_position()
	# move toward that point instead of directly toward base.
	var dir: Vector3 = global_position.direction_to(next_position)

	#velocity = dir * speed


func get_closest_base() -> Node3D:
	var closest = null
	var min_dist = INF
	for b in bases:
		if not is_instance_valid(b):
			continue
		
		# optional: skip already owned bases
		if b.base_owner == friends_group_name:
			continue
		
		var dist = global_position.distance_squared_to(b.global_position)
		if dist < min_dist:
			min_dist = dist
			closest = b
	
	return closest


#func get_closest_target():
	##var closest: Node3D = null
	##var closest_distance = INF
	#var candidates: Array = []
	#
	#for t in targets:
		#if not is_instance_valid(t):
			#continue
#
		#var dist := global_position.distance_squared_to(t.global_position)
		#candidates.append({
			#"target": t,
			#"distance": dist
		#})
		#
	## sort closest to furthest
	#candidates.sort_custom(func(a, b):
		#return a.distance < b.distance
	#)
	#
	## check visibility in distance order
	#for candidate in candidates:
		#var t: Node3D = candidate.target
		#if create_ray(t):
			#return t


func initCharacter() -> void:
	var characterNode: Node3D = character.instantiate()
	add_child(characterNode)
	
	var angle = randf() * TAU
	var distance = sqrt(randf()) * spawn_radius

	var offset = Vector3(
		cos(angle) * distance,
		0,
		sin(angle) * distance
	)

	characterNode.global_position = global_position + offset


func set_target(target_position: Vector3):
	nav_agent_3d.target_position = target_position
