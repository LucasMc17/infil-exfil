@tool
## The basic class of enemy in the game. Initializes own logic around decision making and player awareness tracking and acts autonomously during gameplay.
class_name EnemyUnit
extends Unit

static var STUN_IMAGE := FileReference.new("uid://7g1qemtda6wf")
static var SLEEP_IMAGE := FileReference.new('uid://bvkgv4bux21nd')
static var INVESTIGATING_IMAGE := FileReference.new('uid://c0c8hi370vmj4')
static var HALF_ALERT_IMAGE := FileReference.new('uid://b1mgenlur5ke3')
static var FULL_ALERT_IMAGE := FileReference.new('uid://qrdq7awobm4q')

static var ENEMY_YELL = FileReference.new('uid://beenh2i58pt2e')

## Starting queue of directives to perform when unaware. Passed directly to the [DecisionDirectorModule].
@export var unaware_base_directives : Array[Directive] = []
## Starting queue of directives to perform when alerted. Passed directly to the [DecisionDirectorModule].
@export var alerted_base_directives : Array[Directive] = []
## Any keys the unit possesses.
@export var keys : Array[DoorKey]
## Any key combinations the unit possesses.
@export var combos : Array[DoorKeyCombination]
## The keys this unit has in their inventory, which they can use to access locked doors and which will be dropped on death or incapacitation.
@export var known_combinations : Array[DoorKeyCombination]
## The enemies intel clearance level. Enemies will have access to all intel on the current Level which has a clearance level equal to or lesser than their own.
@export var intel_clearance := 1
## Additional intel which this unit possesses about the current level, which is not shared by every other unit in the level. Individual clearance levels are irrelevant for this list.
@export var intel : Array[LevelIntel]

## How likely the unit is to run for the alarm each turn when alarmed by the player's units.
@export_range(0.0, 1.0, 0.01, "suffix:%") var alarm_run_chance := 0.5
## How likely the unit is to break under interrogation by the player's units.
@export_range(0.0, 1.0, 0.01, "suffix:%") var answer_chance := 0.75

## The enemy unit's awareness module.
var awareness := EnemyUnitAwarenessModule.new(self)
## The enemy unit's decision director.
var decision_director : DecisionDirectorModule
## Dictionary of skills usable by this enemy unit by name.
var available_skills : Dictionary[String, Skill] = {}

## Whether or not this unit has already revealed intel to the player under interrogation.
var gave_info_to_player := false

# Temporary vars to be reset at the end of next turn
## The unit which this unit was last blocked by when attempting to path to a specific point with no favorable alternate path.
var temp_blocker : Unit
## The path of another unit which this unit has just blocked. Used to help find a new position to move to where desirable actions can be performed but the path is unblocked.
var temp_blocking_path : PackedVector3Array = []

## Boolean representing whether or not this unit will actively respond to sounds heard within the level. Usually updated by entering/exiting certain directives.
var listening := true

@onready var seeing_zone : SeeingZone = %SeeingZone
@onready var _status_indicator : Sprite3D = %StatusIndicator
@onready var suppression_indicator : SuppressionIndicator = %SuppressionIndicator

func _ready():
	super()
	if !Engine.is_editor_hint():
		for child in skill_machine.get_children():
			available_skills[child.name] = child
		awareness.awareness_changed.connect(_on_awareness_changed)
		decision_director = DecisionDirectorModule.new(self, awareness)
		debug_label.change_param('awareness_level', awareness.AwarenessLevel.find_key(awareness.awareness_level))
		debug_label.change_param('targets', '[]')
		Events.alarm_raised.connect(_on_alarm_raised)
		Events.alarm_ended.connect(_on_alarm_ended)
		Events.unit_disabled.connect(_on_unit_disabled)
		seeing_zone.friendly_seen.connect(_on_seeing_zone_friendly_seen)
		seeing_zone.body_seen.connect(_on_seeing_zone_body_seen)


