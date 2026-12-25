# What is B3DLE?

B3DLE, or Better 3D Level Editor, as the name suggests, is a level editor for 3D games with ease of use and iterability
in mind. It is built for Godot 4, and works with the editor, so if feels like an extension to your workflow inead of
something that feels "extra" if you know what I mean.

You can move around the 3D world using controlls similar to Minecraft's creative mode flight, you can place props, edit
geometry and much, much more.

# Beta state:

Currentle B3DLE is working towards the beta. for more information on what this version is and hasm see 
[ROADMAP](/ROADMAP.md#beta-release). Here, you can also see the current state of the project and a somewhat 
comprehesive list of all the features and stages the editor will be and is in.

# How to install:

## From godot (COMING LATER):

Search the Asset Library for B3DLE and install it from there into your addons folder. The official version should be the
one made by FinnWillow (me), so be careful when installing it.

## From here:

Download the repository and place the addons/b3dle folder into your addons folder. That is it.

## How to enable it, in case you dont know:

From the godot editor go to: Project > Project Settings > Plugins Tab; and enable the b3dle plugin. If you notice any
issues with the plugin and want to quickly reload it to factory settings (as if you opened your editor for the first 
time) toggle it on and off briefly.

# Controlls:

This is the complete list of controlls used in the editor. Most of them are only available while in editor mode, and
a lot of them are not available untill later versions. A checkbox can be found next to each keybind, where the ticked
ones are the keybinds that work. The rest however either don't work or don't have their functionalaty yet implemented.

## General:

- [X] [ESC] -> Exit anything

- [X] [`] -> Enter or exit editor mode

## Camera:

- [X] [W] [S] [A] [D] -> Move the camera forward, backward, left and right.

- [X] [SHIFT] [SPACE] -> Move the camera down and up.

- [X] [CTRL] -> Controlled flight; cuts your speed down to half.

## Editing:

- [ ] [1] [2] [3] [4] -> Switch to select, translate, rotate and scale modes respectively.

- [X] [LMB] -> Select what is under the crosshair.

- [X] [RMB] -> Place prop under crosshair. *Shows prop as a ghost before placing.

- [X] [R] or [DEL] -> Delete prop under crosshair.

- [ ] [G] -> Toggle ghost select box.

- [ ] [CTRL] + [Z] -> Undo

- [ ] [CTRL] + [SHIFT] + [Z] or [CTRL] + [Y] -> Redo

*Note: you can edit the properties of the selected prop directly from the inspector or the resource tree as well.

- [ ] [CTRL] + [LMB] -> Selects face, edge or vertex under crosshair.

- [ ] [CTRL] + [SHIFT] + [LMB] -> Bulk select of the same type as the first one selected.

*Node: for bulk select, if you first select a face, you will be selecting all faces that the crosshair passes over. You 
can also click to add only one face. Same goes for esge and vertex bulk selection.

- [ ] [E] -> Extrude selection

- [ ] [B] -> Bevel plane

- [ ] [CTRL] + [B] -> Bevel edges

- [ ] [X] -> Cut selection

- [ ] [CTRL] + [X] -> Free cut selection

*Note: for these five, it is enough to press it once to enter the mode. you don't have to hold any of these. Same for 
the selection and bulk selection keybinds

## Texturing and props inventory:

- [ ] [T] -> Texture edit mode; allows you to change both what texture the selection uses, and what UVs it has set up 
	on it.

- [ ] [Q] -> Open selection menu; contains props and textures from your game, organized and sorted automatically, but 
	can be edited easily using the settings menu.

*Note: The inventory allows you to put an indefinite ammount of textures and props into your hotbar for quick selection.
The hotbar being the area at the bottom that you use to select what prop you want to place down. You see the ghost of 
the prop, and can place it, only in select mode.

- [ ] [Middle-MB] -> Pick prop under selection; gives you the default prefab found in the inventory.

- [ ] [CTRL] + [Middle-MB] -> Pick prop under sepection, with changes; allowing you to copy and paste a modified prop 
	around.

- [ ] [Scroll-UP] -> Go to next hotbar item

- [ ] [Scroll-DOWN] -> Go to previous hotbar item

*Note: the selected item is in the middle and highlited. the hotbar also scrolls indefinetly from left to right, and 
can wrap.

## Settings:

Outside edit mode, click the window, and in the inspector panel you will be greeted with the B3DLE settings, where you
can see everything configurable in the bedle editor in text form. You can change camera settings, keybinds, inventory
items and categories, hotbar items, and so on. Note, that for the first few versions, the inspector will be the only
form of doing some of the things the bedle promises, like transforms, or material editing. All of your settings will
be saved inside a bedle.tres file wherever you want it, and can be loaded in and out as you please. You can even have
multiple, if you want!

# Final words:

This project is somerthing that i wanted to do for a long time, and i am super happy that i am finally doing it.
Outside a few small things AI was not and will not be used during the developlent of this project. No AI code or
assets were or ever will be generated during the production of this project. Therefore, expect updates and progress
to be a lot slower than others. If you wish to read more about what this project is, and why i am doing this, take
a moment to read [ABOUT](./ABOUT.md) as well. And again, if you wish to see the progress of the project, see 
[ROADMAP](./ROADMAP.md). If you wish to contribute to the project, shoot me a DM on Discord at 
[FinnWillow](https://discord.com/users/518428972476792857).

Thank you for your patience, and happy building!

[License](LICENSE)