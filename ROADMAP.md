# Milestone 1:

- [x] Fly camera
	* [x] Space up, shift down, ctrl = controlled flight
	* [x] Ctrl+scroll changes flight speed (saved in settings)
	* [x] Ctrl+shift does not descend.
- [x] Settings shown in the inspector when outside edit mode and with nothing selected
	* [x] Can be selected via clicking the window outside edit mode.
- [x] Put a ghost into the world; right click to place it.
- [x] Left click selects in node tree + inspector.
- [x] R deletes
- [x] Save and Load

# Milestone 2:

- [x] IMPORTANT (Do this before the rest of M2) REFACTOR:
	* [x] Break apart the plugin.gd and scene_controller.gd into smaller more organized parts
	* [x] Create proper systems for things like input, placing and breaking cubes, etc.
	* Note: Keep scalability and ease of work in mind. you dont want adding a new feature to be a pain.
	* [x] Reorganize the folder structure inside the b3dle folder

- [x] Grid snap in settings
- [x] Hotbar items in settings
- [x] Prop selecting with scroll wheel, and the same CRUD as before.
- [x] Basic hotbar view
- [x] Move, Rotate, Scale (global space)
	* [x] Cube is resided through its mesh and collision size, not node scale.
- [x] Undo and Redo

# Milestone 3:

- [ ] Block out something with B3DLE and note down the points of friction.
	* Note: said points of friction will go here once i know them.
- [ ] In-game playtesting, including "play from here".

# Beta release:

- [ ] Build the factory's BETA level in B3DLE and ship it. 
	* [ ] B3DLE v1.0.0 is considered done when that level can be built in it.

# Post beta:

- [ ] Mesh editing 
	* [ ] face, edge and vertex context transforms
	* Note: all three have move, face and edge have rotate, and scale is only on the face.
- [ ] Local space transforms
- [ ] Per face textures
- [ ] Extrude, Bevel, cut
- [ ] UV editing
- [ ] Groups
- [ ] Layers
- [ ] Inventory Screen
- [ ] Hotbar: Centered carousel, unlimited items, wraps around.
- [ ] Hotbar content editing through inspector and by drag and drop in the inventory
- [ ] Fancy hotbar visuals
- [ ] Middle-click: pick prop under the crosshair (select in hotbar, add if missing)
- [ ] Ctrk+Middle-click: pick with changes asn normal hotbar item 
- [ ] Custom Meshes (Not just boxes)