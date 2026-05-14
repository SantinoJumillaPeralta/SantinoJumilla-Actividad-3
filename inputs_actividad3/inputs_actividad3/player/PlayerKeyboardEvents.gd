extends RefCounted

var player: CharacterBody2D
var speed: float = 160.0
var acceleration: float = 1200.0

var current_velocity: Vector2 = Vector2.ZERO

var input_state := {
	"Up": false,
	"Down": false,
	"Left": false,
	"Right": false
}

func setup(p_player: CharacterBody2D) -> void:
	player = p_player
	speed = player.SPEED
	acceleration = player.ACCELERATION

func handle_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var action := _key_to_action(event.keycode)
		if action != "":
			input_state[action] = event.pressed

	elif event is InputEventJoypadMotion:
		_handle_stick(event)

	elif event is InputEventJoypadButton:
		var action := _dpad_to_action(event.button_index)
		if action != "":
			input_state[action] = event.pressed

func _key_to_action(keycode: Key) -> String:
	match keycode:
		KEY_W, KEY_UP:
			return "Up"
		KEY_S, KEY_DOWN:
			return "Down"
		KEY_A, KEY_LEFT:
			return "Left"
		KEY_D, KEY_RIGHT:
			return "Right"
	return ""

func _dpad_to_action(button_index: int) -> String:
	match button_index:
		JOY_BUTTON_DPAD_UP:
			return "Up"
		JOY_BUTTON_DPAD_DOWN:
			return "Down"
		JOY_BUTTON_DPAD_LEFT:
			return "Left"
		JOY_BUTTON_DPAD_RIGHT:
			return "Right"
	return ""

func _handle_stick(event: InputEventJoypadMotion) -> void:
	if event.axis == JOY_AXIS_LEFT_Y:
		if event.axis_value < -0.5:
			input_state["Up"] = true
			input_state["Down"] = false
		elif event.axis_value > 0.5:
			input_state["Up"] = false
			input_state["Down"] = true
		else:
			input_state["Up"] = false
			input_state["Down"] = false

	if event.axis == JOY_AXIS_LEFT_X:
		if event.axis_value < -0.5:
			input_state["Left"] = true
			input_state["Right"] = false
		elif event.axis_value > 0.5:
			input_state["Left"] = false
			input_state["Right"] = true
		else:
			input_state["Left"] = false
			input_state["Right"] = false

func handle_physics(delta: float) -> void:
	if player == null:
		return

	var input_dir: Vector2 = Vector2.ZERO
	input_dir.x = float(input_state["Right"]) - float(input_state["Left"])
	input_dir.y = float(input_state["Down"]) - float(input_state["Up"])

	if input_dir.length() > 0:
		input_dir = input_dir.normalized()
		current_velocity = input_dir * speed
	else:
		current_velocity = current_velocity.move_toward(Vector2.ZERO, acceleration * delta)

	player.velocity = current_velocity
	player.move_and_slide()

func reset() -> void:
	current_velocity = Vector2.ZERO
	for key in input_state.keys():
		input_state[key] = false
