class_name BasicDoor
extends Door

func can_unit_pass(unit : Unit) -> bool:
	return !is_locked