## Texture Button representing a possible skill for arming by the active unit. Must be initialized with the [build] function before being added to the scene.
class_name UnitSkill
extends TextureButton

## The skill this button represents.
var skill_res : Skill
var index : int

@onready var _label : Label = %Label
@onready var _index_label : Label = %Index

func _ready() -> void:
	if skill_res:
		_label.text = skill_res.name
		refresh_affordability()
	if index:
		_index_label.text = str(index)


## Initialize the button with a skill, and create a number key shortcut for arming the skill.
func build(skill : Skill, i : int) -> void:
	index = i
	if i < 10:
		shortcut = Shortcut.new()
		var key_event := InputEventKey.new()
		key_event.keycode = 48 + i as Key
		shortcut.events.append(key_event)
	skill_res = skill


## Check if the active unit can afford to use the skill via the skill's own [get_affordability] method. Disabled the button if the unit cannot afford the skill.
func refresh_affordability() -> void:
	var affordable = skill_res.get_affordability()
	if !affordable:	
		disabled = true
		# TODO: This is temporary. Long term there will be separate versions of the buttons when disabled in their theme.
		modulate.a = 0.5
	else:
		disabled = false
		modulate.a = 1.0


func _on_pressed() -> void:
	if Level.current.allow_inputs:
		Level.current.movement_system.deactivate()
		Events.skill_armed.emit(skill_res)
