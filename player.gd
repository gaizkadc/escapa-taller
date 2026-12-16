extends Area2D
## The little character. Workshop session 1: this is almost everything
## you need to touch to make it move. Arrow keys or WASD, diagonals too.

const SPEED := 260.0
const ARENA := Rect2(40, 40, 720, 520)  # the square it cannot leave
const HALF_SIZE := Vector2(24, 24)      # half the character (visual), so it does not peek out
# The collision shape (20x20) is smaller than the drawing (48x48): forgiving.
# To use your own sprite: put the texture on the Sprite node, make it
# visible and hide the Drawing node. The collision shape stays as is.

var alive := true


func _process(delta: float) -> void:
	if not alive:
		return
	# get_vector reads the four actions and returns the direction already
	# normalised: moving diagonally is no faster than moving straight.
	var direction := Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	position += direction * SPEED * delta
	# And this is the wall: the position never leaves the square.
	position = position.clamp(ARENA.position + HALF_SIZE, ARENA.end - HALF_SIZE)
