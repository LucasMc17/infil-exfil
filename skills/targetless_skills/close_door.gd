class_name CloseDoor
extends Skill

var door : Door

func get_visibility() -> bool:
	if !super():
		return false
	if Level.current.nav_map.door_blocking.doors_by_position.has(user.board_position):
		door = Level.current.nav_map.door_blocking.doors_by_position[user.board_position]
		return door.is_open
	else:
		door = null
	return false


func get_affordability() -> bool:
	if !door or !super():
		return false
	return true


func begin_use() -> void:
	super()
	door.close()