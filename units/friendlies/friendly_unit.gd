@tool
## A unit under direct control by the player.
@icon("uid://bxjd3qs3f231j")
class_name FriendlyUnit 
extends Unit

func check_for_detection() -> void:
	DebugConsole.log("Checking for detection", 2)
	# var unit_id = get_instance_id()
	# for enemy : EnemyUnit in Level.current.all_enemies:
		# enemy.awareness.confirm_specific_sighting(unit_id)
	seen_zone.check_detection()
	get_instance_id()


## Checks if the unit is currently being suppressed by an enemy unit.
func is_suppressed_by(enemy : EnemyUnit) -> bool:
	return enemy.awareness.friendly_knowledge.suppression_target == self


func move(movement_name : String, path : Array[Vector3i]) -> void:
	_on_movement_began()
	movement_machine.current_state.transition(movement_name, {"path": path})


func activate():
	super()
	Level.current.level_camera.fix_to_actor(self)


func has_key_for(door : Door) -> bool:
	for key : DoorKey in door.accepted_keys:
		if Level.current.player_keys.has(key):
			return true
	return false


func _on_seen_zone_seen_by_enemies(enemies: Array[EnemyUnit]) -> void:
	DebugConsole.log("Friendly is Seen by Enemy/Enemies", 2)
	for enemy : EnemyUnit in enemies:
		enemy.awareness.see_friendlies(self, false)
