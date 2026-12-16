extends Area2D
## The enemy. It patrols horizontally or vertically, bouncing off the
## walls of the square. Every apple you pick up spawns one more.

const ARENA := Rect2(40, 40, 720, 520)
const HALF_SIZE := Vector2(28, 28)  # half the enemy (visual)
# 22x22 collision, smaller than the drawing (~56): grazing does not kill.
# Your own sprite: texture on the Sprite node, make it visible, hide Drawing.

var direction := Vector2.RIGHT  # main.gd sets it horizontal or vertical
var speed := 150.0


func _process(delta: float) -> void:
	position += direction * speed * delta
	# Bounce: when it hits a wall, that axis flips sign.
	if position.x < ARENA.position.x + HALF_SIZE.x or position.x > ARENA.end.x - HALF_SIZE.x:
		direction.x = -direction.x
		position.x = clampf(position.x, ARENA.position.x + HALF_SIZE.x, ARENA.end.x - HALF_SIZE.x)
	if position.y < ARENA.position.y + HALF_SIZE.y or position.y > ARENA.end.y - HALF_SIZE.y:
		direction.y = -direction.y
		position.y = clampf(position.y, ARENA.position.y + HALF_SIZE.y, ARENA.end.y - HALF_SIZE.y)
	rotation += delta * 1.5  # so it looks like the baddie
