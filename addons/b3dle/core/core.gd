@tool
extends Control

@export var viewport: SubViewportContainer

func make_visible(visible: bool):
	self.visible = visible
	make_viewport_visible(visible)

func make_viewport_visible(visible: bool):
	if not viewport: return

	if visible: 
		viewport.grab_focus()
	else:
		viewport.release_focus()

