# Milestone 1:

- [ ] Fly camera
	* [ ] Space up, shift down, ctrl = controlled flight
	* [ ] Ctrl+scroll changes flight speed (saved in settings)
	* [ ] Ctrl+shift does not descend.
- [ ] Settings shown in the inspector when outside edit mode and with nothing selected
	* [ ] Can be selected via clicking the window outside edit mode.
- [ ] Put a ghost into the world; right click to place it.
- [ ] Left click selects in node tree + inspector.
- [ ] R deletes
- [ ] Save and Load

# Milestone 2:

- [ ] IMPORTANT (Do this before the rest of M2) REFACTOR:
	* [ ] Break apart the plugin.gd and scene_controller.gd into smaller more organized parts
	* [ ] Create proper systems for things like input, placing and breaking cubes, etc.
	* Note: Keep scalability and ease of work in mind. you dont want adding a new feature to be a pain.
	* [ ] Reorganize the folder structure inside the b3dle folder

- [ ] Hotbar
- [ ] Move, Rotate, Scale
	* [ ] Cube is resided through its mesh and collision size, not node scale.
- [ ] Undo and Redo

# Milestone 3:

- [ ] Playtest [M1](#milestone-1)
- [ ] Playtest [M2](#milestone-2)

# Beta release:

- [ ] Build the factory's BETA level in B3DLE and ship it. 
	* [ ] B3DLE v1.0.0 is considered done when that level can be built in it.


# Post beta:

- [ ] Mesh editing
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