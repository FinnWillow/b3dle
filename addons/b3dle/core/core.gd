@tool
extends Control

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")
const Placer = preload("res://addons/b3dle/core/placer.gd")

@export var iinput: IInput
@export var camera: Camera
@export var placer: Placer
@export var preview_world: Node3D

@onready var plugin: EditorPlugin
var toggle_edit_mode: Keymap
var exit_edit_mode: Keymap
var edit_mode: bool = false

func enter(plugin: EditorPlugin) -> void:
	self.plugin = plugin

	toggle_edit_mode = Keymap.from_key(iinput, KEY_QUOTELEFT)
	exit_edit_mode = Keymap.from_key(iinput, KEY_ESCAPE)
	camera.bind_keys(iinput)

	placer.start(preview_world)
	placer.bind_keys(iinput)
	placer.ur_helper = plugin.get_undo_redo()

func make_visible(visible: bool) -> void:
	self.visible = visible
	make_viewport_visible(visible)

func run(delta: float) -> void:
	bind_keys()

	iinput.set_block_events(edit_mode)

	if edit_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.move(delta)
		camera.turn()
		placer.run()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func make_viewport_visible(visible: bool) -> void:
	if not iinput: return

	if visible:
		iinput.grab_focus()
	else:
		iinput.release_focus()

func bind_keys() -> void:
	if exit_edit_mode.is_just_pressed():
		edit_mode = false

	if toggle_edit_mode.is_just_pressed():
		edit_mode = !edit_mode

