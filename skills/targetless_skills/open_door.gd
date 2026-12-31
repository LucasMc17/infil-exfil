class_name OpenDoor
extends Skill

# TODO: Should be one skikll with unlock
# BUG: We have a couple other issues here. The skill panel does not refresh (at least not at the right time) after opening a door. the close door skill should be there immediately, but instead, its not visible til toggling off this unit and then back to them. Also, this skill does not seem reliable with combination doors, which I guess isn't suprising.

var door : Door

func get_visibility() -> bool:
	if !super():
		return false
	if Level.current.nav_map.door_blocking.doors_by_position.has(user.board_position):
		door = Level.current.nav_map.door_blocking.doors_by_position[user.board_position]
		return !door.is_open && !door.is_locked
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