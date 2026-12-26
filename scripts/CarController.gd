extends MeshInstance3D

# Fase 1: movimento minimo - o cubo avança automaticamente na pista.
# Fase 2 adiciona aceleracao opcional, freio, direcao e colisoes.

@export var velocidade: float = 8.0

func _process(delta: float) -> void:
	translate(Vector3(0, 0, -velocidade * delta))
