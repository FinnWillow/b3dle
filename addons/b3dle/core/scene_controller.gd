@tool
extends SubViewportContainer

"""
The input handler of the plugin.

It should be the place where all the keybinds are handled,
not only now but in the future as well. You should not have
the need to enter this file to add new keybinds.
"""

const Util = preload("res://addons/b3dle/core/util.gd")

@export var prev_world: Node3D
@export var camera: Camera3D
@export var cheat_sheet: Control
@export var cam_speed_label: RichTextLabel 
@export var cam_fly_speed: float = 3
@export var cam_sensitivity: float = 1
@export var ghost_distance: float = 5

const Box = preload("res://addons/b3dle/prefabs/box.tscn")
const FRAME_STEP = 60.0 / 10000.0
const MAX_CAST_DIST = 1000.0

var plugin: EditorPlugin
var undo: EditorUndoRedoManager

var is_in_edit_mode: bool
var is_forward: bool
var is_backward: bool
var is_leftward: bool
var is_rightward: bool
var is_upward: bool
var is_downward: bool
var is_control: bool
var scrolled: bool

var cam_speed: float = cam_fly_speed
var last_cam_speed: float
var cam_pitch: float
var cam_velocoty: Vector3
var cam_yaw: float
var cam_speed_label_tween: Tween
var ghost: StaticBody3D

const HOR_PLANE: Vector3 = Vector3(1, 0, 1)

func _ready() -> void:
	focus_exited.connect(reset_flags)
	ghost = Box.instantiate()
	prev_world.add_child(ghost)
	ghost.global_position = where_prop_goes()
	ghost.collision_layer = 0
	ghost.visible = false

func _process(delta: float) -> void:
	if plugin and not undo:
		undo = plugin.get_undo_redo()

	if not is_in_edit_mode:
		return
	
	var basis: Basis = camera.global_transform.basis
	var target_vel: Vector3 = Vector3.ZERO

	if scrolled or not is_control:
		cam_speed = cam_fly_speed
	else:
		cam_speed = cam_fly_speed / 2.0

	if cam_speed != last_cam_speed:
		show_speed_label()

	last_cam_speed = cam_speed

	if is_forward:
		target_vel -= basis.z.slide(Vector3.UP).normalized() * cam_speed

	if is_backward:
		target_vel += basis.z.slide(Vector3.UP).normalized() * cam_speed

	if is_leftward:
		target_vel -= basis.x.slide(Vector3.UP).normalized() * cam_speed

	if is_rightward:
		target_vel += basis.x.slide(Vector3.UP).normalized() * cam_speed

	if target_vel != Vector3.ZERO:
		cam_velocoty = target_vel
	else:
		var cam_rate: float = cam_speed * 8
		cam_velocoty = cam_velocoty.move_toward(target_vel, cam_rate * delta)
	
	camera.global_position += cam_velocoty * delta

	if is_downward and not is_control:
		camera.global_position -= Vector3.UP * cam_speed * delta

	if is_upward:
		camera.global_position += Vector3.UP * cam_speed * delta

	if ghost.visible:
		ghost.global_position = where_prop_goes()


