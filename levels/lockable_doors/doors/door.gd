@tool
class_name Door
extends Node3D

enum LockingMode {
	MECHANICAL,
	DIGITAL,
	COMBINATION
}

# some design notes.
# doors will come in three varieties: basic (lock and key), combination, and keycard.
# Locked basic doors will be assumed to stay locked. Enemies will path around them if they are still closed and locked. If opened, enemies will see them as valid paths. if the door is closed as they approach it, it will open and stay opened. The player will have a free action to close or open a door whenever near one. Once a door is opened, it is permanently unlocked. A door cannot (for now) return to being locked after being unlocked.
# for the other two types, units who have the pass code or the keycard will be able to pass through the door when their patrol path takes them through it, or when they have reason to pursue an enemy into that room. The door will open as they approach it, and close again automatically one turn later, leaving a very short window of opportunity for friendly units to slip through.

@export var is_locked := true
@export var is_open := false

@export_group("Locking Mode")
@export var locking_mode : LockingMode = LockingMode.MECHANICAL:
	set(val):
		if Engine.is_editor_hint():
			locking_mode = val
			accepted_keys = []
			if locking_mode == LockingMode.MECHANICAL:
				will_autoclose = false
				accepted_combination = -1
			elif locking_mode == LockingMode.DIGITAL:
				will_autoclose = true
				accepted_combination = -1
			elif locking_mode == LockingMode.COMBINATION:
				will_autoclose = true
				accepted_combination = 0
			notify_property_list_changed()

@export var accepted_keys : Array[StringName]
@export var accepted_combination : int

@export_group("Autoclose")
@export var will_autoclose := false:
	set(val):
		will_autoclose = val
		notify_property_list_changed()
@export var max_turns_til_close := 2


@onready var _mesh : MeshInstance3D = %MeshInstance3D
@onready var _point_one_marker : Marker3D = %SideOneMarker
@onready var _point_two_marker : Marker3D = %SideTwoMarker

var point_one : GridPoint
var point_two : GridPoint
var turns_til_close := 0

var signature : String

func _ready() -> void:
	_build_signature()
	if is_open:
		open()
	Events.player_turn_ended.connect(_on_player_turn_ended)


func can_unit_pass(_unit : Unit) -> bool:
	if is_open:
		return true
	if locking_mode == LockingMode.MECHANICAL:
		return !is_locked
	elif locking_mode == LockingMode.DIGITAL:
		# return unit.has_key()
		return true
	elif locking_mode == LockingMode.COMBINATION:
		# return unit.has_combination()
		return true
	return false


func open(leave_unlocked := false) -> void:
	_mesh.visible = false
	is_open = true
	if leave_unlocked:
		is_locked = false
	if will_autoclose:
		turns_til_close = max_turns_til_close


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


func setup_points() -> void:
	point_one = _find_point(_point_one_marker.global_position)
	point_two = _find_point(_point_two_marker.global_position)


func _on_player_turn_ended() -> void:
	if is_open and is_locked and will_autoclose:
		turns_til_close -= 1
		if turns_til_close == 0:
			close()

func _validate_property(property: Dictionary) -> void:
	if property.name == "max_turns_til_close":
		if !will_autoclose:
			property.usage = PROPERTY_USAGE_NO_EDITOR
		else:
			property.usage = PROPERTY_USAGE_DEFAULT
	if locking_mode == LockingMode.COMBINATION:
		if property.name == "accepted_combination":
			property.usage = PROPERTY_USAGE_DEFAULT
		if property.name == "accepted_keys":
			property.usage = PROPERTY_USAGE_NO_EDITOR
	else:
		if property.name == "accepted_combination":
			property.usage = PROPERTY_USAGE_NO_EDITOR
		if property.name == "accepted_keys":
			property.usage = PROPERTY_USAGE_DEFAULT
	
