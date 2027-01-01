class_name Interrogate
extends FormSkill

enum QueryType {
	OBJECTIVE,
	USEFUL
}

var query : QueryType

func get_visibility() -> bool:
	if !super():
		return false
	return !!user.captive

func setup_overrides(overrides : Dictionary) -> void:
	pass
	# if overrides.has("query"):
	# 	query = QueryType[overrides.query]


func begin_use() -> void:
	super()
	if user.captive.gave_info_to_player:
		user.captive.speak(Barks.get_refusal_line(false, true))
		return
	var valid_intel = Level.current.get_valid_intel(user.captive.intel_clearance)
	if valid_intel.is_empty():
		user.captive.speak(Barks.get_refusal_line(true))
		return
	else:
		if Utilities.dice_roll(user.captive.answer_chance):
			var intel = valid_intel.pick_random()
			intel.told = true
			user.captive.gave_info_to_player = true
			user.captive.speak(intel.dialog_line) 
			return
		else:
			user.captive.speak(Barks.get_refusal_line(true))
			return