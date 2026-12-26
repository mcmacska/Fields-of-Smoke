extends BaseStates

class_name BaseCharacter1

#var current_target: Node2D = null

var AI_INTERVAL: float = randf_range(1.0, 1.5)
var ai_timer: float = AI_INTERVAL
var ai_elapsed: float = 0.0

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
	
	check_distance(delta)

	move_and_slide()


func set_push_strength(strength, direction):
	push_strength = strength
	push_direction = direction


func check_distance(delta):
	if distance_check_timer <= 0.0:
		distance_check_timer = DISTANCE_CHECK_INTERVAL
		# calculate distance to player
		if is_instance_valid(player):
			var distance := global_position.distance_squared_to(
				player.global_position
			)
			update_ai_interval(distance)

	ai_timer -= delta
	ai_elapsed += delta
	if ai_timer <= 0.0:
		update_state(ai_elapsed)
		ai_elapsed = 0.0
		ai_timer = AI_INTERVAL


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
	if body.has_method("died"):
		body.died(push_direction.normalized() * push_strength)
	Achievements.increment_stat("kills", 1)
	queue_free()
	
func _on_area_3d_body_entered(body_node: Node3D) -> void:
	if body_node.is_in_group(enemies_group_name):
		targets.append(body_node)
		pass


func _on_area_3d_body_exited(body_node: Node3D) -> void:
	if body_node.is_in_group(enemies_group_name):
		targets.erase(body_node)
		pass
