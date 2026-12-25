@tool
extends EditorPlugin

const Core = preload("res://addons/b3dle/core/core.gd")
const MAIN_PANEL_PKS: PackedScene = preload("res://addons/b3dle/prefabs/main_panel.tscn")

var core: Core

func _enter_tree() -> void:
	core = MAIN_PANEL_PKS.instantiate()
	EditorInterface.get_editor_main_screen().add_child(core)
	core.enter(self)
	_make_visible(false)

func _exit_tree() -> void:
	core.queue_free()

func _has_main_screen() -> bool:
	return true

func _make_visible(visible: bool) -> void:
	core.make_visible(visible)
		
func _get_plugin_name() -> String:
	return "Level Editor"

func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon("CanvasLayer", "EditorIcons")

func _process(delta: float) -> void:
	core.run(delta)

