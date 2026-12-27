@tool
extends Control

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")
const Placer = preload("res://addons/b3dle/core/placer.gd")
const Selector = preload("res://addons/b3dle/core/selector.gd")
const Settings = preload("res://addons/b3dle/core/settings.gd")
const Transformer = preload("res://addons/b3dle/core/transformer.gd")

const SETTINGS_RES = "res://b3dle_settings.tres"

const Mode: Dictionary = {
	SELECT = "Select",
	MOVE = "Move",
	ROTATE = "Rotate",
	SCALE = "Scale"
}

@export var iinput: IInput
@export var camera: Camera
@export var placer: Placer
@export var selector: Selector
@export var transformer: Transformer
@export var preview_world: Node3D
@export var info_panel: RichTextLabel

var settings: Settings
var plugin: EditorPlugin
var toggle_edit_mode: Keymap
var exit_edit_mode: Keymap
var switch_select_mode: Keymap
var switch_move_mode: Keymap
var switch_rotate_mode: Keymap
var switch_scale_mode: Keymap
var ur_ctrl: Keymap
var ur_shift: Keymap
var ur_z: Keymap
var ur_y: Keymap

var edit_mode: bool = false
var mode = Mode.SELECT
var ur_helper: EditorUndoRedoManager

func enter(plugin: EditorPlugin) -> void:
	self.plugin = plugin
	ur_helper = plugin.get_undo_redo()
	iinput.focus_lost.connect(close_edit)

	if ResourceLoader.exists(SETTINGS_RES):
		settings = load(SETTINGS_RES)
	else:
		settings = Settings.new()
		ResourceSaver.save(settings, SETTINGS_RES)
		EditorInterface.get_resource_filesystem().update_file(SETTINGS_RES)

	toggle_edit_mode = Keymap.from_key(iinput, KEY_QUOTELEFT)
	exit_edit_mode = Keymap.from_key(iinput, KEY_ESCAPE)
	switch_select_mode = Keymap.from_key(iinput, KEY_1)
	switch_move_mode   = Keymap.from_key(iinput, KEY_2)
	switch_rotate_mode = Keymap.from_key(iinput, KEY_3)
	switch_scale_mode  = Keymap.from_key(iinput, KEY_4)
	ur_ctrl = Keymap.from_key(iinput, KEY_CTRL)
	ur_shift = Keymap.from_key(iinput, KEY_SHIFT)
	ur_y = Keymap.from_key(iinput, KEY_Y)
	ur_z = Keymap.from_key(iinput, KEY_Z)

	camera.settings = settings
	camera.bind_keys(iinput)
	
	placer.ur_helper = ur_helper
	placer.settings = settings
	placer.bind_keys(iinput)
	placer.start(preview_world)

	selector.ur_helper = ur_helper
	selector.bind_keys(iinput)
	selector.start(preview_world)

	transformer.ur_helper = ur_helper
	transformer.settings = settings
	transformer.camera = camera
	transformer.bind_keys(iinput)
	transformer.start(preview_world)

func run(delta: float) -> void:
	if not visible: return
	run_keys()

	iinput.set_block_events(edit_mode)
	fill_editor_mode_panel()

	if edit_mode:
		placer.can_place = mode == Mode.SELECT

		if mode == Mode.MOVE: transformer.move()
		if mode == Mode.ROTATE: transformer.rotate()
		if mode == Mode.SCALE: transformer.scale()

		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		camera.move(delta)
		camera.turn()
		placer.run()
		selector.run()

		if check_redo(): redo_action()
		elif check_undo(): undo_action()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if iinput.is_mouse_just_pressed(MOUSE_BUTTON_LEFT):
			EditorInterface.get_selection().clear()
			show_settings()

func close_edit():
	if edit_mode == false: return

	edit_mode = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show_settings()

func fill_editor_mode_panel() -> void:
	info_panel.text = ""
	info_panel.text += "Mode: %s\n" % mode

	if settings.hotbar.is_empty() or placer.current >= len(settings.hotbar): return
	var current: PackedScene = settings.hotbar[placer.current]

	if not current: return
	info_panel.text += "Holding: %s\n" % current.resource_path.get_file().get_basename()

func make_visible(visible: bool) -> void:
	self.visible = visible
	make_viewport_visible(visible)
	preview_world.visible = visible
	close_edit()

func make_viewport_visible(visible: bool) -> void:
	if not iinput: return

	if visible:
		iinput.grab_focus()
	else:
		iinput.release_focus()

func run_keys() -> void:
	if exit_edit_mode.is_just_pressed():
		close_edit()

	if toggle_edit_mode.is_just_pressed():
		if edit_mode: close_edit()
		else: 
			edit_mode = true
			placer.change_ghost()

	if switch_select_mode.is_just_pressed(): mode = Mode.SELECT
	if switch_move_mode.is_just_pressed(): mode = Mode.MOVE
	if switch_rotate_mode.is_just_pressed(): mode = Mode.ROTATE
	if switch_scale_mode.is_just_pressed(): mode = Mode.SCALE

func check_undo() -> bool:
	return ur_ctrl.is_pressed() and ur_z.is_just_pressed()

func check_redo() -> bool:
	return (
		ur_ctrl.is_pressed() and ur_shift.is_pressed() and ur_z.is_just_pressed()
	) or (
		ur_ctrl.is_pressed() and ur_y.is_just_pressed()
	)

func undo_action() -> void:
	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	var id = ur_helper.get_object_history_id(root)
	ur_helper.get_history_undo_redo(id).undo()
	

func redo_action() -> void:
	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	var id = ur_helper.get_object_history_id(root)
	ur_helper.get_history_undo_redo(id).redo()

func show_settings() -> void:
	if EditorInterface.get_selection().get_selected_nodes().is_empty():
		EditorInterface.inspect_object(settings)
