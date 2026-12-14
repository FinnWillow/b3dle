const IInput = preload("res://addons/b3dle/input/input_handler.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")

enum Kind { KEY, MOUSE }

var iinput: IInput
var kind: Kind
var key: int

func _init(kind: Kind, key) -> void:
	self.kind = kind
	self.key = key

static func from_key(key: Key) -> Keymap:
	return new(Kind.KEY, key)

static func from_mouse(button: MouseButton) -> Keymap:
	return new(Kind.MOUSE, button)

func is_pressed() -> bool:
	if kind == Kind.KEY:
		return iinput.is_key_pressed(key)
	elif kind == Kind.MOUSE:
		return iinput.is_mouse_pressed(key)
	
	return false

func is_just_pressed() -> bool:
	if kind == Kind.KEY:
		return iinput.is_key_just_pressed(key)
	elif kind == Kind.MOUSE:
		return iinput.is_mouse_just_pressed(key)
	
	return false

func is_just_released() -> bool:
	if kind == Kind.KEY:
		return iinput.is_key_just_pressed(key)
	elif kind == Kind.MOUSE:
		return iinput.is_mouse_just_pressed(key)
	
	return false

static func get_mouse_delta() -> Vector2:
	return iinput.get_mouse_delta()