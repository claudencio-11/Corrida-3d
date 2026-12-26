extends MeshInstance3D

# Fase 1: movimento minimo - o cubo avança automaticamente na pista.
# Fase 2 adiciona aceleracao opcional, freio, direcao e colisoes.

@export var velocidade: float = 8.0
@export var comprimento_pista: float = 200.0
@export var camera_offset: Vector3 = Vector3(0, 6, -10)

var camera: Camera3D

func _ready() -> void:
	# Busca a camera como irmao (filha do mesmo pai Game)
	camera = get_node("../Camera")

func _process(delta: float) -> void:
	# Move o cubo para frente na pista (eixo Z negativo)
	translate(Vector3(0, 0, -velocidade * delta))

	# Quando atinge o fim da pista, volta ao inicio
	if position.z < -comprimento_pista:
		position.z = 0.0

	# A camera segue o cubo com offset fixo
	if camera:
		camera.global_position = global_position + camera_offset
		camera.look_at(global_position)
