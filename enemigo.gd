extends Area2D
## El enemigo. Patrulla en horizontal o en vertical, rebotando en las
## paredes del cuadrado. Cada manzana que coges aparece uno más.

const ARENA := Rect2(40, 40, 720, 520)
const MITAD := Vector2(28, 28)  # medio enemigo (visual)
# Colisión 22x22, menor que el dibujo (~56): rozar no mata.
# Sprite propio: textura en el nodo Sprite, visible, y ocultar Dibujo.

var direccion := Vector2.RIGHT  # main.gd lo pone en horizontal o vertical
var velocidad := 150.0


func _process(delta: float) -> void:
	position += direccion * velocidad * delta
	# Rebote: si toca una pared, la componente de ese eje cambia de signo.
	if position.x < ARENA.position.x + MITAD.x or position.x > ARENA.end.x - MITAD.x:
		direccion.x = -direccion.x
		position.x = clampf(position.x, ARENA.position.x + MITAD.x, ARENA.end.x - MITAD.x)
	if position.y < ARENA.position.y + MITAD.y or position.y > ARENA.end.y - MITAD.y:
		direccion.y = -direccion.y
		position.y = clampf(position.y, ARENA.position.y + MITAD.y, ARENA.end.y - MITAD.y)
	rotation += delta * 1.5  # que se note que es el malo
