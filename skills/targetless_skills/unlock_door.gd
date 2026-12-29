class_name UnlockDoor
extends Skill

var door : Door

func get_visibility() -> bool:
	if !super():
		return false
	if Level.current.nav_map.door_blocking.doors_by_position.has(user.board_position):
		door = Level.current.nav_map.door_blocking.doors_by_position[user.board_position]
		return  door.locking_mode != Door.LockingMode.COMBINATION and !door.is_open and door.is_locked
	else:
		door = null
	return false


func get_affordability() -> bool:
	if !door or !super():
		return false
	return door.is_locked and user.has_key_for(door)


func begin_use() -> void:
	super()
	door.open(true)