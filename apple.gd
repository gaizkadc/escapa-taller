extends Area2D
## The apple. When the player touches it, it speaks up with a signal.
## Who listens, and what happens then, is up to main.gd (session 2).

signal picked_up

const ARENA := Rect2(40, 40, 720, 520)
const MARGIN := 30.0


func _ready() -> void:
	area_entered.connect(_on_touched)


func _on_touched(area: Area2D) -> void:
	if area.is_in_group("player"):
		picked_up.emit()


## Places itself somewhere random in the square, far from the player,
## so it never hands you two apples in a row without moving.
func place_randomly(away_from: Vector2) -> void:
	for attempt in 20:
		var candidate := Vector2(
			randf_range(ARENA.position.x + MARGIN, ARENA.end.x - MARGIN),
			randf_range(ARENA.position.y + MARGIN, ARENA.end.y - MARGIN)
		)
		if candidate.distance_to(away_from) > 120.0:
			position = candidate
			return
	position = ARENA.get_center()
