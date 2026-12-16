# Escapa — el juego hecho y los pedazos de código para enseñar

Preparado el 16 dic 2026, después de enviar el formulario a Los Últimos Jinetes.
El juego completo va en `escapa.zip`: proyecto de Godot 4, sin assets externos
(todo son polígonos de colores), probado en Godot 4.3 headless — arranca sin
errores, 5 manzanas dan 5 puntos y 5 enemigos, rozar un enemigo no mata y
tocarlo de verdad termina la partida con su mensaje.

Cómo se juega: flechas o WASD (también en diagonal), coge manzanas, cada
manzana suma un punto y aparece un enemigo que patrulla en horizontal o en
vertical rebotando en las paredes. Si te toca, mueres. R para otra.

La idea para el taller: este proyecto es la versión terminada, la que tú
enseñas al principio de cada sesión («esto es lo que va a hacer hoy vuestro
muñeco»). Los alumnos no parten de aquí: parten de un proyecto vacío o casi, y
llegan a esto en tres sesiones. Los pedazos de abajo son los que merece la
pena escribir en directo, en este orden. Todo lo demás (dibujar el muñeco,
colocar etiquetas) se puede dar hecho o hacer con el ratón.

## Sesión 1 — Nociones básicas y que el muñeco se mueva

Objetivo de la sesión, en tus palabras: que se vayan contentos porque su
muñeco se mueve. Nada más. Godot traído instalado de casa.

Conceptos, uno por pedazo: qué es un nodo, qué es una escena, variables,
`if`, bucle `for` (aparece en la manzana, se puede mencionar), y la idea de
que `_process` se ejecuta 60 veces por segundo.

### Pedazo 1.1 — Moverse (jugador.gd, el corazón de la sesión)

```gdscript
func _process(delta: float) -> void:
	var direccion := Input.get_vector(
		"mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo"
	)
	position += direccion * VELOCIDAD * delta
```

Qué contar: `direccion` es un vector, una flecha con dos números. `delta` es
el tiempo desde el fotograma anterior; sin multiplicar por `delta`, el juego
iría más rápido en ordenadores más rápidos. Y `get_vector` normaliza: en
diagonal no se corre más que en recto, que es el primer bug que todo el mundo
escribe si suma teclas a mano. Buen momento para enseñarlo mal primero y
corregirlo: se les queda grabado.

Antes de esto hay que crear las cuatro acciones en Proyecto → Ajustes →
Mapa de entrada. Es un buen primer contacto con el editor y no es código.

### Pedazo 1.2 — La pared (jugador.gd)

```gdscript
position = position.clamp(ARENA.position + MITAD, ARENA.end - MITAD)
```

Qué contar: el cuadrado es un `Rect2`, un rectángulo con esquina y tamaño.
`clamp` recorta un valor entre un mínimo y un máximo. Una línea y el muñeco
no se escapa: es el primer «hostia, funciona» de la sesión.

Atasco previsto: quien escriba `position.x = clamp(...)` y luego lo mismo con
la `y` también llega; vale igual, enséñales la versión corta después.

## Sesión 2 — El juego como tal: manzanas y enemigos

Objetivo: recoger, puntuar, que aparezcan enemigos y morir. Aquí entran las
señales, que es EL concepto de Godot; si entienden esto, entienden el motor.

### Pedazo 2.1 — La manzana avisa (manzana.gd)

```gdscript
signal recogida

func _ready() -> void:
	area_entered.connect(_al_tocar)

func _al_tocar(area: Area2D) -> void:
	if area.is_in_group("jugador"):
		recogida.emit()
```

Qué contar: la manzana no sabe qué es un punto ni qué es un enemigo; solo
grita «¡me han recogido!». Quien escucha decide. Eso es una señal, y es como
se habla todo en Godot. El grupo «jugador» es la etiqueta para saber quién la
ha tocado: sin eso, un enemigo pasando por encima también recogería manzanas.

### Pedazo 2.2 — Colocar al azar sin regalarla (manzana.gd)

```gdscript
for intento in 20:
	var candidata := Vector2(
		randf_range(ARENA.position.x + MARGEN, ARENA.end.x - MARGEN),
		randf_range(ARENA.position.y + MARGEN, ARENA.end.y - MARGEN)
	)
	if candidata.distance_to(lejos_de) > 120.0:
		position = candidata
		return
```

Qué contar: aquí está el bucle `for` que querías enseñar, con un porqué de
verdad: prueba sitios al azar hasta que uno esté lejos del jugador, y si en 20
intentos no sale, no te quedes colgado. El `return` dentro del bucle es el
detalle que más cuesta y el que más se reutiliza.

