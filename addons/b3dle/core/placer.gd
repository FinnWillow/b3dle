@tool
extends Node

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")

const MAX_CAST_DIST = 1000.0
const TEMP_GRID_SNAP = 0.1

@export var beta_prop: PackedScene
@export var select_box: PackedScene
@export var ghost_box: PackedScene
@export var camera: Camera3D
@export var select_dist: float = 5

var ur_helper: EditorUndoRedoManager
var place: Keymap
var select: Keymap
var delete: Array[Keymap] = []	# 0 or 1
var undo: Array[Keymap] = []	# 0 + 1 - 2
var redo: Array[Keymap] = []	# 0 + 1 + 2 or 0 + 3
var toggle_ghost: Keymap
var selector: MeshInstance3D 
var ghost: MeshInstance3D 
var show_ghost: bool = false
var ghost_aabb: AABB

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

	toggle_ghost = Keymap.from_key(iinput, KEY_G)

func start(preview_world: Node3D) -> void:
	selector = select_box.instantiate()
	preview_world.add_child(selector)
	selector.mesh = ImmediateMesh.new()
	selector.visible = false
	
	ghost = ghost_box.instantiate()
	preview_world.add_child(ghost)
	ghost.mesh = ImmediateMesh.new()
	ghost.visible = false

	ghost_aabb = get_prop_aabb(beta_prop)

func run() -> void:
	if place.is_just_pressed(): place_prop(beta_prop)
	if select.is_just_pressed(): select_prop()
	if check_delete(): delete_prop(beta_prop)

	if check_redo(): redo_action()
	elif check_undo(): undo_action()

	if toggle_ghost.is_just_pressed(): show_ghost = !show_ghost
	
	selector.visible = false
	ghost.visible = false

	if show_ghost: update_gbox()

	update_sbox()
	
func update_gbox() -> void:
	# first, if the ghost is not visible, dont do anything.
	if not show_ghost: return

	# finally, if all went well, show the ghost.
	make_mesh(ghost.mesh, ghost_aabb.position, ghost_aabb.end)
	ghost.global_position = where_prop_goes()

	ghost.visible = true

func get_prop_aabb(prop: PackedScene) -> AABB:
	var root = prop.instantiate()
	var mesh = root
	if mesh is not MeshInstance3D:
		mesh = mesh.find_children("*", "MeshInstance3D")[0]
	
	var aabb: AABB = AABB()
	if mesh is MeshInstance3D:
		aabb = mesh.get_aabb().grow(0.005)
	
	root.free()
	return aabb

# helpers
func update_sbox() -> void:
	# get the currently selected node. if none found, return.
	var node = EditorInterface.get_selection().get_selected_nodes()
	if len(node) == 0: return

	# get that nodes mesh. by default, it might be the root. 
	# otherwise, find the first child.
	var mesh = node[0]
	if mesh is not MeshInstance3D:
		mesh = mesh.find_children("*", "MeshInstance3D")[0]
	
	# if after the last step the mesh is still not a MeshInstance3D, return.
	if mesh is not MeshInstance3D: return

	# get the AABB of thhe mesh and grow it by a small amount
	var aabb: AABB = mesh.get_aabb().grow(0.005)
	var a: Vector3 = aabb.position
	var b: Vector3 = aabb.end
	make_mesh(selector.mesh, a, b)

	selector.global_transform = mesh.global_transform
	selector.visible = true

func make_mesh(mesh: ImmediateMesh, a: Vector3, b: Vector3) -> void:
	# bottom vertices
	var bottom_aa = Vector3(a.x, a.y, a.z)
	var bottom_ab = Vector3(a.x, a.y, b.z)
	var bottom_ba = Vector3(b.x, a.y, a.z)
	var bottom_bb = Vector3(b.x, a.y, b.z)

	# top vertices
	var top_aa = Vector3(a.x, b.y, a.z)
	var top_ab = Vector3(a.x, b.y, b.z)
	var top_ba = Vector3(b.x, b.y, a.z)
	var top_bb = Vector3(b.x, b.y, b.z)

	# draw immediate mesh lines
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)

	# ----- bottom --------------
	# aa -> ab
	mesh.surface_add_vertex(bottom_aa)
	mesh.surface_add_vertex(bottom_ab)

	# ab -> bb
	mesh.surface_add_vertex(bottom_ab)
	mesh.surface_add_vertex(bottom_bb)

	# bb -> ba
	mesh.surface_add_vertex(bottom_bb)
	mesh.surface_add_vertex(bottom_ba)

	# ba -> aa
	mesh.surface_add_vertex(bottom_ba)
	mesh.surface_add_vertex(bottom_aa)

	# ----- top ------------------
	# aa -> ab
	mesh.surface_add_vertex(top_aa)
	mesh.surface_add_vertex(top_ab)

	# ab -> bb
	mesh.surface_add_vertex(top_ab)
	mesh.surface_add_vertex(top_bb)

	# bb -> ba
	mesh.surface_add_vertex(top_bb)
	mesh.surface_add_vertex(top_ba)

	# ba -> aa
	mesh.surface_add_vertex(top_ba)
	mesh.surface_add_vertex(top_aa)

	# ----- sides ----------------- 
	# bottom aa -> top aa
	mesh.surface_add_vertex(bottom_aa)
	mesh.surface_add_vertex(top_aa)

	# bottom ab -> top ab
	mesh.surface_add_vertex(bottom_ab)
	mesh.surface_add_vertex(top_ab)

	# bottom bb -> top bb
	mesh.surface_add_vertex(bottom_bb)
	mesh.surface_add_vertex(top_bb)

	# bottom ba -> top ba
	mesh.surface_add_vertex(bottom_ba)
	mesh.surface_add_vertex(top_ba)

	mesh.surface_end()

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
	var goes = camera.global_position + (-camera.global_basis.z * select_dist)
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
	add_select_undo_redo(prop_inst)
	ur_helper.commit_action()
	

func select_prop() -> void:
	var root = EditorInterface.get_edited_scene_root()
	if not root: return
	
	var out = cast_crosshair()
	if not out: return

	ur_helper.create_action("Select prop", UndoRedo.MERGE_DISABLE, root)
	add_select_undo_redo(out["collider"])
	ur_helper.commit_action()

func add_select_undo_redo(node: Node = null):
	var sel = EditorInterface.get_selection()
	var nodes = sel.get_selected_nodes()

	ur_helper.add_do_method(sel, "clear")
	if node != null:
		ur_helper.add_do_method(sel, "add_node", node)

	ur_helper.add_undo_method(sel, "clear")
	for n in nodes:
		ur_helper.add_undo_method(sel, "add_node", n)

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
	add_select_undo_redo()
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
