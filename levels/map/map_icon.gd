@tool
## Icon to be used on the level map which will retain its orientation. Used to isolate points of interest, such as ladders and alarms.
class_name MapIcon
extends Sprite2D

const SCENE_UID = 'uid://ruio5rp8ve1s'

enum Type {
	LADDER_UP,
	LADDER_DOWN,
	ALARM
}

static func new_icon(pos : Vector2i, image : Texture2D) -> MapIcon:
	var icon = load(SCENE_UID).instantiate()
	icon.texture = image
	icon.position = Map.get_pixel_position(pos)
	return icon


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(_delta: float) -> void:
	global_rotation = 0.0
