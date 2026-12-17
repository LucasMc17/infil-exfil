class_name ProximalSkill
extends TargetedSkill

@export var target_own_space := false

func get_all_targets() -> void:
	var result : Array[Unit]
	var adjacent_points = Level.current.nav_map.move_searching.get_valid_adjacent_cells(user.board_position, target_own_space)
	# TODO: The below is how this originally worked. It worked great except it meant you could never target downed units. In the future, we should have a map of positions to a list of units currently at them.
	# for point in adjacent_points:
		# var occupier = Level.current.nav_map.get_point_occupier(point)
		# if occupier is Unit and (occupier is EnemyUnit if is_friendly else occupier is FriendlyUnit):
		# 	result.append(occupier)
	for unit in Level.current.all_units:
		if adjacent_points.has(unit.board_position):
			result.append(unit)
	potential_targets = _filter_targets(result)


func judge_position(test_position : Vector3i, test_target : Unit) -> bool:
	var adjacent_points = Level.current.nav_map.move_searching.get_valid_adjacent_cells(test_position)
	return adjacent_points.has(test_target.board_position)