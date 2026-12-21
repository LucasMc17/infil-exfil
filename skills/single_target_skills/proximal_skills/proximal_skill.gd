class_name ProximalSkill
extends TargetedSkill

@export var target_own_space := false

func get_all_targets() -> void:
	var result : Array[Unit]
	var adjacent_points = Level.current.nav_map.move_searching.get_valid_adjacent_cells(user.board_position, target_own_space)
	for pos in adjacent_points:
		result.append_array(Level.current.unit_position_map.get_units_at_position(pos))
	potential_targets = _filter_targets(result)


func judge_position(test_position : Vector3i, test_target : Unit) -> bool:
	var adjacent_points = Level.current.nav_map.move_searching.get_valid_adjacent_cells(test_position)
	return adjacent_points.has(test_target.board_position)