extends CharacterBody2D

@export var mouse_follow_script: Script
@export var tap_move_script: Script
@export var keyboard_polling_script: Script
@export var keyboard_events_script: Script

@export var next_control_action: StringName = &"next_control"
@export var mode_label: Label

@export var SPEED: float = 160.0
@export var MAX_HEALTH: float = 100.0
@export var ACCELERATION: float = 1200.0
@export var STOP_DISTANCE: float = 4.0

@export var follow_camera: Camera2D
@export var fixed_camera: Camera2D

var health: float
var dead: bool = false
var controller = null
var controller_index: int = 0

var using_follow_camera: bool = true
var fixed_camera_start_pos: Vector2 = Vector2.ZERO

signal health_change(value)
signal im_dead

func _ready() -> void:
	health = MAX_HEALTH
	emit_signal("health_change", health)

	_load_controller(controller_index)

	if fixed_camera != null:
		fixed_camera_start_pos = fixed_camera.global_position

	_update_camera_mode()
	_update_mode_text()

func _input(event: InputEvent) -> void:
	if dead:
		return

	if event.is_action_pressed(next_control_action):
		_next_controller()
		return

	if event.is_action_pressed("switch_camera"):
		using_follow_camera = not using_follow_camera
		_update_camera_mode()
		return

	if controller != null and controller.has_method("handle_input"):
		controller.handle_input(event)

func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return

	if controller != null and controller.has_method("handle_unhandled_input"):
		controller.handle_unhandled_input(event)

func _physics_process(delta: float) -> void:
	if dead:
		return

	if controller != null and controller.has_method("handle_physics"):
		controller.handle_physics(delta)

	if using_follow_camera:
		if follow_camera != null:
			follow_camera.global_position = global_position
	else:
		if fixed_camera != null:
			fixed_camera.global_position = fixed_camera_start_pos

func _load_controller(index: int) -> void:
	if controller != null and controller.has_method("reset"):
		controller.reset()

	var script_to_use: Script = null

	match index:
		0:
			script_to_use = mouse_follow_script
		1:
			script_to_use = tap_move_script
		2:
			script_to_use = keyboard_polling_script
		3:
			script_to_use = keyboard_events_script

	if script_to_use == null:
		controller = null
		_update_mode_text()
		return

	controller = script_to_use.new()

	if controller.has_method("setup"):
		controller.setup(self)

	_update_mode_text()

func _next_controller() -> void:
	controller_index += 1
	if controller_index > 3:
		controller_index = 0

	_load_controller(controller_index)

func _update_mode_text() -> void:
	if mode_label == null:
		return

	match controller_index:
		0:
			mode_label.text = "Modo: Mouse Follow"
		1:
			mode_label.text = "Modo: Tap Move"
		2:
			mode_label.text = "Modo: Keyboard Polling"
		3:
			mode_label.text = "Modo: Keyboard Events"

func _update_camera_mode() -> void:
	if using_follow_camera:
		if follow_camera != null:
			follow_camera.make_current()
	else:
		if fixed_camera != null:
			fixed_camera.make_current()

func hurt(amount: float) -> void:
	if dead:
		return

	health = clamp(health - amount, 0, MAX_HEALTH)

	if health <= 0:
		health = 0
		dead = true
		emit_signal("im_dead")
		set_physics_process(false)
		return

	emit_signal("health_change", health)

func change_controller(new_script: Script) -> void:
	if controller != null and controller.has_method("reset"):
		controller.reset()

	if new_script == null:
		controller = null
		_update_mode_text()
		return

	controller = new_script.new()

	if controller.has_method("setup"):
		controller.setup(self)

	_update_mode_text()
