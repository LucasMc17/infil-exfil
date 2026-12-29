extends Control

const TEST_LEVEL_PATH := "res://levels/test_levels"

@onready var _button_holder : VBoxContainer = %ButtonHolder


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_find_test_levels()


func _find_test_levels() -> void:
	var dir = DirAccess.open(TEST_LEVEL_PATH)
	if dir:
		dir.list_dir_begin()
		var sub_dir_name = dir.get_next()
		while sub_dir_name != "":
			var uid = ResourceUID.id_to_text(ResourceLoader.get_resource_uid(TEST_LEVEL_PATH + "/" + sub_dir_name + "/test_level_" + sub_dir_name + ".tscn"))
			var button = TestLevelLaunchButton.new_button(sub_dir_name, uid)
			_button_holder.add_child(button)
			sub_dir_name = dir.get_next()