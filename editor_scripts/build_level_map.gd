@tool
class_name BuildLevelMap
extends EditorScript

const TILE_MAP := [Vector2i(3,0), Vector2i(4,0), Vector2i(1,0), Vector2i(5,0), Vector2i(2,0)]

var floor_map : Dictionary[int, Array]
var lowest_floor : int
var highest_floor : int
var tileset : TileSet
var map : Map
var unit_holder : Node2D
var layer_holder : Node2D

func _run() -> void:
	var level = EditorInterface.get_edited_scene_root()
	if level is not Level:
		printerr("No level selected.")
		return
	_split_point_map_by_floor(level.nav_map)
	tileset = load('uid://dsx8wthmyrtkx')
	
	map = Map.new()
	map.name = "Map"

	var cam = Camera2D.new()
	cam.zoom = Vector2(0.5, 0.5)
	cam.name = "MapCamera"
	map.add_child(cam)
	cam.owner = map

	layer_holder = Node2D.new()
	layer_holder.name = "LayerHolder"
	map.add_child(layer_holder)
	layer_holder.owner = map

	unit_holder = Node2D.new()
	unit_holder.name = "UnitHolder"
	map.add_child(unit_holder)
	unit_holder.owner = map

	for i in range(lowest_floor, highest_floor + 1):
		if floor_map.has(i):
			_build_single_floor(floor_map[i], i)

	var new_scene_path = level.scene_file_path.get_base_dir() + '/map/map.tscn'

	_save_map(map, new_scene_path)


func _get_map_tile_from_nav_tile(nav_tile : Tile) -> Vector2i:
	return TILE_MAP[nav_tile.map_tile]


func _save_map(map : Map, path : String) -> void:
	var packed_scene = PackedScene.new()
	if !packed_scene.pack(map) == OK:
		printerr("Something went wrong during the scene packing process.")
		return
	if !ResourceSaver.save(packed_scene, path) == OK:
		printerr("Something went wrong while saving the packed Map scene.")
		return
	print("Map saved.")


func _split_point_map_by_floor(nav_map : NavigableGridMap) -> void:
	for point : GridPoint in nav_map.point_map_by_grid_coords.values():
		var y = point.position.y
		if y < lowest_floor:
			lowest_floor = y
		if y > highest_floor:
			highest_floor = y
		if floor_map.has(y):
			floor_map[y].append(point)
		else:
			floor_map[y] = [point]


func _get_tile_transform_flag_from_basis(basis : Basis) -> Variant:
	var degs = round(rad_to_deg(basis.orthonormalized().get_euler().y))
	if degs == 90.0:
		return TileSetAtlasSource.TRANSFORM_FLIP_V | TileSetAtlasSource.TRANSFORM_TRANSPOSE
	if degs == 180.0:
		return 0
	if degs == -90.0:
		return TileSetAtlasSource.TRANSFORM_FLIP_H | TileSetAtlasSource.TRANSFORM_TRANSPOSE
	return TileSetAtlasSource.TRANSFORM_FLIP_H | TileSetAtlasSource.TRANSFORM_FLIP_V
	


func _build_single_floor(points : Array, index : int) -> void:
	var icon_index := 0
	var layer := MapLayer.new()
	layer.level = index
	layer.tile_set = tileset
	layer.name = "Floor" + str(index)
	layer_holder.add_child(layer)
	layer.owner = map
	for point : GridPoint in points:
		layer.set_cell(Vector2i(point.position.x - 1, point.position.z - 1), 2, _get_map_tile_from_nav_tile(point.tile), _get_tile_transform_flag_from_basis(point.basis))
		if point.tile.map_icon:
			var icon = MapIcon.new_icon(Vector2i(point.position.x, point.position.z), point.tile.map_icon)
			icon.name = "MapIcon" + str(icon_index)
			layer.add_child(icon)
			icon.owner = map
			icon_index += 1
