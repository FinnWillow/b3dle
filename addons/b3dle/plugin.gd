@tool
extends EditorPlugin

const MAIN_PANEL_PKS: PackedScene = preload("res://addons/b3dle/main_panel.tscn")
var main_panel: Control

func _enter_tree() -> void:
	main_panel = MAIN_PANEL_PKS.instantiate()
	EditorInterface.get_editor_main_screen().add_child(main_panel)
	_make_visible(false)

func _exit_tree() -> void:
	if (main_panel):
		main_panel.queue_free()

func _has_main_screen() -> bool:
	return true

func _make_visible(visible: bool) -> void:
	if (main_panel):
		main_panel.visible = visible

func _get_plugin_name() -> String:
	return "Level Editor"

func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon("CanvasLayer", "EditorIcons")

