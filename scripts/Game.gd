extends Node3D

var cube
var cam
var light
var flash_layer
var flash_rect

func _ready():
	# Chão e pista criados uma vez só aqui (sem duplicar track.tscn).
	# Chão verde (grande, deitado no chão Y=0).
	var ground = MeshInstance3D.new()
	ground.name = "Ground"
	var ground_mesh = BoxMesh.new()
	ground_mesh.size = Vector3(100.0, 0.2, 900.0)
	var ground_mat = StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.18, 0.62, 0.18, 1.0)
	ground_mat.roughness = 1.0
	ground_mesh.surface_set_material(0, ground_mat)
	ground.set_mesh(ground_mesh)
	ground.position = Vector3(0.0, 0.1, 450.0)
	add_child(ground)

	# Superfície da pista (cinza-escura), mais estreita, sobre o chão.
	var track_surf = MeshInstance3D.new()
	track_surf.name = "TrackSurface"
	var surf_mesh = BoxMesh.new()
	surf_mesh.size = Vector3(12.0, 0.2, 800.0)
	var surf_mat = StandardMaterial3D.new()
	surf_mat.albedo_color = Color(0.26, 0.26, 0.30, 1.0)
	surf_mat.roughness = 1.0
	surf_mesh.surface_set_material(0, surf_mat)
	track_surf.set_mesh(surf_mesh)
	track_surf.position = Vector3(0.0, 0.2, 400.0)
	add_child(track_surf)

	# Faixas brancas tracejadas ao longo do eixo Z (direção do cubo).
	var stripe_z = 50.0
	while stripe_z < 750.0:
		var stripe = MeshInstance3D.new()
		stripe.name = "Stripe"
		var stripe_mesh = BoxMesh.new()
		stripe_mesh.size = Vector3(2.0, 0.2, 8.0)
		var stripe_mat = StandardMaterial3D.new()
		stripe_mat.albedo_color = Color(0.92, 0.92, 0.92, 1.0)
		stripe_mat.roughness = 1.0
		stripe_mesh.surface_set_material(0, stripe_mat)
		stripe.set_mesh(stripe_mesh)
		stripe.position = Vector3(0.0, 0.3, stripe_z)
		add_child(stripe)
		stripe_z += 45.0

	# Cubo do jogador (azul claro), com controle de direção.
	cube = MeshInstance3D.new()
	cube.name = "Cubo"
	var box = BoxMesh.new()
	box.size = Vector3(1.0, 1.0, 1.0)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.80, 1.00, 1.0)
	mat.roughness = 0.9
	box.surface_set_material(0, mat)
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

	# Ambiente com céu (WorldEnvironment + Environment + ProceduralSkyMaterial).
	var env = WorldEnvironment.new()
	env.name = "Environment"
	var environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	sky.sky_material.sky_top_color = Color(0.30, 0.50, 0.80, 1.0)
	environment.sky = sky
	env.environment = environment
	add_child(env)

	# Sobreposição de “zoom out” ao dar a volta na pista.
	flash_layer = CanvasLayer.new()
	flash_layer.name = "FlashLayer"
	flash_layer.layer = 200
	flash_rect = ColorRect.new()
	flash_rect.name = "FlashRect"
	flash_rect.anchors_preset = Control.PRESET_FULL_RECT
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
