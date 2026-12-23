class_name DoorBlockingModule
extends Object

## The grid map this blocking module effects.
var grid_map : NavigableGridMap
## The full list of doors_by_signature in the current level.
var doors_by_signature : Dictionary[String, Door]
## The full list of doors_by_signature in the current level.
var doors_by_position : Dictionary[Vector3i, Door]
## Whether or not this module has yet queried the current level for all the doors_by_signature present within it.
var has_found_doors := false

func _init(map : NavigableGridMap) -> void:
	grid_map = map


func resolve_door_blocking() -> void:
	_find_all_doors()
	_resolve_door_blocking()


func _find_all_doors() -> void:
	if !has_found_doors:
		doors_by_signature = {}
		doors_by_position = {}
		for child in Level.current.doors.get_children():
			if child is Door:
				child.setup_points()
				doors_by_signature[child.signature] = child
				doors_by_position[child.point_one.position] = child
				doors_by_position[child.point_two.position] = child
	has_found_doors = true


func _resolve_door_blocking() -> void:
	for door : Door in doors_by_signature.values():
		if door.is_open:
			_rebuild_door_connection(door)
			continue
		
		if Unit.active_unit is EnemyUnit:
			if !door.is_locked:
				_rebuild_door_connection(door)
				continue
			if door.can_unit_pass(Unit.active_unit):
				_rebuild_door_connection(door)
			else:
				_break_door_connection(door)
			continue
		elif Unit.active_unit is FriendlyUnit:
			_break_door_connection(door)
			continue
		
		_rebuild_door_connection(door)


func open_door_by_signature(signature : String) -> void:
	if doors_by_signature.has(signature):
		var door = doors_by_signature[signature]
		if !door.is_open:
			door.open()


func _break_door_connection(door : Door) -> void:
	grid_map.astar.disconnect_points(door.point_one.a_star_point, door.point_two.a_star_point)


func _rebuild_door_connection(door : Door) -> void:
	if !grid_map.astar.are_points_connected(door.point_one.a_star_point, door.point_two.a_star_point):
		grid_map.astar.connect_points(door.point_one.a_star_point, door.point_two.a_star_point)