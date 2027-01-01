extends SkillForm

@onready var output : Label = %Output

@onready var num_buttons : Array[Button] = [%Button0, %Button1, %Button2, %Button3, %Button4, %Button5, %Button6, %Button7, %Button8, %Button9]
@onready var delete_button : Button = %ButtonDelete
@onready var enter_button : Button = %ButtonEnter

var input : String = "":
	set(val):
		input = val
		if output:
			output.text = input

func _ready() -> void:
	var i = 0
	for button : Button in num_buttons:
		button.pressed.connect(_add_digit.bind(i))
		i += 1
	
	delete_button.pressed.connect(_remove_digit)
	enter_button.pressed.connect(_confirm)


func _add_digit(digit : int) -> void:
	if input.length() < 4:
		input += str(digit)


func _remove_digit() -> void:
	if input.length():
		input = input.substr(0, input.length() - 1)


func _confirm() -> void:
	confirmed.emit({"code": input})