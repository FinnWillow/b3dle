@tool
extends EditorPlugin

const MAIN_PANEL_PKS: PackedScene = preload("res://addons/b3dle/main_panel.tscn")
const scene_controller = preload("res://addons/b3dle/scene_controller.gd")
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
	if (!main_panel): return
	main_panel.queue_free()


func _has_main_screen() -> bool:
	return true

func _make_visible(visible: bool) -> void:
	# handle the main panel
	if not main_panel: return
	main_panel.visible = visible

	# handle the plugin world
	if preview:
		preview.visible = visible


	# handle the viewport focus grab.
	if viewport and visible:
		viewport.grab_focus()
		return
		
func _get_plugin_name() -> String:
	return "Level Editor"

func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon("CanvasLayer", "EditorIcons")

