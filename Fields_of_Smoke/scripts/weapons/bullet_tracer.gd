extends MeshInstance3D

var start_pos: Vector3
var end_pos: Vector3
var travel_time: float
var elapsed := 0.0


func _process(delta: float):
	elapsed += delta

	var progress = minf(elapsed / travel_time, 1.0)

	global_position = start_pos.lerp(end_pos, progress)

	if progress >= 1.0:
		queue_free()


func initialize(from: Vector3, to: Vector3, speed: float):
	start_pos = from
	end_pos = to

	var distance = from.distance_to(to)
	travel_time = distance / speed

	if travel_time <= 0.0:
		queue_free()
		return

	global_position = start_pos
	# orient tracer toward its destination
	look_at(end_pos, Vector3.UP)
