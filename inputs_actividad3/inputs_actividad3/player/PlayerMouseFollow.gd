extends RefCounted

var player: CharacterBody2D
var speed: float = 160.0
var acceleration: float = 1200.0
var stop_distance: float = 15.0

func setup(p_player: CharacterBody2D) -> void:
	player = p_player
	speed = player.SPEED
	acceleration = player.ACCELERATION

func handle_physics(delta: float) -> void:
	if player == null:
		return

	var mouse_pos: Vector2 = player.get_global_mouse_position()
	var direction: Vector2 = mouse_pos - player.global_position
	var distance: float = direction.length()

	if distance <= stop_distance:
		player.velocity = player.velocity.move_toward(Vector2.ZERO, acceleration * delta)
		player.move_and_slide()
		return

	var movement: Vector2 = direction.normalized() * speed

	if movement.length() * delta > distance:
		movement = direction / delta

	player.velocity = movement
	player.move_and_slide()

func reset() -> void:
	pass
