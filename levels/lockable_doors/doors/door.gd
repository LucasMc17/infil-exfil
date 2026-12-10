class_name Door
extends Node3D

# some design notes.
# doors will come in three varieties: basic (lock and key), combination, and keycard.
# Locked basic doors will be assumed to stay locked. Enemies will path around them if they are still closed and locked. If opened, enemies will see them as valid paths. if the door is closed as they approach it, it will open and stay opened. The player will have a free action to close or open a door whenever near one. Once a door is opened, it is permanently unlocked. A door cannot (for now) return to being locked after being unlocked.
# for the other two types, units who have the pass code or the keycard will be able to pass through the door when their patrol path takes them through it, or when they have reason to pursue an enemy into that room. The door will open as they approach it, and close again automatically one turn later, leaving a very short window of opportunity for friendly units to slip through.

@export var is_locked := true
@export var is_open := false
@export var key_id : StringName = ""

@onready var _mesh : MeshInstance3D = %MeshInstance3D
@onready var _point_one_marker : Marker3D = %SideOneMarker
@onready var _point_two_marker : Marker3D = %SideTwoMarker

var point_one : GridPoint
var point_two : GridPoint

var signature : String

func _ready() -> void:
	_build_signature()
	if is_open:
		open()


func can_unit_pass(_unit : Unit) -> bool:
	return false


func open(leave_unlocked := false) -> void:
	_mesh.visible = false
	is_open = true
	if leave_unlocked:
		is_locked = false


func close() -> void:
	_mesh.visible = true
	is_open = false


func _find_point(pos : Vector3) -> GridPoint:
	var board_pos = Vector3i(pos)
	return Level.current.nav_map.point_map_by_grid_coords.get(board_pos)


func _build_signature() -> void:
	var p1 = _point_one_marker.global_position
	var p2 = _point_two_marker.global_position
	var vector = (p1 + p2) / 2.0
	signature = str(vector)
	print(signature)


func setup_points() -> void:
	point_one = _find_point(_point_one_marker.global_position)
	point_two = _find_point(_point_two_marker.global_position)
	print(point_one.position)
	print(point_two.position)