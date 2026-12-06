@tool
class_name MapUnitIcon
extends Sprite2D

## A reference to the unit scene which this map icon represents.
var unit : Unit
## Virtual property returning the Y level of this unit, for determining whether they should be visible on the map at present.
var level : int:
	get():
		return unit.board_position.y


static func new_icon(assigned_unit : Unit) -> MapUnitIcon:
	var icon = MapUnitIcon.new()
	assigned_unit.map_icon = icon
	icon.unit = assigned_unit
	icon.texture = load("uid://b72x31almljt1") if icon.unit is FriendlyUnit else load("uid://by8xeowlwnd1s")
	icon.position = Map.global_pos_to_map_pos(icon.unit.global_position)
	icon.rotation = -icon.unit.rotation.y
	return icon


func _process(_delta : float) -> void:
	position = Map.global_pos_to_map_pos(unit.global_position)
	rotation = -unit.rotation.y