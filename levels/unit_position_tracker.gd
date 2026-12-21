## Logic module for tracking the positions of all units at all times, for faster lookups.
class_name UnitPositionTracker
extends Object

class TrackerObject:
	var units : Dictionary[int, Unit] = {}

var _tracker : Dictionary[Vector3i, TrackerObject] = {}

func _init(level : Level) -> void:
	for unit in level.all_units:
		_add_new_position(unit, unit.board_position)
	Events.unit_moved.connect(_on_unit_moved)


func get_units_at_position(position : Vector3i) -> Array:
	if _tracker.has(position):
		return _tracker[position].units.values()
	return []


func _on_unit_moved(unit : Unit, old_position : Vector3i, new_position : Vector3i) -> void:
	_remove_old_position(unit, old_position)
	_add_new_position(unit, new_position)


func _remove_old_position(unit : Unit, position : Vector3i) -> void:
	var unit_id = unit.get_instance_id()
	if _tracker.has(position):
		var old_pos_tracker = _tracker[position]
		if old_pos_tracker.units.has(unit_id):
			old_pos_tracker.units.erase(unit_id)
		if old_pos_tracker.units.is_empty():
			_tracker.erase(position)


func _add_new_position(unit : Unit, position : Vector3i) -> void:
	var unit_id = unit.get_instance_id()
	var new_pos_tracker : TrackerObject
	if !_tracker.has(position):
		new_pos_tracker = TrackerObject.new()
		_tracker[position] = new_pos_tracker
	else:
		new_pos_tracker = _tracker[position]
	new_pos_tracker.units[unit_id] = unit