extends SkillForm

@onready var _objective_button : Button = %ObjectiveButton
@onready var _useful_button : Button = %UsefulButton

func _ready() -> void:
	_objective_button.pressed.connect(confirmed.emit.bind({"query": 0}))
	_useful_button.pressed.connect(confirmed.emit.bind({"query": 1}))