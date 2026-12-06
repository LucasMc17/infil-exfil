## A saved map representing the space of a level. Must be rebuilt via developer script whenever the NavigableGridMap of a level has an update.
class_name Map
extends Node2D

@onready var _cam = $MapCamera
@onready var _layer_holder = $LayerHolder
@onready var _unit_holder = $UnitHolder

var floor_map : Dictionary[int, MapLayer] = {}
var current_floor : int = 0

static func global_pos_to_map_pos(pos : Vector3) -> Vector2:
	return get_pixel_position(Utilities.v3_to_v2(pos))


static func get_pixel_position(pos : Vector2) -> Vector2:
	return pos * 64 - Vector2(32, 32)


func _ready() -> void:
	for child in _layer_holder.get_children():
		if child is MapLayer:
			floor_map[child.level] = child
	for unit in Level.current.live_units:
		var unit_icon = MapUnitIcon.new_icon(unit)
		_unit_holder.add_child(unit_icon)
	change_floor(current_floor)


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


func change_floor(floor_index : int) -> void:
	if !floor_map.has(floor_index):
		DebugConsole.warn("Attempted to change map floor to nonexistant index: " + str(floor_index))
		return
	for index in floor_map.keys():
		var layer = floor_map[index]
		if index < floor_index :
			layer.modulate = Color.GRAY
			layer.visible = true
			continue
		if index > floor_index :
			layer.visible = false
			layer.modulate = Color.WHITE
			continue
		if index == floor_index :
			current_floor = floor_index
			layer.visible = true
			layer.modulate = Color.WHITE
			continue
	for unit_icon : MapUnitIcon in _unit_holder.get_children():
		unit_icon.visible = unit_icon.level == floor_index
