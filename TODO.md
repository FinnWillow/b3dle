
# Now (07/12/26):

- [ ] Find out what is wrong with the current project structure
- [ ] Break everything apart into non working modules where all the code should go
- [ ] Start moving everything into their proper place

# 06/12/26:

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