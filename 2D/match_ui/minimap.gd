class_name Minimap
extends MarginContainer

@onready var _sub_vp : SubViewport = %SubViewport

var map : Map

func _ready() -> void:
	Events.level_loaded.connect(_on_level_loaded)
	Events.player_turn_ended.connect(_on_player_turn_ended)
	Events.enemy_turn_ended.connect(_on_enemy_turn_ended)


func _process(_delta) -> void:
	var cam_pos = Level.current.level_camera.global_position
	var y_level = int(round(cam_pos.y))
	if y_level % 4 == 0:
		var level = y_level / 4
		if map.current_floor != level:
			map.change_floor(level)
	map.move_focus(cam_pos)
	map.rotate_focus(Level.current.level_camera.y_rotation)


func _on_level_loaded() -> void:
	map = Level.current.map
	_sub_vp.add_child(map)


func _on_player_turn_ended() -> void:
	visible = false


func _on_enemy_turn_ended() -> void:
	visible = true

