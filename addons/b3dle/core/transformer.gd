@tool
extends Node

const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")
const Camera = preload("res://addons/b3dle/core/camera.gd")
const Settings = preload("res://addons/b3dle/core/settings.gd")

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
		commit_transforms(nodes, new_transforms, "Move selection")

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
		commit_transforms(nodes, new_transforms, "Rotate selection")

func scale() -> void:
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

	var factor = 1 if settings.scale_snap == 0 else settings.scale_snap
	for sel in selections:
		if sel is not Node3D: continue

		var transform: Transform3D = sel.global_transform
		var basis: Basis = transform.basis
		var best_i = 0
		var best_dot = -1.0
		for i in range(3):
			var cur_dot = abs(basis[i].normalized().dot(axis))
			if cur_dot > best_dot:
				best_i = i
				best_dot = cur_dot
			
		var old = basis[best_i].length()
		var new = max(old + grow * factor, factor)
		basis[best_i] = basis[best_i] * (new / old)
		transform.basis = basis
		new_transforms.append(transform)

		nodes.append(sel)
	
	if not nodes.is_empty():
		commit_transforms(nodes, new_transforms, "Scale selection")

func commit_transforms(nodes: Array[Node3D], new_transforms: Array[Transform3D], action_name):
	ur_helper.create_action(action_name)
	for i in range(len(nodes)):
		ur_helper.add_do_property(nodes[i], "global_transform", new_transforms[i])
		ur_helper.add_undo_property(nodes[i], "global_transform", nodes[i].global_transform)
	ur_helper.commit_action()