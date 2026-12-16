class_name DoorKeyCombination
extends DoorKey

@export var combination : int
@export var randomize_at_start := false 

func _get_name() -> String:
	return description + " combination"