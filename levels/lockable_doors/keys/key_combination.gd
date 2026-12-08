class_name DoorKeyCombination
extends DoorKey

@export var combination : int

func _get_name() -> String:
	return description + " combination"