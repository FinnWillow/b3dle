@tool
extends Camera3D

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Settings = preload("res://addons/b3dle/core/settings.gd")

const FRAME_STEP = 60.0 / 10000.0
const MAX_CAST_DIST = 1000.0

@export var speed_label: RichTextLabel

var iinput: IInput
var forward: Keymap 
var backward: Keymap 
var leftward: Keymap 
var rightward: Keymap 
var down: Keymap
var up: Keymap
var control: Keymap
var speed_up: Keymap
var speed_down: Keymap

var settings: Settings
var velocity: Vector3
var current_speed: float
var last_speed: float
var speed_label_tween: Tween
var cam_pitch: float
var cam_yaw: float
var scrolled = false

func _ready() -> void:
	cull_mask |= 1 << 25

func bind_keys(iinput: IInput) -> void:
	self.iinput = iinput

	forward = Keymap.from_key(iinput, KEY_W)
	backward = Keymap.from_key(iinput, KEY_S)
	leftward = Keymap.from_key(iinput, KEY_A)
	rightward = Keymap.from_key(iinput, KEY_D)
	down = Keymap.from_key(iinput, KEY_SHIFT)
	up = Keymap.from_key(iinput, KEY_SPACE)
	control = Keymap.from_key(iinput, KEY_CTRL)
	speed_up = Keymap.from_mouse(iinput, MOUSE_BUTTON_WHEEL_UP)
	speed_down = Keymap.from_mouse(iinput, MOUSE_BUTTON_WHEEL_DOWN)

func move(delta: float) -> void:
	var basis: Basis = global_transform.basis

	apply_speed()
	move_horizontally(delta)
	move_vertically(delta)
	
	global_position += velocity * delta

func apply_speed() -> void:
	if speed_up.is_just_pressed() and control.is_pressed():
		settings.camera_speed *= 1.1
		scrolled = true
		ResourceSaver.save(settings, settings.resource_path)
	elif speed_down.is_just_pressed() and control.is_pressed():
		settings.camera_speed /= 1.1
		scrolled = true
		ResourceSaver.save(settings, settings.resource_path)

	if settings.camera_speed < 1: settings.camera_speed = 1

	if scrolled or not control.is_pressed(): current_speed = settings.camera_speed
	else: current_speed = settings.camera_speed / 2.0

	if current_speed != last_speed: show_speed_label()
	if not control.is_pressed(): scrolled = false

	last_speed = current_speed

func move_horizontally(delta: float) -> void:
	var target_vel: Vector3 = Vector3.ZERO

	if forward.is_pressed(): target_vel -= basis.z.slide(Vector3.UP).normalized() * current_speed
	if backward.is_pressed(): target_vel += basis.z.slide(Vector3.UP).normalized() * current_speed
	if leftward.is_pressed(): target_vel -= basis.x.slide(Vector3.UP).normalized() * current_speed
	if rightward.is_pressed(): target_vel += basis.x.slide(Vector3.UP).normalized() * current_speed

	if target_vel != Vector3.ZERO:
		velocity = target_vel
	else:
		var cam_rate: float = current_speed * 8
		velocity = velocity.move_toward(target_vel, cam_rate * delta)

func move_vertically(delta: float) -> void:
	if down.is_pressed() and not control.is_pressed():
		global_position -= Vector3.UP * current_speed * delta

	if up.is_pressed():
		global_position += Vector3.UP * current_speed * delta

func turn() -> void:
	var mouse_delta = iinput.get_mouse_delta()
	rotation_degrees.x -= mouse_delta.y * FRAME_STEP * settings.sensitivity
	rotation_degrees.x = clamp(rotation_degrees.x, -90.0, 90.0)
	rotation_degrees.y -= mouse_delta.x * FRAME_STEP * settings.sensitivity

func show_speed_label() -> void:
	speed_label.visible = true
	speed_label.text = "Camera Speed: %.1f" % current_speed
	speed_label.modulate.a = 1

	if speed_label_tween:
		speed_label_tween.kill()
	
	speed_label_tween = create_tween()
	speed_label_tween.tween_interval(3.0)
	speed_label_tween.tween_property(speed_label, "modulate:a", 0.0, 0.5)
	speed_label_tween.tween_callback(speed_label.hide)

func cast(from, dir, dist) -> Dictionary:
	var querry = PhysicsRayQueryParameters3D.create(from, from + dir * dist)
	var out = get_world_3d().direct_space_state.intersect_ray(querry)
	return out

func cast_crosshair() -> Dictionary:
	var from = global_position
	var out = cast(from, -global_basis.z, MAX_CAST_DIST)
	return out

func forward_axis() -> Vector3:
	var hfv = Basis(Vector3.UP, rotation.y) * Vector3.FORWARD
	if abs(hfv.x) > abs(hfv.z): return Vector3(sign(hfv.x), 0, 0)
	else: return Vector3(0, 0, sign(hfv.z))

func right_axis() -> Vector3:
	return forward_axis().cross(Vector3.UP)