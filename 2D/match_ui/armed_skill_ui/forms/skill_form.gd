## UI element representing a form that must be filled out before a skill can be used from the armed skill UI. Not all skills will have a form.
@abstract class_name SkillForm 
extends Node

## Emitted when the form is completed by the player.
signal confirmed(flags : Dictionary)

var skill : FormSkill

func wire_up(s : FormSkill) -> void:
	skill = s
	skill.form_instance = self
	confirmed.connect(func (flags : Dictionary):
		skill.use(flags)
		Events.skill_disarmed.emit()
	)

func _exit_tree() -> void:
	skill.form_instance = null