class_name Minimap
extends MarginContainer

@onready var _sub_vp : SubViewport = %SubViewport
@onready var _cam : Camera2D = %Camera2D

var target_position := Vector2.ZERO

func _ready() -> void:
	Events.level_loaded.connect(_on_level_loaded)
	Events.unit_activated.connect(_on_unit_activated)


func _process(_delta) -> void:
	_cam.position = lerp(_cam.position, target_position, 0.15)	


func _on_level_loaded() -> void:
	_sub_vp.add_child(Level.current.map)


func _on_unit_activated(unit : Unit) -> void:
	target_position = Vector2(unit.position.x * 64 - 32, unit.position.z * 64 - 32)
