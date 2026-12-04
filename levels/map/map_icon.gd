@tool
## Icon to be used on the level map which will retain its orientation. Used to isolate points of interest, such as ladders and alarms.
class_name MapIcon
extends Sprite2D

enum MapIconType {
	LADDER_UP,
	LADDER_DOWN,
	ALARM
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(_delta: float) -> void:
	global_rotation = 0.0
