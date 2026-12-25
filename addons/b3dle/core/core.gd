@tool
extends Control

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")
const Placer = preload("res://addons/b3dle/core/placer.gd")

const Mode: Dictionary = {
	SELECT = "Select",
	MOVE = "Move",
	ROTATE = "Rotate",
	SCALE = "Scale"
}

@export var iinput: IInput
@export var camera: Camera
@export var placer: Placer
@export var preview_world: Node3D
@export var info_panel: RichTextLabel

@onready var plugin: EditorPlugin

var toggle_edit_mode: Keymap
var exit_edit_mode: Keymap
var switch_select_mode: Keymap
var switch_move_mode: Keymap
var switch_rotate_mode: Keymap
var switch_scale_mode: Keymap

var edit_mode: bool = false
var mode = Mode.SELECT

func enter(plugin: EditorPlugin) -> void:
	self.plugin = plugin

	toggle_edit_mode = Keymap.from_key(iinput, KEY_QUOTELEFT)
	exit_edit_mode = Keymap.from_key(iinput, KEY_ESCAPE)
	switch_select_mode = Keymap.from_key(iinput, KEY_1)
	switch_move_mode   = Keymap.from_key(iinput, KEY_2)
	switch_rotate_mode = Keymap.from_key(iinput, KEY_3)
	switch_scale_mode  = Keymap.from_key(iinput, KEY_4)

	camera.bind_keys(iinput)
	placer.start(preview_world)
	placer.bind_keys(iinput)
	placer.ur_helper = plugin.get_undo_redo()

func run(delta: float) -> void:
	run_keys()

	iinput.set_block_events(edit_mode)
	fill_editor_mode_panel()

	if edit_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.move(delta)
		camera.turn()
		placer.run()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func fill_editor_mode_panel() -> void:
	info_panel.text = ""
	info_panel.text += "Mode: %s" % mode

func make_visible(visible: bool) -> void:
	self.visible = visible
	make_viewport_visible(visible)

func make_viewport_visible(visible: bool) -> void:
	if not iinput: return

	if visible:
		iinput.grab_focus()
	else:
		iinput.release_focus()

func run_keys() -> void:
	if exit_edit_mode.is_just_pressed():
		edit_mode = false

	if toggle_edit_mode.is_just_pressed():
		edit_mode = !edit_mode

	if switch_select_mode.is_just_pressed(): mode = Mode.SELECT
	if switch_move_mode.is_just_pressed(): mode = Mode.MOVE
	if switch_rotate_mode.is_just_pressed(): mode = Mode.ROTATE
	if switch_scale_mode.is_just_pressed(): mode = Mode.SCALE

