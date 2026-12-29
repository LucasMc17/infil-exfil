extends Node

const LAUNCHER_MENU_UID := "uid://brvoq4bdq3k87"

func _ready() -> void:
	Events.level_launch_requested.connect(_on_level_launch_requested)
	Events.launcher_return_requested.connect(_on_launcher_return_requested)


func _on_level_launch_requested(uid : String) -> void:
	Utilities.clear_children(self)
	var level = load(uid)
	add_child(level.instantiate())


func _on_launcher_return_requested() -> void:
	Utilities.clear_children(self)
	var menu = load(LAUNCHER_MENU_UID)
	add_child(menu.instantiate())