# Escapa

Minijuego para el taller de Godot de Los Últimos Jinetes: un muñequito
encerrado en un cuadrado, vista cenital. Coge manzanas; cada manzana suma un
punto y aparece un enemigo que patrulla en horizontal o en vertical. Si te
toca, mueres.

- Mover: flechas o WASD (también en diagonal)
- Reiniciar tras morir: R

Proyecto de Godot 4.x, sin assets externos: polígonos de colores grandes y
con contorno, y dos soniditos generados (`recoger.wav`, `muerte.wav`).
Las colisiones son más pequeñas que los dibujos a propósito: rozar un
enemigo no mata, hay que tocarlo de verdad.

¿Sprites propios (p. ej. de un juego rolero que os guste, con permiso o
dibujados por vosotros)? En `jugador.tscn` y `enemigo.tscn` hay un nodo
`Sprite` oculto: ponle la textura, hazlo visible, oculta el nodo `Dibujo`
y escala a gusto. La colisión no hay que tocarla.
Ábrelo con el editor de Godot y pulsa Play.

Estructura, pensada para enseñarla en tres sesiones:

- `jugador.gd` — moverse y no salirse del cuadrado (sesión 1)
- `manzana.gd` — señales y colocarse al azar (sesión 2)
- `enemigo.gd` — patrullar y rebotar (sesión 2)
- `main.gd` — puntos, aparición de enemigos, muerte y reinicio (sesiones 2 y 3)