func _exit_tree() -> void:
	decision_director.free()
	# TODO: Create a new class called LogicModule which inherits directly from Object and has a cleanup method we can overwrite. The inconsistency between classes that auto free and ones that must manually free also means we are definitely having some memory leakage here. If we cannot get them to consistently free automatically, we have to be really consistent with manually freeing them.
	# NOTE: Ideally we would make these RefCounteds and then this would simply delete itself when all references disappeared. For some reason this has not been working for me yet. The reference count does not seem to drop when the unit is freed. At least some of the refs are connections to global signals, but at that point, freeing them would be pretty manual anyway if I had to manually disconnect those signals.
	awareness.enemy_knowledge.free()
	awareness.friendly_knowledge.free()
	awareness.free()


func check_for_detection() -> void:
	DebugConsole.log("Checking for detection", 2)
	seeing_zone.check_detection()
	awareness.friendly_knowledge.confirm_all_sightings()


func move(movement_name : String, end_point : Vector3i, exact_point := true, point_radius := 3) -> void:
	_on_movement_began()
	movement_machine.current_state.transition(movement_name, {"end_point": end_point, "exact_point": exact_point, "point_radius": point_radius})


func _on_unit_disabled(unit : Unit) -> void:
	if unit == self or unit == awareness.friendly_knowledge.suppression_target:
		awareness.friendly_knowledge.lose_suppression()


func _on_seeing_zone_friendly_seen(friendlies: Array[FriendlyUnit]) -> void:
	DebugConsole.log("Enemy Sees Friendly/Friendlies", 2)
	awareness.see_friendlies(friendlies, true)

func _on_seeing_zone_body_seen(bodies : Array[Unit]) -> void:
	DebugConsole.log("Enemy Sees Body/Bodies", 2)
	awareness.see_bodies(bodies)


func _on_awareness_changed(_old_awareness, _new_awareness):
	decision_director.clear_directive()
	update_indicator()


func _on_alarm_raised(_raiser) -> void:
	awareness.has_seen_enemies = true
	awareness.friendly_knowledge.last_poc = Level.current.alarm.alarm_point
	awareness.alarm(false)


func _on_alarm_ended() -> void:
	awareness.alert()


func activate():
	super()
	awareness.friendly_knowledge.confirm_all_sightings()
	awareness.resolve_grace_period()
	update_indicator()
	if awareness.player_aware:
		Level.current.level_camera.fix_to_actor(self)


func lose_consciousness() -> void:
	super()
	update_indicator()


func search() -> void:
	super()
	for key : DoorKey in keys:
		if !Level.current.player_keys.has(key):
			Level.current.player_keys.append(key)


func _on_damage() -> void:
	awareness.friendly_knowledge.lose_suppression()


func _on_die() -> void:
	update_indicator()


func regain_consciousness() -> void:
	super()
	awareness.alert()
	update_indicator()


func forfeit_turn() -> void:
	temp_blocker = null
	temp_blocking_path = []
	super()


func react_to_sighting(nav_zone : NavZone, is_first_sighting := true) -> void:
	speak(Barks.get_first_contact_line(nav_zone) if is_first_sighting else Barks.get_resumed_contact_line(nav_zone))
	await get_tree().create_timer(0.1).timeout
	make_sound(ENEMY_YELL.value)


func make_sound(sound : Sound) -> void:
	Level.current.make_sound(global_position, sound, [self])

## Update the enemy's icon status indicator.
func update_indicator() -> void:
	if unit_status == Status.DEAD:
		_status_indicator.texture = null
	elif unit_status == Status.UNCONSCIOUS:
		_status_indicator.texture = SLEEP_IMAGE.value
	elif unit_status == Status.STUNNED:
		_status_indicator.texture = STUN_IMAGE.value
	elif awareness.is_alarmed():
		if awareness.is_in_grace_period:
			_status_indicator.texture = HALF_ALERT_IMAGE.value
		else:
			_status_indicator.texture = FULL_ALERT_IMAGE.value
	else:
		_status_indicator.texture = null
	

func has_key_for(door : Door) -> bool:
	# TODO: Could be optimized with a Dictionary.
	for key : DoorKey in door.accepted_keys:
		if keys.has(key):
			return true
	return false


func has_combination_for(door : Door) -> bool:
	return known_combinations.has(door.accepted_combination)
