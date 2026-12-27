extends Node3D

signal reset_requested

@export var speed = 20.0
@export var steer_speed = 8.0
@export var lane_limit = 4.6
@export var track_length = 400.0
@export var reset_margin = 35.0

func _ready():
	position = Vector3(0.0, 0.55, 0.0)

func _process(delta):
	var input_dir = 0.0
	input_dir += int(Input.is_action_pressed("ui_right")) - int(Input.is_action_pressed("ui_left"))
	input_dir += int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	position.x = clamp(position.x + input_dir * steer_speed * delta, -lane_limit, lane_limit)
	position.z += speed * delta
	if position.z >= track_length - reset_margin:
		position.z = 0.0
		reset_requested.emit()
