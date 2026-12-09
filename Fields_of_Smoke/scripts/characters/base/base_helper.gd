extends BaseStats

class_name BaseHelper

var ray_query := PhysicsRayQueryParameters3D.new()


func init_ray():
	ray_query.collision_mask = collision_mask
	ray_query.collide_with_areas = false
	ray_query.collide_with_bodies = true
	ray_query.exclude = [get_rid()]
	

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


func get_closest_target():
	#var closest: Node3D = null
	#var closest_distance = INF
	var candidates: Array = []
	
	for t in targets:
		if not is_instance_valid(t):
			continue

		var dist := global_position.distance_squared_to(t.global_position)
		candidates.append({
			"target": t,
			"distance": dist
		})
		
	# sort closest to furthest
	candidates.sort_custom(func(a, b):
		return a.distance < b.distance
	)
	
	# check visibility in distance order
	for candidate in candidates:
		var t: Node3D = candidate.target
		if create_ray(t):
			return t


func create_ray(body_node: Node3D) -> bool:
	var from = global_position + eye_level_origin
	var to = body_node.global_position
	
	ray_query.from = from
	ray_query.to = to
	
	var result := get_world_3d().direct_space_state.intersect_ray(ray_query)
	return not result.is_empty() and result.collider == body_node


func drop():
	if loot:
		var drop_instance = loot.instantiate()
		
		get_parent().add_child(drop_instance)
		
		drop_instance.global_position = global_position
