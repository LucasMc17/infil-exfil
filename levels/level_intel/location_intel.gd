class_name LocationIntel
extends LevelIntel

@export var location_name := ""
@export var location_position : Vector3i

func _get_description() -> String:
	return location_name


func _get_dialog_line() -> String:
	return "The " + location_name + " is... here."