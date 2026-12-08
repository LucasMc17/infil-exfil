class_name DoorKey
extends Resource

@export var id : StringName
@export var description : String
@export var digital := false

var name : String:
	get():
		return _get_name()


func _get_name() -> String:
	return description + (" keycard" if digital else " key")