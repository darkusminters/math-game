extends Window

signal math_solved

@onready var left_label: Label = $QuestionContainer/LeftLabel
@onready var right_label: Label = $QuestionContainer/RightLabel

var questions = [
	{"left": "2 +", "right": "= 5", "answer": 3},
	{"left": "6 -", "right": "= 4", "answer": 2},
	{"left": "3 ×", "right": "= 12", "answer": 4},
	{"left": "10 ÷", "right": "= 2", "answer": 5},
	{"left": "4 +", "right": "= 9", "answer": 5},
	{"left": "8 -", "right": "= 3", "answer": 5},
	{"left": "2 ×", "right": "= 10", "answer": 5},
	{"left": "12 ÷", "right": "= 3", "answer": 4}
]

var current_question = {}


func _ready() -> void:
	new_question()


func new_question() -> void:
	current_question = questions.pick_random()
	left_label.text = current_question["left"]
	right_label.text = current_question["right"]


func check_answer(answer: int) -> void:
	if answer == current_question["answer"]:
		hide()
		math_solved.emit()
	else:
		print("Wrong answer! Try again.")


func _on_button_pressed() -> void:
	# Temporary test: pressing the button checks the answer 3.
	check_answer(3)
