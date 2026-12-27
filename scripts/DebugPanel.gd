extends Panel

@onready var btn: Button = get_node("BtnDebug")
@onready var label: Label = get_node("LblDebug")
@onready var cube: Node3D = get_node("../../Cube")

var active = false

func _ready():
	btn.pressed.connect(_on_btn_pressed)
	label.visible = false

func _on_btn_pressed():
	active = !active
	label.visible = active
	btn.text = "Ocultar debug" if active else "Mostrar debug"

func _process(_delta):
	if active and cube:
		label.text = "FPS: %d\nCube: (%.1f, %.1f, %.1f)" % [
			Engine.get_frames_per_second(),
			cube.global_position.x,
			cube.global_position.y,
			cube.global_position.z,
		]
