@tool
extends SubViewportContainer
const Util = preload("res://addons/b3dle/util.gd")

@export var camera: Camera3D
@export var cam_normal_speed: float = 3
@export var cam_sprint_speed: float = 6
@export var cam_sensitivity: float = 1

const FRAME_STEP = 60.0 / 10000.0

var is_in_edit_mode: bool
var is_forward: bool
var is_backward: bool
var is_leftward: bool
var is_rightward: bool
var is_upward: bool
var is_downward: bool
var is_sprint: bool

var cam_speed: float = cam_normal_speed
var cam_pitch: float
var cam_yaw: float

const HOR_PLANE: Vector3 = Vector3(1, 0, 1)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key: Key = event.physical_keycode
		if event.is_pressed():
			if key == KEY_QUOTELEFT: is_in_edit_mode = !is_in_edit_mode
			if key == KEY_ESCAPE: is_in_edit_mode = false
			if key == KEY_W: is_forward = true
			if key == KEY_S: is_backward = true
			if key == KEY_A: is_leftward = true
			if key == KEY_D: is_rightward = true
			if key == KEY_SPACE: is_upward = true
			if key == KEY_CTRL: is_downward = true
			if key == KEY_SHIFT: is_sprint = true

		if event.is_released():
			if key == KEY_W: is_forward = false
			if key == KEY_S: is_backward = false
			if key == KEY_A: is_leftward = false
			if key == KEY_D: is_rightward = false
			if key == KEY_SPACE: is_upward = false
			if key == KEY_CTRL: is_downward = false
			if key == KEY_SHIFT: is_sprint = false

	
	elif event is InputEventMouseMotion:
		var mouse_rel = event.screen_relative

		if is_in_edit_mode:
			cam_pitch -= mouse_rel.y
			cam_yaw -= mouse_rel.x
			# print(cam_pitch)
			cam_pitch = clamp(cam_pitch, -256.0, 256.0)
			camera.rotation = Vector3(cam_pitch, cam_yaw, 0) * FRAME_STEP * cam_sensitivity
	
	if is_in_edit_mode:
		accept_event()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _enter_tree() -> void:
	focus_exited.connect(reset_flags)

func reset_flags():
	is_forward = false
	is_backward = false
	is_leftward = false
	is_rightward = false
	is_upward = false
	is_downward = false
	is_sprint = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(delta: float) -> void:
	if is_in_edit_mode:
		var basis: Basis = camera.global_transform.basis
		if is_forward:
			camera.global_position -= basis.z.slide(Vector3.UP).normalized() * cam_speed * delta

		if is_backward:
			camera.global_position += basis.z.slide(Vector3.UP).normalized() * cam_speed * delta

		if is_leftward:
			camera.global_position -= basis.x.slide(Vector3.UP).normalized() * cam_speed * delta

		if is_rightward:
			camera.global_position += basis.x.slide(Vector3.UP).normalized() * cam_speed * delta

		if is_downward:
			camera.global_position -= Vector3.UP * cam_speed * delta

		if is_upward:
			camera.global_position += Vector3.UP * cam_speed * delta

		if is_sprint:
			cam_speed = cam_sprint_speed
		else:
			cam_speed = cam_normal_speed
