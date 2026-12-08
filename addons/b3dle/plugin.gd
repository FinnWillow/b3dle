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

var main_panel: Control
var viewport: SubViewportContainer
var controller: scene_controller
var cam: Camera3D
var preview: Node3D
var cheat_sheet: Control

func _enter_tree() -> void:
	# instantiate the panel
	main_panel = MAIN_PANEL_PKS.instantiate()
	EditorInterface.get_editor_main_screen().add_child(main_panel)
	Core.enter(main_panel)

	# grab needed references
	viewport = main_panel.find_child("View Container")
	controller = viewport
	controller.plugin = self
	cam = main_panel.find_child("Camera")
	preview = main_panel.find_child("3D World")
	cheat_sheet = main_panel.find_child("Cheat Sheet Panel")

	# camera settings
	cam.cull_mask |= 1 << 25
	
	# finnish
	_make_visible(false)

func _exit_tree() -> void:
	Core.exit()


func _has_main_screen() -> bool:
	return true

func _make_visible(visible: bool) -> void:
	Core.make_visible(visible)
		
func _get_plugin_name() -> String:
	return "Level Editor"

func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon("CanvasLayer", "EditorIcons")

