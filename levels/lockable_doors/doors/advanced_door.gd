extends Door


@export var max_turns_til_close := 2

var turns_til_close := 0

func _ready() -> void:
	super()
	Events.player_turn_ended.connect(_on_player_turn_ended)


func open(leave_unlocked := false) -> void:
	super(leave_unlocked)
	turns_til_close = max_turns_til_close


func can_unit_pass(_unit : Unit) -> bool:
	# TEMPORARY
	return true


func _on_player_turn_ended() -> void:
	if is_open and is_locked:
		turns_til_close -= 1
		if turns_til_close == 0:
			close()
