class_name TestLevelLaunchButton
extends Button

var uid : String

static func new_button(level_num : String, id : String) -> TestLevelLaunchButton:
	var result = TestLevelLaunchButton.new()
	result.text = "Level" + level_num
	result.uid = id
	return result


func _pressed() -> void:
	Events.level_launch_requested.emit(uid)