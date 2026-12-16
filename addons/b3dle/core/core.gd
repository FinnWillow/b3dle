@tool
extends Control

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")

@export var iinput: IInput

@onready var esc: Keymap = Keymap.from_key(iinput, KEY_ESCAPE)
@onready var mode: Keymap = Keymap.from_key(iinput, KEY_QUOTELEFT)

var is_in_edit: bool = false

func _process(delta: float) -> void:
	update_edit_mode()

func _exit_tree() -> void:
	

func make_visible(visible: bool):
	self.visible = visible
	make_viewport_visible(visible)

func make_viewport_visible(visible: bool) -> void:
	if not iinput: return

	if visible: 
		iinput.grab_focus()
	else:
		iinput.release_focus()

func update_edit_mode() -> void:
	if esc.is_just_pressed(): 
		is_in_edit = false

	if mode.is_just_pressed():
		set_edit()

	iinput.set_block_events(is_in_edit)

func set_edit(mode = null) -> void:
	if mode == null:
		is_in_edit = !is_in_edit
		return
	if typeof(mode) == TYPE_BOOL:
		is_in_edit = mode

func in_edit() -> bool:
	return is_in_edit and not is_part_of_edited_scene()
