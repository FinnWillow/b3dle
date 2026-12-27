@tool
extends Node

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")
const Settings = preload("res://addons/b3dle/core/settings.gd")
const MeshUtil = preload("res://addons/b3dle/core/mesh_util.gd")

var up: Keymap
var down: Keymap
var left: Keymap
var right: Keymap
var forward: Keymap
var backward: Keymap

var camera: Camera
var ur_helper: EditorUndoRedoManager
var settings: Settings

func bind_keys(iinput: IInput) -> void:
	forward = Keymap.from_key(iinput, KEY_UP)
	backward = Keymap.from_key(iinput, KEY_DOWN)
	left = Keymap.from_key(iinput, KEY_LEFT)
	right = Keymap.from_key(iinput, KEY_RIGHT)
	up = Keymap.from_key(iinput, KEY_PAGEUP)
	down = Keymap.from_key(iinput, KEY_PAGEDOWN)

func start(preview_world: Node3D) -> void:
	pass

func move() -> void:
	var dir: Vector3 = Vector3.ZERO

	if forward.is_just_pressed(): dir += camera.forward_axis()
	if backward.is_just_pressed(): dir -= camera.forward_axis()
	if right.is_just_pressed(): dir += camera.right_axis()
	if left.is_just_pressed(): dir -= camera.right_axis()
	if up.is_just_pressed(): dir += Vector3.UP
	if down.is_just_pressed(): dir -= Vector3.UP

	if dir == Vector3.ZERO: return

	var selections = EditorInterface.get_selection().get_transformable_selected_nodes()
	if selections.is_empty(): return

	var new_transforms: Array[Transform3D] = []
	var nodes: Array[Node3D] = []

	var distance = dir * (1 if settings.grid_snap == 0 else settings.grid_snap)
	
	for sel in selections:
		if sel is not Node3D: continue

		var transform: Transform3D = sel.global_transform
		transform.origin += distance
		new_transforms.append(transform)

		nodes.append(sel)
	if not nodes.is_empty():
		ur_helper.create_action("Move selection")
		add_transforms(nodes, new_transforms)
		ur_helper.commit_action()

func rotate() -> void:
	var dir: Vector3 = Vector3.ZERO

	if forward.is_just_pressed(): dir += camera.right_axis()
	if backward.is_just_pressed(): dir -= camera.right_axis()
	if right.is_just_pressed(): dir -= Vector3.UP
	if left.is_just_pressed(): dir += Vector3.UP
	if up.is_just_pressed(): dir += camera.forward_axis()
	if down.is_just_pressed(): dir -= camera.forward_axis()

	if dir == Vector3.ZERO: return
	dir = dir.normalized()

	var selections = EditorInterface.get_selection().get_transformable_selected_nodes()
	if selections.is_empty(): return

	var new_transforms: Array[Transform3D] = []
	var nodes: Array[Node3D] = []

	var angle = deg_to_rad(1 if settings.rotation_snap == 0 else settings.rotation_snap)
	for sel in selections:
		if sel is not Node3D: continue

		var transform: Transform3D = sel.global_transform
		transform.basis = Basis(dir, angle) * transform.basis
		new_transforms.append(transform)

		nodes.append(sel)
	
	if not nodes.is_empty():
		ur_helper.create_action("Rotate selection")
		add_transforms(nodes, new_transforms)
		ur_helper.commit_action()

func scale() -> void:
	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	var axis: Vector3 = Vector3.ZERO
	var grow = 0

	if forward.is_just_pressed(): axis = camera.forward_axis(); grow = 1
	if backward.is_just_pressed(): axis = camera.forward_axis(); grow = -1
	if right.is_just_pressed(): axis = camera.right_axis(); grow = 1
	if left.is_just_pressed(): axis = camera.right_axis(); grow = -1
	if up.is_just_pressed(): axis = Vector3.UP; grow = 1
	if down.is_just_pressed(): axis = Vector3.UP; grow = -1

	if axis == Vector3.ZERO: return

	var selections = EditorInterface.get_selection().get_transformable_selected_nodes()
	if selections.is_empty(): return

	var new_transforms: Array[Transform3D] = []
	var nodes: Array[Node3D] = []
	var targets: Array[Node3D] = []

	for sel in selections:
		if sel is not Node3D: continue
		targets.append(sel)
	
	if targets.is_empty(): return

	ur_helper.create_action("Scale selection")
	var factor = 1 if settings.scale_snap == 0 else settings.scale_snap
	for tar in targets:
		var transform: Transform3D = tar.global_transform
		var basis: Basis = transform.basis
		var best_i = 0
		var best_dot = -1.0
		for i in range(3):
			var cur_dot = abs(basis[i].normalized().dot(axis))
			if cur_dot > best_dot:
				best_i = i
				best_dot = cur_dot
		
		var box_parts = MeshUtil.find_box_parts(tar)
		if not box_parts.is_empty():
			var mesh_node: MeshInstance3D = box_parts[0]
			var shape_node: CollisionShape3D = box_parts[1]

			var new_mesh = mesh_node.mesh.duplicate()
			var size = new_mesh.size
			size[best_i] = max(size[best_i] + grow * factor, factor)
			new_mesh.size = size

			var new_shape = shape_node.shape.duplicate()
			size = new_shape.size
			size[best_i] = max(size[best_i] + grow * factor, factor)
			new_shape.size = size

			ur_helper.add_do_property(mesh_node, "mesh", new_mesh)
			ur_helper.add_undo_property(mesh_node, "mesh", mesh_node.mesh)
			ur_helper.add_do_property(shape_node, "shape", new_shape)
			ur_helper.add_undo_property(shape_node, "shape", shape_node.shape)
			
			if not tar.scene_file_path.is_empty():
				var was = root.is_editable_instance(tar)
				ur_helper.add_do_method(root, "set_editable_instance", tar, true)
				if not was: ur_helper.add_do_method(tar, "set_display_folded", true)
				ur_helper.add_undo_method(root, "set_editable_instance", tar, was)
		else:
			var old = basis[best_i].length()
			var new = max(old + grow * factor, factor)
			basis[best_i] = basis[best_i] * (new / old)
			transform.basis = basis
			new_transforms.append(transform)
			nodes.append(tar)
	
	add_transforms(nodes, new_transforms)
	ur_helper.commit_action()

func add_transforms(nodes: Array[Node3D], new_transforms: Array[Transform3D]):
	for i in range(len(nodes)):
		ur_helper.add_do_property(nodes[i], "global_transform", new_transforms[i])
		ur_helper.add_undo_property(nodes[i], "global_transform", nodes[i].global_transform)