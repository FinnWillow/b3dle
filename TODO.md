


# [ NOW ] of M2:

- [x] Find out what is wrong with the current project structure
- [x] Break everything apart into working modules where all the code should go
- [x] Start moving everything into their proper place
- [ ] Replace help menu with status and helpful info. Help menu is going into the F1 help panel, that shows general
	documentation. this does not exist for the beta, or m2, and instead is just the current help menu and some extra
	stuff.
- [ ] Add editor modes, with default being the current select mode. these are the move, rotate and scale modes.
- [ ] Add Gysmos for move rotate and scale. for now, only the ones that go from the center, and only in local or
	global space.



# of M1:

- [x] fix indentation
- [x] readme and roadmap
- [x] Basic CRUD:
	- [x] 0. Change the fly camera controlls to match the new scheme
	- [x] 1. Create: right click places a hard-coded box prop where the crosshair ray hits
	- [x] 2. Save/Reload test: check that it all survives
	- [x] 3. Delete: R and DEL keybinds that delete the box under the cursor
	- [x] 4. Select: left-click selects the box in the node tree and inspector
	- [x] 5. Ghost box.



# Bugs:
- [x] the cheat sheet panel looks different in the inspector compared to in the actual level editor.
- [x] the scroll up/down row is indented wrong.
- [x] signal error to be fixed (appears in the output whenever i switch tabs).
- [x] the edit mode key can be spammed by holding down the key, resulting in flicker.
- [ ] switch out the system Jetbrains Mono font for the godot one (must be done using code)
- [ ] font size scaling missmatch on larger/smaller screens (code fix)
- [ ] text in that panel is outdated.
- [ ] pitch clamp ignores sensitivity, and it uses pixel units instead of radians/deg
- [ ] last_cam_speed makes speed label pop up the first time you enter edit mode (because it starts out as 0)
- [ ] typos