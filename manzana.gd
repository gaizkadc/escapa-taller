extends Area2D
## La manzana. Cuando el jugador la toca, avisa con una señal.
## Quién escucha y qué pasa entonces lo decide main.gd (sesión 2).

signal recogida

const ARENA := Rect2(40, 40, 720, 520)
const MARGEN := 30.0


func _ready() -> void:
	area_entered.connect(_al_tocar)


func _al_tocar(area: Area2D) -> void:
	if area.is_in_group("jugador"):
		recogida.emit()


## Se coloca en un sitio al azar del cuadrado, lejos del jugador,
## para que no te regale dos manzanas seguidas sin moverte.
func colocar_al_azar(lejos_de: Vector2) -> void:
	for intento in 20:
		var candidata := Vector2(
			randf_range(ARENA.position.x + MARGEN, ARENA.end.x - MARGEN),
			randf_range(ARENA.position.y + MARGEN, ARENA.end.y - MARGEN)
		)
		if candidata.distance_to(lejos_de) > 120.0:
			position = candidata
			return
	position = ARENA.get_center()
