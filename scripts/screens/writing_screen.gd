extends Control

signal writing_completed(writing_text: String)

@onready var background: Panel = $Background
@onready var guide_hint_label: Label = $MarginContainer/VBoxContainer/GuideRow/GuideHintLabel
@onready var prompt_label: Label = $MarginContainer/VBoxContainer/PromptLabel
@onready var writing_input: TextEdit = $MarginContainer/VBoxContainer/WritingInput
@onready var helper_label: Label = $MarginContainer/VBoxContainer/HelperLabel
@onready var submit_button: Button = $MarginContainer/VBoxContainer/SubmitButton


func _ready() -> void:
	_apply_visual_theme()
	submit_button.pressed.connect(_on_submit_button_pressed)


func setup(mission: Dictionary) -> void:
	prompt_label.text = str(mission.get("writing_prompt", "Ecris une courte reponse a Mathis."))
	guide_hint_label.text = "Lina: pense a 2 idees apprises pendant la mission, puis ecris-les."
	writing_input.text = ""
	helper_label.text = "Minimum: 10 caracteres."


func _on_submit_button_pressed() -> void:
	var text: String = writing_input.text.strip_edges()
	if text.length() < 10:
		helper_label.text = "Ecris au moins 10 caracteres avant de continuer."
		return

	writing_completed.emit(text)


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#F5F0E8")
	background.add_theme_stylebox_override("panel", bg_style)

	guide_hint_label.add_theme_font_size_override("font_size", 18)
	prompt_label.add_theme_font_size_override("font_size", 20)
	helper_label.add_theme_font_size_override("font_size", 18)
	submit_button.add_theme_font_size_override("font_size", 22)