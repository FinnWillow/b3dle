@tool
extends EditorPlugin

"""
The entry point of the plugin.

This should only create the required code and references 
and pass the baton to a core that handles everything else
"""

const MAIN_PANEL_PKS: PackedScene = preload("res://addons/b3dle/prefabs/main_panel.tscn")
const scene_controller = preload("res://addons/b3dle/core/scene_controller.gd")
const Core = preload("res://addons/b3dle/core/core.gd")
var main_panel: Core

func _enter_tree() -> void:
	# instantiate the panel
	main_panel = MAIN_PANEL_PKS.instantiate()
	EditorInterface.get_editor_main_screen().add_child(main_panel)
	
	# finnish
	_make_visible(false)

func _exit_tree() -> void:
	main_panel.queue_free()

func _has_main_screen() -> bool:
	return true

func _make_visible(visible: bool) -> void:
	main_panel.make_visible(visible)
		
func _get_plugin_name() -> String:
	return "Level Editor"

func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon("CanvasLayer", "EditorIcons")

