extends Control

signal culture_completed(score: int, total: int)

var culture_items: Array = []
var round_seconds_left: int = 30
var activity_finished: bool = false

@onready var background: Panel = $Background
@onready var timer_label: Label = $MarginContainer/VBoxContainer/StatusRow/TimerLabel
@onready var live_score_label: Label = $MarginContainer/VBoxContainer/StatusRow/LiveScoreLabel
@onready var guide_hint_label: Label = $MarginContainer/VBoxContainer/GuideRow/GuideHintLabel

@onready var row_1_label: Label = $MarginContainer/VBoxContainer/Row1/ItemLabel1
@onready var row_2_label: Label = $MarginContainer/VBoxContainer/Row2/ItemLabel2
@onready var row_3_label: Label = $MarginContainer/VBoxContainer/Row3/ItemLabel3

@onready var row_1_option: OptionButton = $MarginContainer/VBoxContainer/Row1/MatchOption1
@onready var row_2_option: OptionButton = $MarginContainer/VBoxContainer/Row2/MatchOption2
@onready var row_3_option: OptionButton = $MarginContainer/VBoxContainer/Row3/MatchOption3

@onready var feedback_label: Label = $MarginContainer/VBoxContainer/FeedbackLabel
@onready var validate_button: Button = $MarginContainer/VBoxContainer/ValidateButton
@onready var round_timer: Timer = $RoundTimer


func _ready() -> void:
	_apply_visual_theme()
	validate_button.pressed.connect(_on_validate_button_pressed)
	round_timer.timeout.connect(_on_round_timer_timeout)
	row_1_option.item_selected.connect(_on_match_changed)
	row_2_option.item_selected.connect(_on_match_changed)
	row_3_option.item_selected.connect(_on_match_changed)


func setup(items: Array) -> void:
	culture_items = items.duplicate(true)
	feedback_label.text = ""
	activity_finished = false
	round_seconds_left = 30
	guide_hint_label.text = "Lina: associe les elements avant la fin du temps."

	_populate_options()
	_set_interaction_enabled(true)
	_update_timer_label()
	_update_live_score()

	if culture_items.is_empty():
		guide_hint_label.text = "Aucun element culturel pour cette mission."
		return

	round_timer.start()


func _populate_options() -> void:
	var labels: Array[Label] = [row_1_label, row_2_label, row_3_label]
	var options: Array[OptionButton] = [row_1_option, row_2_option, row_3_option]

	var words: Array = []
	for item in culture_items:
		words.append(str(item.get("word", "")))
	words.shuffle()

	for index in range(options.size()):
		var label: Label = labels[index]
		var option: OptionButton = options[index]
		option.clear()

		if index < culture_items.size():
			label.text = str(culture_items[index].get("label", "Element"))
			for word in words:
				option.add_item(word)
			option.disabled = false
			if option.get_item_count() > 0:
				option.select(0)
		else:
			label.text = "-"
			option.disabled = true


func _on_validate_button_pressed() -> void:
	if activity_finished:
		return
	var total: int = _get_total()
	var score: int = _calculate_current_score()
	_complete_activity(score, total, "Defi valide !")


func _on_round_timer_timeout() -> void:
	if activity_finished:
		return

	round_seconds_left -= 1
	_update_timer_label()

	if round_seconds_left <= 0:
		var total: int = _get_total()
		var score: int = _calculate_current_score()
		_complete_activity(score, total, "Temps ecoule !")


func _on_match_changed(_index: int) -> void:
	if activity_finished:
		return
	_update_live_score()


func _calculate_current_score() -> int:
	var options: Array[OptionButton] = [row_1_option, row_2_option, row_3_option]
	var total: int = _get_total()
	var score: int = 0

	for index in range(total):
		var option: OptionButton = options[index]
		var selected_text: String = ""
		var selected_index: int = option.get_selected()
		if selected_index >= 0:
			selected_text = option.get_item_text(selected_index)

		var expected_text: String = str(culture_items[index].get("word", ""))
		if selected_text == expected_text:
			score += 1

	return score


func _get_total() -> int:
	return mini(culture_items.size(), 3)


func _update_live_score() -> void:
	var score: int = _calculate_current_score()
	var total: int = _get_total()
	live_score_label.text = "Score: %d / %d" % [score, total]


func _update_timer_label() -> void:
	timer_label.text = "Temps: %ds" % maxi(round_seconds_left, 0)


func _complete_activity(score: int, total: int, reason: String) -> void:
	activity_finished = true
	round_timer.stop()
	_set_interaction_enabled(false)
	feedback_label.text = "%s Score final: %d / %d" % [reason, score, total]
	culture_completed.emit(score, total)


func _set_interaction_enabled(value: bool) -> void:
	var options: Array[OptionButton] = [row_1_option, row_2_option, row_3_option]
	for option in options:
		if option.get_item_count() > 0:
			option.disabled = not value
	validate_button.disabled = not value


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#F7F5E9")
	background.add_theme_stylebox_override("panel", bg_style)

	timer_label.add_theme_font_size_override("font_size", 20)
	live_score_label.add_theme_font_size_override("font_size", 20)
	guide_hint_label.add_theme_font_size_override("font_size", 18)
	feedback_label.add_theme_font_size_override("font_size", 18)