const IInput = preload("res://addons/b3dle/input/iinput.gd")
const Keymap = preload("res://addons/b3dle/input/keymap.gd")

enum Kind { KEY, MOUSE }

var iinput: IInput
var kind: Kind
var key: int

func _init(iinput: IInput, kind: Kind, key) -> void:
	self.iinput = iinput
	self.kind = kind
	self.key = key

static func from_key(iinput: IInput, key: Key) -> Keymap:
	return new(iinput, Kind.KEY, key)

static func from_mouse(iinput: IInput, button: MouseButton) -> Keymap:
	return new(iinput, Kind.MOUSE, button)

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
		return iinput.is_key_just_released(key)
	elif kind == Kind.MOUSE:
		return iinput.is_mouse_just_released(key)
	
	return false