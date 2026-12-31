class_name GeneralIntel
extends LevelIntel

@export_multiline var intel := ""
@export_multiline var dialog := ""

func _get_description() -> String:
	return intel


func _get_dialog_line() -> String:
	return dialog