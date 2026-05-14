extends RefCounted

var player: CharacterBody2D
var speed: float = 160.0

func setup(p_player: CharacterBody2D) -> void:
	player = p_player
	speed = player.SPEED

func handle_physics(delta: float) -> void:
	if player == null:
		return

	var input_dir: Vector2 = Vector2.ZERO
	input_dir.x = float(Input.is_action_pressed("move_right")) - float(Input.is_action_pressed("move_left"))
	input_dir.y = float(Input.is_action_pressed("move_down")) - float(Input.is_action_pressed("move_up"))

	if input_dir.length() > 0:
		input_dir = input_dir.normalized()

	var movement: Vector2 = input_dir * speed * delta
	player.velocity = input_dir * speed
	player.move_and_collide(movement)

func reset() -> void:
	pass
