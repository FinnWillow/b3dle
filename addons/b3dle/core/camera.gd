@tool
extends Camera3D

const Keymap = preload("res://addons/b3dle/input/keymap.gd")

@export var speed_label: RichTextLabel

var forward = Keymap.from_key(KEY_W)
var backward = Keymap.from_key(KEY_S)
var leftward = Keymap.from_key(KEY_A)
var rightward = Keymap.from_key(KEY_D)
var down = Keymap.from_key(KEY_SHIFT)
var up = Keymap.from_key(KEY_SPACE)
var control = Keymap.from_key(KEY_CTRL)
var speed_up = Keymap.from_mouse(MOUSE_BUTTON_WHEEL_UP)
var speed_down = Keymap.from_mouse(MOUSE_BUTTON_WHEEL_DOWN)
var mouse_delta = Keymap.get_mouse_delta()

var speed = 3
var velocity = Vector3.ZERO
var last_speed = speed
var speed_label_tween: Tween

func _ready() -> void:
	cull_mask |= 1 << 25

func _process(delta: float) -> void:
	var basis: Basis = global_transform.basis
	var target_vel: Vector3 = Vector3.ZERO

	# if scrolled or not is_control:
	# 	cam_speed = cam_fly_speed
	# else:
	# 	cam_speed = cam_fly_speed / 2.0

	if speed != last_speed:
		show_speed_label()

	last_speed = speed

	if forward.is_pressed():
		target_vel -= basis.z.slide(Vector3.UP).normalized() * speed

	if backward.is_pressed():
		target_vel += basis.z.slide(Vector3.UP).normalized() * speed

	if leftward.is_pressed():
		target_vel -= basis.x.slide(Vector3.UP).normalized() * speed

	if rightward.is_pressed():
		target_vel += basis.x.slide(Vector3.UP).normalized() * speed

	if target_vel != Vector3.ZERO:
		velocity = target_vel
	else:
		var cam_rate: float = speed * 8
		velocity = velocity.move_toward(target_vel, cam_rate * delta)
	
	global_position += velocity * delta

	if down.is_pressed() and not control:
		global_position -= Vector3.UP * speed * delta

	if up.is_pressed():
		global_position += Vector3.UP * speed * delta

func show_speed_label():
	speed_label.visible = true
	speed_label.text = "Camera Speed: %.1f" % speed
	speed_label.modulate.a = 1

	if speed_label_tween:
		speed_label_tween.kill()
	
	speed_label_tween = create_tween()
	speed_label_tween.tween_interval(3.0)
	speed_label_tween.tween_property(speed_label, "modulate:a", 0.0, 0.5)
	speed_label_tween.tween_callback(speed_label.hide)