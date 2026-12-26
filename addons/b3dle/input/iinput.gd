@tool
extends SubViewportContainer

var block_events: bool = false

var down: Dictionary[Key, int] = {}
var held: Array[Key] = []
var up: Dictionary[Key, int] = {}

var mouse_delta: Vector2
var mouse_frame: int

var mouse_down: Dictionary[MouseButton, int] = {}
var mouse_held: Array[MouseButton] = []
var mouse_up: Dictionary[MouseButton, int] = {}

signal focus_lost

## Returns [code]true[/code] only on the frame where [param key] was pressed.
func is_key_just_pressed(key: Key) -> bool:
	return key in down and down[key] == Engine.get_process_frames()

## Returns [code]true[/code] only on the frame where [param key] was released.
func is_key_just_released(key: Key) -> bool:
	return key in up and up[key] == Engine.get_process_frames()

## Returns [code]true[/code] while the [param key] is held.
func is_key_pressed(key: Key) -> bool:
	return key in held

## Returns [code]true[/code] only on the frame where mouse [param button] was pressed.
func is_mouse_just_pressed(button: MouseButton) -> bool:
	return button in mouse_down and mouse_down[button] == Engine.get_process_frames()

## Returns [code]true[/code] only on the frame where mouse [param button] was released.
func is_mouse_just_released(button: MouseButton) -> bool:
	return button in mouse_up and mouse_up[button] == Engine.get_process_frames()

## Returns [code]true[/code] while the mouse [param button] is held.
func is_mouse_pressed(button: MouseButton) -> bool:
	return button in mouse_held

## Returns the [code]mouse delta[/code] as a Vector2, representing how much did the mouse move this frame.
func get_mouse_delta() -> Vector2:
	if mouse_frame != Engine.get_process_frames():
		return Vector2.ZERO
	
	return mouse_delta

func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey:
		check_in(event, down, held, up, event.physical_keycode)
	
	elif event is InputEventMouseMotion:
		var frame = Engine.get_process_frames()
		if mouse_frame != frame:
			mouse_delta = Vector2.ZERO
		
		mouse_frame = frame
		mouse_delta += event.screen_relative

	elif event is InputEventMouseButton:
		check_in(event, mouse_down, mouse_held, mouse_up, event.button_index)

	if block_events:
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_EXIT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		clear()
		focus_lost.emit()

func check_in(
	event: InputEvent, 
	d_down: Dictionary, 
	d_held: Array, 
	d_up: Dictionary, 
	key
) -> void:
	if event.is_pressed() and not event.is_echo():
		d_down[key] = Engine.get_process_frames()
		if key not in d_held: d_held.append(key)
	elif event.is_released():
		d_up[key] = Engine.get_process_frames()
		d_held.erase(key)

## Switch event blocking on or off based on [param enabled]'s state.
##
## Note: this makes it so accept_event() is ran every time a event goes through the input
##	handler, causing all godot side keybinds to be disabled. 
func set_block_events(enabled: bool) -> void:
	block_events = enabled

## Check the current state of event blocking.
func is_blocking_events() -> bool:
	return block_events

func clear() -> void:
	block_events = false
	down = {}
	held = []
	up = {}
	mouse_delta = Vector2.ZERO
	mouse_frame = 0
	mouse_down = {}
	mouse_held = []
	mouse_up = {}