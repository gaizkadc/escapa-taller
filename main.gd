extends Node2D
## Escapa: el director de orquesta.
## Sesión 2: manzana recogida -> punto y un enemigo más.
## Sesión 3: pantalla de fin, reinicio, sonidos y publicar.

const ESCENA_ENEMIGO := preload("res://enemigo.tscn")
const ARENA := Rect2(40, 40, 720, 520)

var puntos := 0
var terminado := false

@onready var jugador: Area2D = $Jugador
@onready var manzana: Area2D = $Manzana
@onready var etiqueta_puntos: Label = $Puntos
@onready var etiqueta_mensaje: Label = $Mensaje
@onready var sonido_recoger: AudioStreamPlayer = $SonidoRecoger
@onready var sonido_muerte: AudioStreamPlayer = $SonidoMuerte


func _ready() -> void:
	manzana.recogida.connect(_al_recoger_manzana)
	manzana.colocar_al_azar(jugador.position)
	_actualizar_puntos()


func _al_recoger_manzana() -> void:
	if terminado:
		return
	puntos += 1
	_actualizar_puntos()
	_aparecer_enemigo()
	manzana.colocar_al_azar(jugador.position)
	sonido_recoger.play()  # sesión 3: blip generado, sin assets externos


func _aparecer_enemigo() -> void:
	var enemigo: Area2D = ESCENA_ENEMIGO.instantiate()
	# Nace en un borde del cuadrado, lejos del jugador: que la muerte
	# sea culpa tuya, no de un spawn injusto.
	for intento in 20:
		var borde := randi() % 4
		match borde:
			0: enemigo.position = Vector2(randf_range(ARENA.position.x, ARENA.end.x), ARENA.position.y + 20)
			1: enemigo.position = Vector2(randf_range(ARENA.position.x, ARENA.end.x), ARENA.end.y - 20)
			2: enemigo.position = Vector2(ARENA.position.x + 20, randf_range(ARENA.position.y, ARENA.end.y))
			3: enemigo.position = Vector2(ARENA.end.x - 20, randf_range(ARENA.position.y, ARENA.end.y))
		if enemigo.position.distance_to(jugador.position) > 220.0:
			break
	# Patrulla en horizontal o en vertical, al azar, y cada vez
	# un pelín más rápido según suben los puntos.
	if randf() < 0.5:
		enemigo.direccion = Vector2.RIGHT if randf() < 0.5 else Vector2.LEFT
	else:
		enemigo.direccion = Vector2.DOWN if randf() < 0.5 else Vector2.UP
	enemigo.velocidad = randf_range(120.0, 190.0) + puntos * 4.0
	enemigo.area_entered.connect(_al_tocar_enemigo)
	add_child(enemigo)


func _al_tocar_enemigo(area: Area2D) -> void:
	if terminado or not area.is_in_group("jugador"):
		return
	terminado = true
	jugador.vivo = false
	etiqueta_mensaje.text = "Te han pillado.\nPuntos: %d\n\nPulsa R para otra" % puntos
	etiqueta_mensaje.visible = true
	sonido_muerte.play()  # sesión 3: caída de tono, también generada


func _unhandled_input(event: InputEvent) -> void:
	if terminado and event.is_action_pressed("reiniciar"):
		get_tree().reload_current_scene()


func _actualizar_puntos() -> void:
	etiqueta_puntos.text = "Puntos: %d" % puntos
