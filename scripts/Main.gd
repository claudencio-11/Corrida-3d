extends Node

# Fase 1: shell minimo. Carrega a cena Game e exibe a versao na tela.
# Nas fases futuras este no eh o gerenciador de transicao entre telas.

func _ready() -> void:
	var game = load("res://scenes/Game.tscn").instantiate()
	add_child(game)

	# Mostra o numero da versao na tela do jogo (lido do project.godot)
	var ui = CanvasLayer.new()
	var label = Label.new()
	var versao = str(ProjectSettings.get_setting("engine_version"))
	label.text = "Corrida 3D v" + versao
	label.position = Vector2(20, 20)
	label.size = Vector2(300, 40)
	label.add_theme_font_size_override("font_size", 24)
	ui.add_child(label)
	add_child(ui)
