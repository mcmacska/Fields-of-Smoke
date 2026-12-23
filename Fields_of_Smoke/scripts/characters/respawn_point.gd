extends Node3D

class_name RespawnPoint

@export var friends_group_name: String = ""
@export var enemies_group_name: String = ""

# spawn
@export var characters: Array[Node3D] = []
@export var character: PackedScene
@export var spawn_count: int = 4
@export var spawn_radius: float = 8.0

# movement
@export var formation_spacing: float = 2.0
@export var formation_columns: int = 3
var formation_offsets: Array[Vector3] = []

# timer
var WAIT_TIME_BEFORE_ATTACK: float = randf_range(0.2, 0.3)
var wait_timer: float = WAIT_TIME_BEFORE_ATTACK


func _ready():
	print("_ready runs")
	for i in range(spawn_count):
		initCharacter()
	initialize_formation()


func _process(delta: float):
	pass
	

func _physics_process(delta: float):
	pass


func initCharacter():
	var characterNode: Node3D = character.instantiate()
	#get_tree().root.add_child(characterNode)
	#add_child(characterNode)
	get_parent().get_parent().add_child(characterNode)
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
