@tool
extends Camera3D

const Core = preload("res://addons/b3dle/core/core.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const IInput = preload("res://addons/b3dle/input/iinput.gd")

@export var core: Core
@export var speed_label: RichTextLabel
@export var iinput: IInput
@export var fly_speed: float = 3

@onready var forward = Keymap.from_key(iinput, KEY_W)
@onready var backward = Keymap.from_key(iinput, KEY_S)
@onready var leftward = Keymap.from_key(iinput, KEY_A)
@onready var rightward = Keymap.from_key(iinput, KEY_D)
@onready var down = Keymap.from_key(iinput, KEY_SHIFT)
@onready var up = Keymap.from_key(iinput, KEY_SPACE)
@onready var control = Keymap.from_key(iinput, KEY_CTRL)
@onready var speed_up = Keymap.from_mouse(iinput, MOUSE_BUTTON_WHEEL_UP)
@onready var speed_down = Keymap.from_mouse(iinput, MOUSE_BUTTON_WHEEL_DOWN)

var speed = 3
var velocity = Vector3.ZERO
var last_speed = speed
var speed_label_tween: Tween
var scrolled: bool

func _ready() -> void:
	cull_mask |= 1 << 25

func _process(delta: float) -> void:
	if not core.in_edit(): return
	update_speed()
	update_position(delta)

func update_position(delta: float):
	# set up
	var basis: Basis = global_transform.basis
	var target_vel: Vector3 = Vector3.ZERO

	# move horizontally (sliding)
	if forward.is_pressed():
		target_vel -= basis.z.slide(Vector3.UP).normalized() * speed

	if backward.is_pressed():
		target_vel += basis.z.slide(Vector3.UP).normalized() * speed

	if leftward.is_pressed():
		target_vel -= basis.x.slide(Vector3.UP).normalized() * speed

	if rightward.is_pressed():
		target_vel += basis.x.slide(Vector3.UP).normalized() * speed

	# calculate the velocity
	if target_vel != Vector3.ZERO:
		velocity = target_vel
	else:
		var cam_rate: float = speed * 8
		velocity = velocity.move_toward(target_vel, cam_rate * delta)
	
	# apply velocity
	global_position += velocity * delta

	# move vertically (with no slide)
	if down.is_pressed() and not control.is_pressed():
		global_position -= Vector3.UP * speed * delta

	if up.is_pressed():
		global_position += Vector3.UP * speed * delta

func update_speed():
	if scrolled or not control.is_pressed():
		speed = fly_speed
	else:
		speed = fly_speed / 2.0

	# show label if speed is different
	if speed != last_speed:
		show_speed_label()

	last_speed = speed

func show_speed_label():
	# set up the label
	speed_label.visible = true
	speed_label.text = "Camera Speed: %.1f" % speed
	speed_label.modulate.a = 1

	# reset and show the label's tween
	if speed_label_tween: speed_label_tween.kill()
	speed_label_tween = create_tween()
	speed_label_tween.tween_interval(3.0)
	speed_label_tween.tween_property(speed_label, "modulate:a", 0.0, 0.5)
	speed_label_tween.tween_callback(speed_label.hide)