func show_speed_label():
	cam_speed_label.visible = true
	cam_speed_label.text = "Camera Speed: %.1f" % cam_speed
	cam_speed_label.modulate.a = 1
	if cam_speed_label_tween:
		cam_speed_label_tween.kill()
	cam_speed_label_tween = create_tween()
	cam_speed_label_tween.tween_interval(3.0)
	cam_speed_label_tween.tween_property(cam_speed_label, "modulate:a", 0.0, 0.5)
	cam_speed_label_tween.tween_callback(cam_speed_label.hide)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key: Key = event.physical_keycode
		if event.is_pressed() and not event.is_echo():
			if key == KEY_ESCAPE: is_in_edit_mode = false
			if key == KEY_QUOTELEFT: is_in_edit_mode = !is_in_edit_mode
			if key == KEY_H: cheat_sheet.visible = !cheat_sheet.visible
			if key == KEY_W: is_forward = true
			if key == KEY_S: is_backward = true
			if key == KEY_A: is_leftward = true
			if key == KEY_D: is_rightward = true
			if key == KEY_SPACE: is_upward = true
			if key == KEY_CTRL: is_control = true
			if key == KEY_SHIFT: is_downward = true
			if key == KEY_R or key == KEY_DELETE: delete_prop()
			if key == KEY_U: ghost.visible = !ghost.visible

		if event.is_released():
			if key == KEY_W: is_forward = false
			if key == KEY_S: is_backward = false
			if key == KEY_A: is_leftward = false
			if key == KEY_D: is_rightward = false
			if key == KEY_SPACE: is_upward = false
			if key == KEY_CTRL: is_control = false; scrolled = false;
			if key == KEY_SHIFT: is_downward = false

		if is_in_edit_mode:
			accept_event()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	elif event is InputEventMouseMotion:
		var mouse_rel = event.screen_relative

		if is_in_edit_mode:
			cam_pitch -= mouse_rel.y
			cam_yaw -= mouse_rel.x
			cam_pitch = clamp(cam_pitch, -256.0, 256.0)
			camera.rotation = Vector3(cam_pitch, cam_yaw, 0) * FRAME_STEP * cam_sensitivity

	elif event is InputEventMouseButton:
		var bindex = event.button_index
		if is_in_edit_mode and event.is_pressed():
			if is_control and bindex == MOUSE_BUTTON_WHEEL_DOWN:
				scrolled = true
				cam_fly_speed *= 1.1
			if is_control and bindex == MOUSE_BUTTON_WHEEL_DOWN:
				scrolled = true
				cam_fly_speed /= 1.1

			if bindex == MOUSE_BUTTON_RIGHT:
				place_prop()

			if bindex == MOUSE_BUTTON_LEFT:
				select_prop()

		if cam_fly_speed < 1:
			cam_fly_speed = 1

func cast(from, dir, dist) -> Dictionary:
	var querry = PhysicsRayQueryParameters3D.create(from, from + dir * dist)
	var out = camera.get_world_3d().direct_space_state.intersect_ray(querry)
	return out

func cast_crosshair():
	var from = camera.global_position
	var out = cast(from, -camera.global_basis.z, MAX_CAST_DIST)
	return out

func where_prop_goes():
	var out = cast_crosshair()
	var goes = camera.global_position + (-camera.global_basis.z * ghost_distance)
	if out: goes = out["position"] + out["normal"] * 0.5
	return goes

func place_prop():
	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	undo.create_action("Place box")
	var box_inst = Box.instantiate()
	undo.add_do_method(root, "add_child", box_inst, true)
	undo.add_do_property(box_inst, "owner", root)
	undo.add_do_property(box_inst, "global_position", where_prop_goes())
	undo.add_do_reference(box_inst)
	undo.add_undo_method(root, "remove_child", box_inst)
	undo.commit_action()

func delete_prop():
	if not is_in_edit_mode: return

	var out = cast_crosshair()
	if not out: return

	var box: Node = out["collider"]
	if box.scene_file_path != Box.resource_path: return

	var root = EditorInterface.get_edited_scene_root()
	if not root: return

	undo.create_action("Remove box")
	undo.add_do_method(root, "remove_child", box)
	undo.add_undo_reference(box)
	undo.add_undo_method(root, "add_child", box)
	undo.add_undo_property(box, "owner", root)
	undo.commit_action()

func select_prop():
	if not is_in_edit_mode: return

	var out = cast_crosshair()
	if not out: return

	var col: Node = out["collider"]
	var sel = EditorInterface.get_selection()
	sel.clear()
	sel.add_node(col)

func reset_flags():
	is_in_edit_mode = false
	is_forward = false
	is_backward = false
	is_leftward = false
	is_rightward = false
	is_upward = false
	is_downward = false
	is_control = false
	scrolled = false
	ghost.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cam_velocoty = Vector3.ZERO