### Pedazo 2.3 — El enemigo patrulla y rebota (enemigo.gd)

```gdscript
position += direccion * velocidad * delta
if position.x < ARENA.position.x + MITAD.x or position.x > ARENA.end.x - MITAD.x:
	direccion.x = -direccion.x
```

Qué contar: es el mismo movimiento del jugador, pero la dirección la decide
él: al tocar pared, cambia de signo. Comparar los dos scripts lado a lado es
la lección entera: mismo patrón, distinta cabeza.

### Pedazo 2.4 — Cada manzana, un enemigo más (main.gd)

```gdscript
func _al_recoger_manzana() -> void:
	puntos += 1
	_actualizar_puntos()
	_aparecer_enemigo()
	manzana.colocar_al_azar(jugador.position)
```

Y dentro de `_aparecer_enemigo`, las dos líneas que importan:

```gdscript
var enemigo: Area2D = ESCENA_ENEMIGO.instantiate()
add_child(enemigo)
```

Qué contar: una escena es una plantilla; `instantiate()` hace una copia viva y
`add_child` la mete en el juego. Todo lo demás de esa función (nacer en un
borde, lejos del jugador, horizontal o vertical al azar, un pelín más rápido
cada vez) es aliño que se puede dar hecho o dejar como reto para quien vaya
rápido. El spawn lejos del jugador sí conviene contarlo: que la muerte sea
culpa tuya, no de un enemigo que nace encima de ti. Es diseño de juegos en una
frase.

## Sesión 3 — Sonidos y publicar

Objetivo: que suene, que termine bien y que se lo puedan enseñar a alguien.

### Pedazo 3.1 — Morir y reiniciar (main.gd)

```gdscript
terminado = true
jugador.vivo = false
etiqueta_mensaje.text = "Te han pillado.\nPuntos: %d\n\nPulsa R para otra" % puntos
```

```gdscript
func _unhandled_input(event: InputEvent) -> void:
	if terminado and event.is_action_pressed("reiniciar"):
		get_tree().reload_current_scene()
```

Qué contar: el estado del juego es una variable booleana y todo lo demás
pregunta por ella. Y reiniciar no es borrar enemigos uno a uno: es recargar la
escena y que nazca limpia. El `%d` para meter el número en el texto es el
formato de cadenas, dos minutos y a otra cosa.

### Pedazo 3.2 — Sonidos (hechos, generados)

```gdscript
sonido_recoger.play()  # al recoger la manzana
sonido_muerte.play()   # al morir
```

Qué contar: un `AudioStreamPlayer` por sonido y `play()`, nada más. Los dos
`.wav` del proyecto son blips generados por código (subida de tono al
recoger, caída al morir), sin assets externos. En clase se pueden sustituir
por sonidos grabados con la boca entre todos, que en una asociación de rol
puede ser la mejor parte de la sesión: se cambia el fichero y el código ni
se entera.

Nota de ajuste tras probarlo Gaizka (16 dic): sprites más grandes y con
contorno (el enemigo ahora es magenta vivo, no se confunde con el fondo) y
colisiones más pequeñas que el dibujo —jugador 20×20 sobre dibujo de 48,
enemigo 22×22 sobre ~56— para que rozar no mate. Buen tema de clase: la
caja de colisión no tiene por qué ser el dibujo; en casi todos los juegos
es más pequeña, y eso se siente como «justo». Y si queréis sprites de un
juego rolero conocido para el engagement, cada escena lleva un nodo `Sprite`
oculto listo: textura, visible, ocultar `Dibujo`, y a correr (ojo con usar
assets con copyright fuera del aula).

### Publicar

Exportar a web y subirlo a itch.io es el cierre natural: cada uno se va con
un enlace. Ojo, lo de siempre: hacen falta las plantillas de exportación de
la misma versión de Godot y el juego web no se abre con doble clic, se sirve
por HTTP (itch.io ya lo hace). Conviene que lo pruebes tú en casa antes de la
sesión 3, con tu versión exacta, para que en clase sea trámite y no agujero.

## Lo que falta decidir (cuando responda la asociación)

- ¿Portátiles propios o hay ordenadores allí? ¿Cuánta gente y de qué perfil?
- Versión de Godot común para todos, y la hoja de instalación previa.
- Si el proyecto de partida de la sesión 1 va vacío del todo o con el
  cuadrado y el muñeco ya dibujados (mi voto: dibujados; dibujar polígonos no
  enseña nada y quema 20 minutos).
- Retos para quien acabe pronto: enemigos que aceleran, manzana dorada que
  vale 5, muñeco con la cara de su personaje de rol, récord guardado entre
  partidas.
