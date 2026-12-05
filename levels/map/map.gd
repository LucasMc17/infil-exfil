## A saved map representing the space of a level. Must be rebuilt via developer script whenever the NavigableGridMap of a level has an update.
class_name Map
extends Node2D

@onready var _cam = $MapCamera

static func global_pos_to_map_pos(pos : Vector3) -> Vector2:
	return get_pixel_position(Utilities.v3_to_v2(pos))


static func get_pixel_position(pos : Vector2) -> Vector2:
	return pos * 64 - Vector2(32, 32)


func move_focus(pos : Variant) -> void:
	if pos is Vector3:
		_cam.position = global_pos_to_map_pos(pos)
		return
	if pos is Vector2:
		_cam.position = get_pixel_position(pos)
		return
	DebugConsole.error("Map move_focus func called with non Vector2/3 value: " + str(pos))


func rotate_focus(rot : float) -> void:
	rotation = rot
