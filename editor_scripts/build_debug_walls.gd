@tool
class_name BuildDebugWalls
extends EditorScript

var DEBUG_FLOOR := load("uid://d1i1gcecs1k5t")
var DEBUG_WALL := load("uid://dygqxfucs53hc")
# TODO: It's time to optimize this script. it's still ultimately temporary, but on larger levels its slowing down saving and loading.
# Called when the script is executed (using File -> Run in Script Editor).
func _run() -> void:
	var encountered := 0
	print("ATTEMPTING TO BUILD DEBUG WALLS")

	var level = EditorInterface.get_edited_scene_root()
	if level is not Level:
		print("ERROR: CURRENT SCENE IS NOT A LEVEL. EXITING SCRIPT")
		return
	
	level.nav_map.setup_astar_grid()

	var geometry = level.geometry
	var nav_map : NavigableGridMap = level.nav_map

	Utilities.clear_children(geometry)

	for coord : Vector3i in nav_map.point_map_by_grid_coords.keys():
		encountered += 1
		var point : GridPoint = nav_map.point_map_by_grid_coords[coord]
		var global_coord = NavigableGridMap.convert_grid_to_global_position(coord)
		if point.tile.walled_sides & 16:
			var floor_scene = DEBUG_FLOOR.instantiate()
			floor_scene.position = global_coord
			geometry.add_child(floor_scene)
			floor_scene.owner = level
		
		if point.tile.walled_sides & 1:
			var wall_scene = DEBUG_WALL.instantiate()
			wall_scene.position = global_coord + Vector3(0.5, 0, 0.5)
			wall_scene.rotation.y = -point.basis.get_euler().y
			geometry.add_child(wall_scene)
			wall_scene.owner = level
		
		if point.tile.walled_sides & 4:
			var wall_scene = DEBUG_WALL.instantiate()
			wall_scene.position = global_coord + Vector3(0.5, 0, 0.5)
			wall_scene.rotation.y = -point.basis.get_euler().y - 1.5708
			geometry.add_child(wall_scene)
			wall_scene.owner = level
		
		if point.tile.walled_sides & 8:
			var wall_scene = DEBUG_WALL.instantiate()
			wall_scene.position = global_coord + Vector3(0.5, 0, 0.5)
			wall_scene.rotation.y = -point.basis.get_euler().y + 1.5708
			geometry.add_child(wall_scene)
			wall_scene.owner = level
		
		if point.tile.walled_sides & 2:
			var wall_scene = DEBUG_WALL.instantiate()
			wall_scene.position = global_coord + Vector3(0.5, 0, 0.5)
			wall_scene.rotation.y = -point.basis.get_euler().y + PI
			geometry.add_child(wall_scene)
			wall_scene.owner = level
	
	print("CREATED DEBUG WALLS FOR " + str(encountered) + " TILES.")


