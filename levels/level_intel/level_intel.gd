@abstract class_name LevelIntel
extends Resource

@export var clearance := 1

var told := false

var description : String:
	get():
		return _get_description()
var dialog_line : String:
	get():
		return _get_dialog_line()


@abstract func _get_description() -> String
@abstract func _get_dialog_line() -> String