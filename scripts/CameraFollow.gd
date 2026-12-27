extends Camera3D

@export var target: Node3D
@export var distance = 8.0
@export var height = 4.0
@export var fov_degrees = 60.0

func _ready():
	fov = fov_degrees
	_sync()

func _process(_delta):
	_sync()

func _sync():
	if target:
		global_position = target.global_position + Vector3(0.0, height, -distance)
		look_at(target.global_position, Vector3(0.0, 1.0, 0.0))
