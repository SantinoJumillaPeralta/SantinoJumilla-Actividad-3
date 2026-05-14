extends RefCounted

var player: CharacterBody2D
var speed: float = 160.0
var acceleration: float = 1200.0
var arrival_distance: float = 4.0

var destination: Vector2 = Vector2.ZERO
var has_destination: bool = false

func setup(p_player: CharacterBody2D) -> void:
	player = p_player
	speed = player.SPEED
	acceleration = player.ACCELERATION
	destination = player.global_position

func handle_unhandled_input(event: InputEvent) -> void:
	if player == null:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		destination = player.get_global_mouse_position()
		has_destination = true

func handle_physics(delta: float) -> void:
	if player == null:
		return

	if not has_destination:
		player.velocity = player.velocity.move_toward(Vector2.ZERO, acceleration * delta)
		player.move_and_slide()
		return

	var direction: Vector2 = destination - player.global_position
	var distance: float = direction.length()

	if distance <= arrival_distance:
		has_destination = false
		player.velocity = player.velocity.move_toward(Vector2.ZERO, acceleration * delta)
		player.move_and_slide()
		return

	var movement: Vector2 = direction.normalized() * speed

	if movement.length() * delta > distance:
		movement = direction / delta

	player.velocity = movement
	player.move_and_slide()

func reset() -> void:
	has_destination = false
