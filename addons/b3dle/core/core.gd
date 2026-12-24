@tool
extends Control

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")

@export var iinput: IInput
@export var camera: Camera

var toggle_edit_mode: Keymap
var exit_edit_mode: Keymap
var edit_mode: bool = false

func _ready() -> void:
	toggle_edit_mode = Keymap.from_key(iinput, KEY_QUOTELEFT)
	exit_edit_mode = Keymap.from_key(iinput, KEY_ESCAPE)
	camera.bind_keys(iinput)

func _process(delta: float) -> void:
	bind_edit_mode()

	iinput.set_block_events(edit_mode)

	if edit_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.move(delta)
		camera.turn()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func make_visible(visible: bool):
	self.visible = visible
	make_viewport_visible(visible)

func make_viewport_visible(visible: bool):
	if not iinput: return

	if visible:
		iinput.grab_focus()
	else:
		iinput.release_focus()

func bind_edit_mode():
	if exit_edit_mode.is_just_pressed():
		edit_mode = false

	if toggle_edit_mode.is_just_pressed():
		edit_mode = !edit_mode

