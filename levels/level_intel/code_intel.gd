class_name CodeIntel
extends LevelIntel

@export var code_description := ""
@export var code := "0000"
@export var should_randomize := true

func _get_description() -> String:
	return code_description + " code: " + code


func _get_dialog_line() -> String:
	return "The code to the " + code_description + " is " + code + "."