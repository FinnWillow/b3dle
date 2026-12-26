@tool
extends Node

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")
const MeshUtil = preload("res://addons/b3dle/core/mesh_util.gd")

@export var select_box: PackedScene
@export var camera: Camera

var ur_helper: EditorUndoRedoManager
var select: Keymap
var select_mesh: MeshInstance3D

func bind_keys(iinput: IInput) -> void:
	select = Keymap.from_mouse(iinput, MOUSE_BUTTON_LEFT)

func start(preview_world: Node3D) -> void:
	select_mesh = select_box.instantiate()
	preview_world.add_child(select_mesh)
	select_mesh.mesh = ImmediateMesh.new()
	select_mesh.visible = false

func run() -> void:
	if select.is_just_pressed(): select_prop()

	select_mesh.visible = false
	update_sbox()

func update_sbox() -> void:
	var nodes = EditorInterface.get_selection().get_selected_nodes()
	if nodes.is_empty(): return

	var mesh = MeshUtil.find_mesh(nodes[0])
	if not mesh: return
	
	var aabb: AABB = mesh.get_aabb().grow(0.005)

	var a: Vector3 = aabb.position
	var b: Vector3 = aabb.end
	MeshUtil.make_mesh(select_mesh.mesh, a, b)

	select_mesh.global_transform = mesh.global_transform
	select_mesh.visible = true

func select_prop() -> void:
	var root = EditorInterface.get_edited_scene_root()
	if not root: return
	
	var out = camera.cast_crosshair()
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