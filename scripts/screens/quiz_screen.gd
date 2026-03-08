extends Control

signal quiz_completed(answers: Array)

var questions: Array = []
var answers: Array = []
var current_index: int = 0
var current_score: int = 0

@onready var background: Panel = $Background
@onready var progress_label: Label = $MarginContainer/VBoxContainer/TopHudRow/ProgressLabel
@onready var score_label: Label = $MarginContainer/VBoxContainer/TopHudRow/ScoreLabel
@onready var guide_hint_label: Label = $MarginContainer/VBoxContainer/GuideRow/GuideHintLabel
@onready var question_label: Label = $MarginContainer/VBoxContainer/QuestionLabel
@onready var choice_a_button: Button = $MarginContainer/VBoxContainer/ChoiceAButton
@onready var choice_b_button: Button = $MarginContainer/VBoxContainer/ChoiceBButton
@onready var choice_c_button: Button = $MarginContainer/VBoxContainer/ChoiceCButton
@onready var feedback_label: Label = $MarginContainer/VBoxContainer/FeedbackLabel


func _ready() -> void:
	_apply_visual_theme()
	choice_a_button.pressed.connect(_on_choice_pressed.bind(0))
	choice_b_button.pressed.connect(_on_choice_pressed.bind(1))
	choice_c_button.pressed.connect(_on_choice_pressed.bind(2))


func setup(quiz_questions: Array) -> void:
	questions = quiz_questions.duplicate(true)
	answers.clear()
	current_index = 0
	current_score = 0
	feedback_label.text = ""
	_update_score_label()

	if questions.is_empty():
		progress_label.text = ""
		question_label.text = "Aucune question disponible."
		_set_choice_buttons_disabled(true)
		return

	_set_choice_buttons_disabled(false)
	_show_current_question()


func _show_current_question() -> void:
	if current_index >= questions.size():
		feedback_label.text = "Quiz termine !"
		quiz_completed.emit(answers)
		return

	var question_data: Dictionary = questions[current_index]
	var choices: Array = []
	var raw_choices: Variant = question_data.get("choices", [])
	if typeof(raw_choices) == TYPE_ARRAY:
		choices = raw_choices

	progress_label.text = "Question %d / %d" % [current_index + 1, questions.size()]
	question_label.text = str(question_data.get("question", "Question"))
	guide_hint_label.text = "Lina: prends ton temps, lis chaque choix et vise juste."

	_assign_choice(choice_a_button, choices, 0)
	_assign_choice(choice_b_button, choices, 1)
	_assign_choice(choice_c_button, choices, 2)


func _assign_choice(button: Button, choices: Array, index: int) -> void:
	if index < choices.size():
		button.visible = true
		button.disabled = false
		button.text = str(choices[index])
	else:
		button.visible = false
		button.disabled = true
		button.text = ""


func _set_choice_buttons_disabled(value: bool) -> void:
	choice_a_button.disabled = value
	choice_b_button.disabled = value
	choice_c_button.disabled = value


func _on_choice_pressed(choice_index: int) -> void:
	if current_index >= questions.size():
		return

	var question_data: Dictionary = questions[current_index]
	var correct_index: int = int(question_data.get("correct_index", -1))
	var is_correct: bool = (choice_index == correct_index)

	if is_correct:
		current_score += 1
		feedback_label.text = "Bonne reponse ! Tu gagnes 1 point."
	else:
		feedback_label.text = "Pas loin. Continue, tu peux remonter ton score."

	_update_score_label()
	answers.append(choice_index)
	current_index += 1

	_set_choice_buttons_disabled(true)
	await get_tree().create_timer(0.25).timeout
	_set_choice_buttons_disabled(false)
	_show_current_question()


func _update_score_label() -> void:
	score_label.text = "Score: %d" % current_score


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#EEF4EA")
	background.add_theme_stylebox_override("panel", bg_style)

	question_label.add_theme_font_size_override("font_size", 26)
	guide_hint_label.add_theme_font_size_override("font_size", 18)
	feedback_label.add_theme_font_size_override("font_size", 18)

	choice_a_button.add_theme_font_size_override("font_size", 21)
	choice_b_button.add_theme_font_size_override("font_size", 21)
	choice_c_button.add_theme_font_size_override("font_size", 21)