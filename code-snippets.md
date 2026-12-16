# Escapa — the finished game and the code snippets to teach

Prepared on 16 Dec 2026, after sending the form to Los Últimos Jinetes.
The complete game is in this repository: a Godot 4 project with no
external assets (everything is coloured polygons), tested in Godot 4.3
headless — it starts without errors, 5 apples give 5 points and 5
enemies, grazing an enemy does not kill you and really touching one ends
the game with its message.

How to play: arrow keys or WASD (diagonals too), pick up apples, each
apple scores a point and spawns an enemy that patrols horizontally or
vertically, bouncing off the walls. If it touches you, you die. R to
play again.

The idea for the workshop: this project is the finished version, the one
you show at the start of each session ("this is what your character is
going to do today"). Students do not start from here: they start from an
empty or nearly empty project and get to this in three sessions. The
snippets below are the ones worth writing live, in this order.
Everything else (drawing the character, placing labels) can be given
ready-made or done with the mouse.

## Session 1 — Basic notions and getting the character to move

Goal of the session, in your words: that they leave happy because their
character moves. Nothing else. Godot brought installed from home.

Concepts, one per snippet: what a node is, what a scene is, variables,
`if`, the `for` loop (it shows up in the apple, worth a mention), and the
idea that `_process` runs 60 times per second.

### Snippet 1.1 — Moving (player.gd, the heart of the session)

```gdscript
func _process(delta: float) -> void:
	var direction := Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	position += direction * SPEED * delta
```

What to say: `direction` is a vector, an arrow with two numbers. `delta`
is the time since the previous frame; without multiplying by `delta`,
the game would run faster on faster computers. And `get_vector`
normalises: moving diagonally is no faster than moving straight, which
is the first bug everyone writes if they add keys up by hand. A good
moment to teach it wrong first and then fix it: it sticks.

Before this, the four actions need creating in Project → Project
Settings → Input Map. It is a good first contact with the editor, and it
is not code.

### Snippet 1.2 — The wall (player.gd)

```gdscript
position = position.clamp(ARENA.position + HALF_SIZE, ARENA.end - HALF_SIZE)
```

What to say: the square is a `Rect2`, a rectangle with a corner and a
size. `clamp` trims a value between a minimum and a maximum. One line
and the character cannot escape: it is the first "holy shit, it works"
of the session.

Expected jam: whoever writes `position.x = clamp(...)` and then the same
for `y` also gets there; that is fine, show them the short version
afterwards.

## Session 2 — The game itself: apples and enemies

Goal: pick up, score, spawn enemies and die. This is where signals come
in, which are THE Godot concept; if they get this, they get the engine.

### Snippet 2.1 — The apple speaks up (apple.gd)

```gdscript
signal picked_up

func _ready() -> void:
	area_entered.connect(_on_touched)

func _on_touched(area: Area2D) -> void:
	if area.is_in_group("player"):
		picked_up.emit()
```

What to say: the apple does not know what a point or an enemy is; it
just shouts "I have been picked up!". Whoever is listening decides.
That is a signal, and it is how everything talks in Godot. The "player"
group is the label that tells who touched it: without it, an enemy
passing over it would pick up apples too.

### Snippet 2.2 — Placing it at random without giving it away (apple.gd)

```gdscript
for attempt in 20:
	var candidate := Vector2(
		randf_range(ARENA.position.x + MARGIN, ARENA.end.x - MARGIN),
		randf_range(ARENA.position.y + MARGIN, ARENA.end.y - MARGIN)
	)
	if candidate.distance_to(away_from) > 120.0:
		position = candidate
		return
```

What to say: here is the `for` loop you wanted to teach, with a real
reason behind it: try random spots until one is far from the player,
and if it does not happen in 20 attempts, do not hang. The `return`
inside the loop is the detail that costs the most and gets reused the
most.

### Snippet 2.3 — The enemy patrols and bounces (enemy.gd)

```gdscript
position += direction * speed * delta
if position.x < ARENA.position.x + HALF_SIZE.x or position.x > ARENA.end.x - HALF_SIZE.x:
	direction.x = -direction.x
```

What to say: it is the same movement as the player's, but the direction
is decided by the enemy: on hitting a wall, it flips sign. Comparing
the two scripts side by side is the whole lesson: same pattern,
different brain.

### Snippet 2.4 — Every apple, one more enemy (main.gd)

```gdscript
func _on_apple_picked_up() -> void:
	score += 1
	_update_score()
	_spawn_enemy()
	apple.place_randomly(player.position)
```

And inside `_spawn_enemy`, the two lines that matter:

```gdscript
var enemy: Area2D = ENEMY_SCENE.instantiate()
add_child(enemy)
```

What to say: a scene is a template; `instantiate()` makes a living copy
and `add_child` puts it in the game. Everything else in that function
(spawning on an edge, far from the player, horizontal or vertical at
random, a tiny bit faster each time) is seasoning that can be given
ready-made or left as a challenge for whoever is going fast. Spawning
far from the player is worth saying out loud, though: dying should be
your fault, not an enemy spawning on top of you. That is game design in
one sentence.

## Session 3 — Sounds and publishing

Goal: that it makes noise, ends properly and can be shown to someone.

### Snippet 3.1 — Dying and restarting (main.gd)

```gdscript
game_over = true
player.alive = false
message_label.text = "Got you.\nScore: %d\n\nPress R to play again" % score
```

```gdscript
func _unhandled_input(event: InputEvent) -> void:
	if game_over and event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
```

What to say: the game state is a boolean variable and everything else
asks about it. And restarting is not deleting enemies one by one: it is
reloading the scene so it is born clean. The `%d` for putting the number
in the text is string formatting, two minutes and moving on.

### Snippet 3.2 — Sounds (done, generated)

```gdscript
pickup_sound.play()  # when picking up the apple
death_sound.play()   # when dying
```

What to say: one `AudioStreamPlayer` per sound and `play()`, nothing
else. The two `.wav` files in the project are blips generated by code (a
rising pitch on pickup, a falling one on death), with no external
assets. In class they can be replaced with sounds recorded with
everyone's mouths, which in a role-playing association might be the best
part of the session: you swap the file and the code never notices.

Tuning note after Gaizka tried it (16 Dec): bigger outlined sprites (the
enemy is now bright magenta, impossible to confuse with the background)
and collision shapes smaller than the drawing —player 20×20 over a 48
drawing, enemy 22×22 over ~56— so grazing does not kill. A good class
topic: the collision box does not have to be the drawing; in almost
every game it is smaller, and that feels "fair". And if you want sprites
from a well-known role-playing game for the engagement, each scene has a
hidden `Sprite` node ready: texture, visible, hide `Drawing`, and off
you go (mind using copyrighted assets outside the classroom).

### Publishing

Exporting to web and uploading to itch.io is the natural ending:
everyone leaves with a link. The usual warning: you need the export
templates for the same Godot version, and a web game does not open with
a double click, it is served over HTTP (itch.io already does that).
Worth trying at home before session 3, with your exact version, so in
class it is a formality and not a hole.

## Still to decide (when the association replies)

- Their own laptops, or are there computers there? How many people, and
  what profile?
- A common Godot version for everyone, and the install-at-home sheet.
- Whether the session 1 starting project is completely empty or comes
  with the square and the character already drawn (my vote: drawn;
  drawing polygons teaches nothing and burns 20 minutes).
- Challenges for whoever finishes early: enemies that speed up, a golden
  apple worth 5, the character with their role-playing character's face,
  a high score saved between games.
