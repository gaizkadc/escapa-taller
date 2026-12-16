extends Node2D
## Escapa: the conductor.
## Session 2: apple picked up -> a point and one more enemy.
## Session 3: game-over screen, restart, sounds and publishing.

const ENEMY_SCENE := preload("res://enemy.tscn")
const ARENA := Rect2(40, 40, 720, 520)

var score := 0
var game_over := false

@onready var player: Area2D = $Player
@onready var apple: Area2D = $Apple
@onready var score_label: Label = $Score
@onready var message_label: Label = $Message
@onready var pickup_sound: AudioStreamPlayer = $PickupSound
@onready var death_sound: AudioStreamPlayer = $DeathSound


func _ready() -> void:
	apple.picked_up.connect(_on_apple_picked_up)
	apple.place_randomly(player.position)
	_update_score()


func _on_apple_picked_up() -> void:
	if game_over:
		return
	score += 1
	_update_score()
	_spawn_enemy()
	apple.place_randomly(player.position)
	pickup_sound.play()  # session 3: generated blip, no external assets


func _spawn_enemy() -> void:
	var enemy: Area2D = ENEMY_SCENE.instantiate()
	# It spawns on an edge of the square, far from the player: dying
	# should be your fault, not an unfair spawn.
	for attempt in 20:
		var edge := randi() % 4
		match edge:
			0: enemy.position = Vector2(randf_range(ARENA.position.x, ARENA.end.x), ARENA.position.y + 20)
			1: enemy.position = Vector2(randf_range(ARENA.position.x, ARENA.end.x), ARENA.end.y - 20)
			2: enemy.position = Vector2(ARENA.position.x + 20, randf_range(ARENA.position.y, ARENA.end.y))
			3: enemy.position = Vector2(ARENA.end.x - 20, randf_range(ARENA.position.y, ARENA.end.y))
		if enemy.position.distance_to(player.position) > 220.0:
			break
	# It patrols horizontally or vertically, at random, and gets
	# a tiny bit faster as the score climbs.
	if randf() < 0.5:
		enemy.direction = Vector2.RIGHT if randf() < 0.5 else Vector2.LEFT
	else:
		enemy.direction = Vector2.DOWN if randf() < 0.5 else Vector2.UP
	enemy.speed = randf_range(120.0, 190.0) + score * 4.0
	enemy.area_entered.connect(_on_enemy_touched)
	add_child(enemy)


func _on_enemy_touched(area: Area2D) -> void:
	if game_over or not area.is_in_group("player"):
		return
	game_over = true
	player.alive = false
	message_label.text = "Got you.\nScore: %d\n\nPress R to play again" % score
	message_label.visible = true
	death_sound.play()  # session 3: falling pitch, also generated


func _unhandled_input(event: InputEvent) -> void:
	if game_over and event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _update_score() -> void:
	score_label.text = "Score: %d" % score
