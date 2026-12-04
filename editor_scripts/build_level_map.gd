@tool
class_name BuildLevelMap
extends EditorScript

const TILE_MAP := [Vector2i(3,0), Vector2i(4,0), Vector2i(1,0), Vector2i(5,0), Vector2i(2,0)]

var floor_map : Dictionary[int, Array]
var lowest_floor : int
var highest_floor : int
var tileset : TileSet

var ladder_tile : Tile
var alarm_tile : Tile

func _run() -> void:
	var level = EditorInterface.get_edited_scene_root()
	if level is not Level:
		printerr("No level selected.")
		return
	_split_point_map_by_floor(level.nav_map)
	tileset = load('uid://dsx8wthmyrtkx')
	
	var map = Map.new()
	print(lowest_floor, highest_floor)
	print(range(lowest_floor, highest_floor + 1))

	for i in range(lowest_floor, highest_floor + 1):
		print("build floor " + str(i))
		if floor_map.has(i):
			var layer = _build_single_floor(floor_map[i], i)
			map.add_child(layer)
			layer.owner = map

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
			print("new lowest floor: ", str(y))
			lowest_floor = y
		if y > highest_floor:
			print("new highest floor: ", str(y))
			highest_floor = y
		if floor_map.has(y):
			floor_map[y].append(point)
		else:
			floor_map[y] = [point]


func _get_tile_transform_flag_from_basis(basis : Basis) -> Variant:
	var degs = round(rad_to_deg(basis.orthonormalized().get_euler().y))
	print(degs)
	if degs == 90.0:
		# print('90')
		return TileSetAtlasSource.TRANSFORM_FLIP_V | TileSetAtlasSource.TRANSFORM_TRANSPOSE
	if degs == 180.0:
		# print('180')
		return 0
	if degs == -90.0:
		# print('-90')
		return TileSetAtlasSource.TRANSFORM_FLIP_H | TileSetAtlasSource.TRANSFORM_TRANSPOSE
	# print('0')
	return TileSetAtlasSource.TRANSFORM_FLIP_H | TileSetAtlasSource.TRANSFORM_FLIP_V
	


func _build_single_floor(points : Array, index : int) -> MapLayer:
	var layer := MapLayer.new()
	layer.tile_set = tileset
	layer.name = "Floor" + str(index)
	for point : GridPoint in points:
		layer.set_cell(Vector2i(point.position.x, point.position.z), 2, _get_map_tile_from_nav_tile(point.tile), _get_tile_transform_flag_from_basis(point.basis))
		if point.tile is Ladder or point.tile is Alarm:

	return layer
