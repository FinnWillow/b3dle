@tool
extends Resource

@export var camera_speed: float = 10
@export var sensitivity: float = 10
@export_range(0, 10, 0.05) var grid_snap: float = 0.5
@export_range(0, 180, 1) var rotation_snap: int = 15
@export_range(0, 10, 0.05) var scale_snap: float = 0.25
@export var hotbar: Array[PackedScene] = [
	preload("res://addons/b3dle/prefabs/box.tscn")
]