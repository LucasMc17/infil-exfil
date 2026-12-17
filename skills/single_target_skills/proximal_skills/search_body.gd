extends ProximalSkill

func get_visibility() -> bool:
	get_all_targets()
	return !potential_targets.is_empty()


func begin_use() -> void:
	target.search()
	super()
