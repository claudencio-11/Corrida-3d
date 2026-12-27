extends Node3D

var cube
var cam
var light
var flash_layer
var flash_rect

func _ready():
	# Pista: piso verde, superfície cinza-escura e faixas brancas tracejadas.
	var track = load("res://scenes/level/track.tscn").instantiate()
	add_child(track)

	# Cubo do jogador (azul claro), com controle de direção.
	cube = MeshInstance3D.new()
	cube.name = "Cube"
	var box = BoxMesh.new()
	box.size = Vector3(1.0, 1.0, 1.0)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.80, 1.00, 1.0)
	mat.roughness = 0.9
	box.set_surface_material(0, mat)
	cube.set_mesh(box)
	cube.set_script(load("res://scripts/CarController.gd"))
	add_child(cube)

	# Câmera: distância, altura e FOV fixos, atrás e acima do cubo.
	cam = Camera3D.new()
	cam.name = "Camera"
	cam.fov = 60.0
	cam.set_script(load("res://scripts/CameraFollow.gd"))
	cam.target = cube
	add_child(cam)

	# Luz direcional.
	light = DirectionalLight3D.new()
	light.name = "Light"
	light.rotate_x(deg_to_rad(40.0))
	light.rotate_y(deg_to_rad(-30.0))
	add_child(light)

	# Ambiente com céu (WorldEnvironment + Environment + ProceduralSky).
	var env = WorldEnvironment.new()
	env.name = "Environment"
	var environment = Environment.new()
	environment.background_mode = 2  # BACKGROUND_SKY
	var sky = ProceduralSky.new()
	sky.sky_top_color = Color(0.30, 0.50, 0.80, 1.0)
	sky.sky_bottom_color = Color(0.75, 0.88, 1.00, 1.0)
	sky.sun_color = Color(1.00, 0.96, 0.85, 1.0)
	environment.sky = sky
	env.environment = environment
	add_child(env)

	# Sobreposição de “zoom out” ao dar a volta na pista.
	flash_layer = CanvasLayer.new()
	flash_layer.name = "FlashLayer"
	flash_layer.layer = 200
	flash_rect = ColorRect.new()
	flash_rect.name = "FlashRect"
	flash_rect.anchors_preset = 8
	flash_rect.size = Vector2(300.0, 220.0)
	flash_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	flash_rect.modulate = Color(0.0, 0.0, 0.0, 0.0)
	flash_rect.hide()
	flash_layer.add_child(flash_rect)
	add_child(flash_layer)

	# Painel de debug com botão.
	var debug_layer = CanvasLayer.new()
	debug_layer.name = "DebugLayer"
	debug_layer.layer = 100
	var panel = Panel.new()
	panel.name = "DebugPanel"
	panel.position = Vector2(20.0, 20.0)
	panel.size = Vector2(260.0, 120.0)
	var btn = Button.new()
	btn.name = "BtnDebug"
	btn.position = Vector2(10.0, 10.0)
	btn.size = Vector2(120.0, 32.0)
	btn.text = "Mostrar debug"
	var label = Label.new()
	label.name = "LblDebug"
	label.position = Vector2(10.0, 50.0)
	label.size = Vector2(240.0, 60.0)
	label.visible = false
	panel.add_child(btn)
	panel.add_child(label)
	panel.set_script(load("res://scripts/DebugPanel.gd"))
	debug_layer.add_child(panel)
	add_child(debug_layer)

	cube.reset_requested.connect(_on_cube_reset_requested)

func _on_cube_reset_requested():
	_zoom_out_and_reset()

func _zoom_out_and_reset():
	flash_rect.show()
	var t = create_tween()
	t.tween_property(flash_rect, "modulate:a", 1.0, 0.20)
	t.tween_property(flash_rect, "scale", Vector2(2.4, 2.4), 0.20)
	t.tween_callback(func():
		cube.position.z = 0.0
	)
	var t2 = create_tween()
	t2.tween_property(flash_rect, "modulate:a", 0.0, 0.35)
	t2.tween_callback(func():
		flash_rect.hide()
	)
