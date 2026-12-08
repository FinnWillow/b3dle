const IInput = preload("res://addons/b3dle/input/input_handler.gd")

static var panel: Control
static var viewport: SubViewportContainer

static func enter(main_panel):
	if not main_panel: return
	panel = main_panel
	viewport = panel.find_child("View Container")

static func make_visible(visible: bool):
	make_panel_visible(visible)
	make_viewport_visible(visible)

static func make_panel_visible(visible: bool):
	if not panel: return
	panel.visible = visible
	
static func make_viewport_visible(visible: bool):
	if not viewport: return
	if visible:
		viewport.grab_focus()
	else:
		viewport.release_focus()

static func exit():
	if not panel: return
	panel.queue_free()
