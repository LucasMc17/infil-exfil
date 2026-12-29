class_name InputDoorCode
extends FormSkill

var door : Door
var input_code : String

func get_visibility() -> bool:
	if !super():
		return false
	if Level.current.nav_map.door_blocking.doors_by_position.has(user.board_position):
		door = Level.current.nav_map.door_blocking.doors_by_position[user.board_position]
		return  door.locking_mode == Door.LockingMode.COMBINATION and !door.is_open and door.is_locked
	else:
		door = null
	return false


func setup_overrides(overrides : Dictionary) -> void:
	if overrides.has("code"):
		input_code = overrides.code


func get_affordability() -> bool:
	if !door or !super():
		return false
	return door.is_locked


func begin_use() -> void:
	super()
	if str(door.accepted_combination.combination) == input_code:
		door.open(true)