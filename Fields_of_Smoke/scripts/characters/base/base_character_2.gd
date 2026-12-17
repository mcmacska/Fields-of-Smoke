extends BaseStates

class_name BaseCharacter2

#var current_target: Node2D = null

var AI_INTERVAL: float = randf_range(1.0, 1.5)
var ai_timer: float = AI_INTERVAL
var ai_elapsed: float = 0.0

@export var stopping_distance: float = 0.5
@export var next_position: Vector3

var distance_check_timer := 0.0
const DISTANCE_CHECK_INTERVAL := 0.5

var push_direction: Vector3 = Vector3()

var player: Node3D

func _ready():
	super()
	init_ray()
	# init player
	player = get_tree().get_first_node_in_group("player")
	#print("Player found: ", is_instance_valid(player))
	

func _process(_delta):
	if is_dead || get_tree().paused:
		return

func _physics_process(delta: float) -> void:
	if is_dead || get_tree().paused:
		return
	
	distance_check_timer -= delta
	
	# Add the gravity
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	elif velocity.y < 0:
		velocity.y = 0

	# manager tells what to do
	var distance = global_position.distance_squared_to(next_position)
	if distance > stopping_distance:
		var direction: Vector3 = global_position.direction_to(next_position)
		# horizontal movement only
		if distance > 2.0:
			velocity.x = direction.x * speed * 1.5
			velocity.z = direction.z * speed * 1.5
		else:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		rotate_timer -= delta
		if rotate_timer <= 0.0:
			rotate_towards(direction, delta)
			rotate_timer = ROTATE_TIME
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()


func set_push_strength(strength, direction):
	push_strength = strength
	push_direction = direction


func update_ai_interval(distance: float):
	var new_interval: float = 1.8
	if distance < 225.0:
		new_interval = 0.01
	elif distance < 1600.0:
		new_interval = 0.2
	elif distance < 6400.0:
		new_interval = 0.5
	# randomize interval
	if new_interval != AI_INTERVAL:
		AI_INTERVAL = new_interval
		ai_timer = randf_range(0.01, AI_INTERVAL)


func _on_health_died() -> void:
	is_dead = true
	drop()
	died.emit()
	body.global_transform = global_transform
	body.reparent(get_parent(), true)
	body.died(push_direction.normalized() * push_strength)
	Achievements.increment_stat("kills", 1)
	queue_free()
	
func _on_area_3d_body_entered(body_node: Node3D) -> void:
	if body_node.is_in_group(enemies_group_name):
		targets.append(body_node)


func _on_area_3d_body_exited(body_node: Node3D) -> void:
	if body_node.is_in_group(enemies_group_name):
		targets.erase(body_node)
