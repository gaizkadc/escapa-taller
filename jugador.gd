extends Area2D
## El muñequito. Sesión 1 del taller: esto es casi todo lo que hay que tocar
## para que se mueva. Flechas o WASD, también en diagonal.

const VELOCIDAD := 260.0
const ARENA := Rect2(40, 40, 720, 520)  # el cuadrado del que no se sale
const MITAD := Vector2(24, 24)          # medio muñequito (visual), para no asomar
# La colisión (20x20) es más pequeña que el dibujo (48x48): perdona.
# Para usar un sprite propio: pon la textura en el nodo Sprite, hazlo
# visible y oculta el nodo Dibujo. La colisión no hay que tocarla.

var vivo := true


func _process(delta: float) -> void:
	if not vivo:
		return
	# get_vector lee las cuatro acciones y devuelve la dirección ya
	# normalizada: en diagonal no corres más rápido que en recto.
	var direccion := Input.get_vector(
		"mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo"
	)
	position += direccion * VELOCIDAD * delta
	# Y esto es la pared: la posición nunca sale del cuadrado.
	position = position.clamp(ARENA.position + MITAD, ARENA.end - MITAD)
