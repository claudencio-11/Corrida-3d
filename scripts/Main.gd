extends Node

# Fase 1: shell minimo com painel de debug.
# Nas fases futuras este no eh o gerenciador de transicao entre telas.

@export var debug_habilitado: bool = true

@onready var game: Node
var cubo: MeshInstance3D
var camera: Camera3D

var debug_visivel: bool = false
var debug_panel: CanvasLayer
var debug_btn: Button
var erros: Array[String] = []
var tempo_acumulado: float = 0.0
var frames: int = 0
var fps: int = 0

func _ready() -> void:
	# 1) Cria o painel de debug PRIMEIRO, separado do jogo,
	#    para aparecer mesmo se o jogo falhar ao carregar.
	if debug_habilitado:
		criar_painel_debug()

	# 2) Carrega a cena do jogo.
	var game_inst = load("res://scenes/Game.tscn").instantiate()
	add_child(game_inst)

	game = game_inst

	# 3) Busca cubo e camera de forma defensiva (nao trava se faltar).
	if game:
		cubo = game.get_node("Cubo")
		camera = game.get_node("Camera")

	# 4) Mostra o numero da versao na tela do jogo (lido do project.godot)
	var versao = str(ProjectSettings.get_setting("application/config/version"))
	if versao == "null" or versao == "":
		versao = "1.0"

	var ui = CanvasLayer.new()
	var label = Label.new()
	label.text = "Corrida 3D v" + versao
	label.position = Vector2(20, 20)
	label.size = Vector2(300, 40)
	label.add_theme_font_size_override("font_size", 24)
	ui.add_child(label)
	add_child(ui)

func criar_painel_debug() -> void:
	debug_panel = CanvasLayer.new()
	debug_panel.layer = 100
	debug_panel.visible = false

	var container = MarginContainer.new()
	container.add_theme_constant_override("margin_left", 20)
	container.add_theme_constant_override("margin_top", 70)  # abaixo do texto da versão (y=20, altura 40)
	container.add_theme_constant_override("margin_right", 20)
	container.add_theme_constant_override("margin_bottom", 20)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)

	debug_btn = Button.new()
	debug_btn.text = "Mostrar Debug"
	debug_btn.pressed.connect(_toggle_debug)
	debug_btn.size = Vector2(140, 40)
	vbox.add_child(debug_btn)

	var lbl_versao = Label.new()
	lbl_versao.name = "debug_versao"
	vbox.add_child(lbl_versao)

	var lbl_fps = Label.new()
	lbl_fps.name = "debug_fps"
	vbox.add_child(lbl_fps)

	var lbl_cubo = Label.new()
	lbl_cubo.name = "debug_cubo_pos"
	vbox.add_child(lbl_cubo)

	var lbl_cam = Label.new()
	lbl_cam.name = "debug_cam_pos"
	vbox.add_child(lbl_cam)

	var lbl_erros = Label.new()
	lbl_erros.name = "debug_erros"
	lbl_erros.size = Vector2(450, 120)
	vbox.add_child(lbl_erros)

	container.add_child(vbox)
	debug_panel.add_child(container)
	add_child(debug_panel)

func _toggle_debug() -> void:
	debug_visivel = !debug_visivel
	debug_panel.visible = debug_visivel
	debug_btn.text = "Esconder Debug" if debug_visivel else "Mostrar Debug"

func _process(delta: float) -> void:
	tempo_acumulado += delta
	frames += 1
	if tempo_acumulado >= 1.0:
		fps = frames
		frames = 0
		tempo_acumulado = 0.0
		_atualizar_debug()

func _atualizar_debug() -> void:
	if not debug_panel or not debug_panel.visible:
		return

	var versao = str(ProjectSettings.get_setting("application/config/version"))
	if versao == "null" or versao == "":
		versao = "1.0"

	var cubo_pos = "Cubo: sem dados"
	var cam_pos = "Camera: sem dados"
	if cubo:
		cubo_pos = "Cubo: (" + str(_arredondar(cubo.global_position.x)) + ", " + str(_arredondar(cubo.global_position.y)) + ", " + str(_arredondar(cubo.global_position.z)) + ")"
	if camera:
		cam_pos = "Camera: (" + str(_arredondar(camera.global_position.x)) + ", " + str(_arredondar(camera.global_position.y)) + ", " + str(_arredondar(camera.global_position.z)) + ")"

	var lbl_versao = debug_panel.get_node("MarginContainer/VBoxContainer/debug_versao")
	var lbl_fps = debug_panel.get_node("MarginContainer/VBoxContainer/debug_fps")
	var lbl_cubo = debug_panel.get_node("MarginContainer/VBoxContainer/debug_cubo_pos")
	var lbl_cam = debug_panel.get_node("MarginContainer/VBoxContainer/debug_cam_pos")
	var lbl_erros = debug_panel.get_node("MarginContainer/VBoxContainer/debug_erros")

	lbl_versao.text = "Versao: " + versao
	lbl_fps.text = "FPS: " + str(fps)
	lbl_cubo.text = cubo_pos
	lbl_cam.text = cam_pos
	lbl_erros.text = "Erros: " + (", ".join(erros) if erros.size() > 0 else "nenhum")

func _arredondar(val: float) -> float:
	return round(val * 100) / 100

func adicionar_erro(mensagem: String) -> void:
	erros.append(mensagem)
	if erros.size() > 10:
		erros.pop_front()

