@tool
extends Node

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")

const MAX_CAST_DIST = 1000.0
const TEMP_GRID_SNAP = 1

@export var beta_prop: PackedScene
@export var camera: Camera3D
@export var ghost_dist: float = 5

var ur_helper: EditorUndoRedoManager
var place: Keymap
var select: Keymap
var delete = [Keymap] # 0 or 1
var undo = [Keymap]   # 0 + 1 - 2
var redo = [Keymap]	  # 0 + 1 + 2 or 0 + 3
var ghost = Node3D

# public facing run functions

func bind_keys(iinput: IInput) -> void:
	place = Keymap.from_mouse(iinput, MOUSE_BUTTON_RIGHT)
	select = Keymap.from_mouse(iinput, MOUSE_BUTTON_LEFT)
	
	delete = [
		Keymap.from_key(iinput, KEY_R),
		Keymap.from_key(iinput, KEY_DELETE)
	]

	undo = [
		Keymap.from_key(iinput, KEY_CTRL),
		Keymap.from_key(iinput, KEY_Z),
	]

	redo = [
		Keymap.from_key(iinput, KEY_CTRL),
		Keymap.from_key(iinput, KEY_SHIFT), Keymap.from_key(iinput, KEY_Z),
		Keymap.from_key(iinput, KEY_Y)
	]

func start(preview_world: Node3D) -> void:
	ghost = beta_prop.instantiate()
	preview_world.add_child(ghost)
	ghost.global_position = where_prop_goes()
	ghost.collision_layer = 0

func run() -> void:
	if place.is_just_pressed(): place_prop(beta_prop)
	if select.is_just_pressed(): select_prop()
	if check_delete(): delete_prop(beta_prop)
	if check_redo(): redo_action()
	elif check_undo(): undo_action()

	ghost.global_position = where_prop_goes()

# helpers

func check_delete() -> bool:
	return delete[0].is_just_pressed() or delete[1].is_just_pressed()

func check_undo() -> bool:
	return undo[0].is_pressed() and undo[1].is_just_pressed()

func check_redo() -> bool:
	return (
		redo[0].is_pressed() and redo[1].is_pressed() and redo[2].is_just_pressed()
	) or (
		redo[0].is_pressed() and redo[3].is_just_pressed()
	)

func cast(from, dir, dist) -> Dictionary:
	var querry = PhysicsRayQueryParameters3D.create(from, from + dir * dist)
	var out = camera.get_world_3d().direct_space_state.intersect_ray(querry)
	return out

func cast_crosshair() -> Dictionary:
	var from = camera.global_position
	var out = cast(from, -camera.global_basis.z, MAX_CAST_DIST)
	return out

func where_prop_goes() -> Vector3:
	var out = cast_crosshair()
	var goes = camera.global_position + (-camera.global_basis.z * ghost_dist)
	if out: goes = out["position"] + out["normal"] * 0.5
	return snapped(goes, Vector3.ONE * TEMP_GRID_SNAP) 

func place_prop(prop: PackedScene) -> void:
	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	ur_helper.create_action("Place prop")
	var prop_inst = prop.instantiate()
	ur_helper.add_do_method(root, "add_child", prop_inst, true)
	ur_helper.add_do_property(prop_inst, "owner", root)
	ur_helper.add_do_property(prop_inst, "global_position", where_prop_goes())
	ur_helper.add_do_reference(prop_inst)
	ur_helper.add_undo_method(root, "remove_child", prop_inst)
	ur_helper.commit_action()

func select_prop() -> void:
	var out = cast_crosshair()
	if not out: return

	var col: Node = out["collider"]
	var sel = EditorInterface.get_selection()
	sel.clear()
	sel.add_node(col)

func delete_prop(prop: PackedScene) -> void:
	var out = cast_crosshair()
	if not out: return

	var prop_inst: Node = out["collider"]
	if prop_inst.scene_file_path != prop.resource_path: return

	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	ur_helper.create_action("Remove prop")
	ur_helper.add_do_method(root, "remove_child", prop_inst)
	ur_helper.add_undo_reference(prop_inst)
	ur_helper.add_undo_method(root, "add_child", prop_inst)
	ur_helper.add_undo_property(prop_inst, "owner", root)
	ur_helper.commit_action()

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
