class_name Minimap
extends MarginContainer

@onready var _sub_vp : SubViewport = %SubViewport

var map : Map

func _ready() -> void:
	Events.level_loaded.connect(_on_level_loaded)


func _process(_delta) -> void:
	map.move_focus(Level.current.level_camera.global_position)
	map.rotate_focus(Level.current.level_camera.y_rotation)


func _on_level_loaded() -> void:
	map = Level.current.map
	_sub_vp.add_child(map)
