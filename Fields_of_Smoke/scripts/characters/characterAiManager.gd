extends Node3D

class_name CharacterAiManager

var target
var bases: Array[Node]

var selected_base: Node3D

@export var friends_group_name: String = ""
@export var enemies_group_name: String = ""

# spawn
@export var characters: Array[Node3D] = []
@export var character: PackedScene
@export var spawn_count: int = 4
@export var spawn_radius: float = 8.0

# movement
@export var squad_speed := 10.0
@export var formation_spacing: float = 2.0
@export var formation_columns: int = 3
var formation_offsets: Array[Vector3] = []

# navigation
@export var nav_agent_3d: NavigationAgent3D
var NAV_TIME: float = randf_range(1.5, 1.7)
var nav_timer: float = NAV_TIME

# attack
var WAIT_TIME_BEFORE_ATTACK: float = randf_range(0.2, 0.3)
var VISION_TIME: float = randf_range(0.25, 0.5)
var CAPTURE_TIME: float = randf_range(0.1, 0.2)
var wait_timer: float = WAIT_TIME_BEFORE_ATTACK
var vision_timer = VISION_TIME
var capture_timer = CAPTURE_TIME

#var fall_speed: float = 0.0

#var is_dead = false
#signal died()

func _ready():
	bases = get_tree().get_nodes_in_group("capture_points")
	for i in range(spawn_count):
		initCharacter()
	initialize_formation()


func _input(event):
	pass


func _process(delta):
	nav_timer -= delta
	capture_timer -= delta
	

func _physics_process(delta: float) -> void:
	if capture_timer <= 0.0:
		selected_base = get_closest_base()
		capture_timer = CAPTURE_TIME
	capture(delta)

func capture(delta):
	if not selected_base:
		return
	# Update navigation target periodically
	if nav_timer <= 0.0:
		nav_timer = NAV_TIME
		set_target(selected_base.global_position)
		nav_agent_3d.target_position = selected_base.global_position
	
	if nav_agent_3d.is_navigation_finished():
		#velocity = Vector3.ZERO
		return
	# stop when close enough
	if global_position.distance_squared_to(selected_base.global_position) < 4.0:
		return
	var next_position: Vector3 = nav_agent_3d.get_next_path_position()
	set_characters_next_position(next_position)
	var dir: Vector3 = global_position.direction_to(next_position)
	global_position += dir * squad_speed * delta


func get_closest_base() -> Node3D:
	var closest = null
	var min_dist = INF
	print("get_closest_base")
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


func set_characters_next_position(position: Vector3) -> void:
	for i in range(characters.size()):
		var c = characters[i]
		if !is_instance_valid(c):
			characters.pop_at(i)
			return
		#var offset = formation_offsets[i]
		#characters[i].target_position = next_position + offset
		c.next_position = position + formation_offsets[i]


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


func initCharacter():
	var characterNode: Node3D = character.instantiate()
	add_child(characterNode)
	characters.append(characterNode)
	
	var angle = randf() * TAU
	var distance = sqrt(randf()) * spawn_radius

	var offset = Vector3(
		cos(angle) * distance,
		0,
		sin(angle) * distance
	)

	characterNode.global_position = global_position + offset


func initialize_formation():
	formation_offsets.clear()

	for i in range(characters.size()):
		var row = i / formation_columns
		var col = i % formation_columns

		var offset = Vector3(
			(col - (formation_columns - 1) / 2.0) * formation_spacing,
			0.0,
			row * formation_spacing
		)

		formation_offsets.append(offset)


#func update_formation(corridor_width: float):
	#if corridor_width < 3.0:
		#generate_column_formation()
	#else:
		#generate_grid_formation()


func set_target(target_position: Vector3):
	print("target_position: ", target_position)
	nav_agent_3d.target_position = target_position
