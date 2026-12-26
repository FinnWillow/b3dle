@tool
extends Node

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")
const MeshUtil = preload("res://addons/b3dle/core/mesh_util.gd")
const Selector = preload("res://addons/b3dle/core/selector.gd")
const Settings = preload("res://addons/b3dle/core/settings.gd")

@export var ghost_box: PackedScene
@export var camera: Camera
@export var selector: Selector
@export var select_dist: float = 5

var current: int = 0
var ur_helper: EditorUndoRedoManager
var settings: Settings
var place: Keymap
var control: Keymap
var next_prop: Keymap
var prev_prop: Keymap
var delete: Array[Keymap] = []	# 0 or 1
var toggle_ghost: Keymap
var ghost: MeshInstance3D 
var show_ghost: bool = false
var ghost_aabb: AABB

# public facing run functions
func bind_keys(iinput: IInput) -> void:
	place = Keymap.from_mouse(iinput, MOUSE_BUTTON_RIGHT)
	
	delete = [
		Keymap.from_key(iinput, KEY_R),
		Keymap.from_key(iinput, KEY_DELETE)
	]

	toggle_ghost = Keymap.from_key(iinput, KEY_G)

	control = Keymap.from_key(iinput, KEY_CTRL)

	next_prop = Keymap.from_mouse(iinput, MOUSE_BUTTON_WHEEL_UP)
	prev_prop = Keymap.from_mouse(iinput, MOUSE_BUTTON_WHEEL_DOWN)

func start(preview_world: Node3D) -> void:
	ghost = ghost_box.instantiate()
	preview_world.add_child(ghost)
	ghost.mesh = ImmediateMesh.new()
	ghost.visible = false

	ghost_aabb = MeshUtil.get_prop_aabb(held_prop())

func run() -> void:
	if place.is_just_pressed(): place_prop(held_prop())
	if check_delete(): delete_prop()
	if toggle_ghost.is_just_pressed(): show_ghost = !show_ghost

	if next_prop.is_just_pressed() and not control.is_pressed(): 
		current += 1
		change_ghost()
	if prev_prop.is_just_pressed() and not control.is_pressed():
		current -= 1
		change_ghost()

	ghost.visible = false
	if show_ghost: update_gbox()

func change_ghost() -> void:
	current = wrapi(current, 0, len(settings.hotbar))
	ghost_aabb = MeshUtil.get_prop_aabb(held_prop())

# helpers
func held_prop() -> PackedScene:
	if settings.hotbar.is_empty(): return null
	if current > len(settings.hotbar) -1: return null

	return settings.hotbar[current]

func update_gbox() -> void:
	# first, if the ghost is not visible, dont do anything.
	if not show_ghost: return

	# finally, if all went well, show the ghost.
	MeshUtil.make_mesh(ghost.mesh, ghost_aabb)
	ghost.global_position = where_prop_goes()

	ghost.visible = true

func check_delete() -> bool:
	return delete[0].is_just_pressed() or delete[1].is_just_pressed()

func where_prop_goes() -> Vector3:
	var out = camera.cast_crosshair()
	var goes = camera.global_position + (-camera.global_basis.z * select_dist)
	if out: 
		var reach = ghost_aabb.get_support(-out["normal"]).dot(out["normal"])
		goes = out["position"] - out["normal"] * reach
	
	var snap = snapped(goes, Vector3.ONE * settings.grid_snap)
	if out: 
		goes = snap - ((snap - goes).dot(out["normal"]) * out["normal"])
		return goes
	
	return snap

func place_prop(prop: PackedScene) -> void:
	if not prop: return

	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	ur_helper.create_action("Place prop")
	var prop_inst = prop.instantiate()
	ur_helper.add_do_method(root, "add_child", prop_inst, true)
	ur_helper.add_do_property(prop_inst, "owner", root)
	ur_helper.add_do_property(prop_inst, "global_position", where_prop_goes())
	ur_helper.add_do_reference(prop_inst)
	ur_helper.add_undo_method(root, "remove_child", prop_inst)
	selector.add_select_undo_redo(prop_inst)
	ur_helper.commit_action()

func delete_prop() -> void:
	if settings.hotbar.is_empty(): return

	var prop_inst: Node = selector.prop_under_crosshair()
	if not prop_inst: return

	var in_list = false
	for prop in settings.hotbar:
		if not prop: continue
		if prop_inst.scene_file_path == prop.resource_path: 
			in_list = true
			break
	
	if not in_list: return

	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	ur_helper.create_action("Remove prop")
	ur_helper.add_do_method(prop_inst.get_parent(), "remove_child", prop_inst)
	ur_helper.add_undo_reference(prop_inst)
	ur_helper.add_undo_method(prop_inst.get_parent(), "add_child", prop_inst)
	ur_helper.add_undo_property(prop_inst, "owner", root)
	selector.add_select_undo_redo()
	ur_helper.commit_action()
