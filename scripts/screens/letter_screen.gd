extends Control

signal continue_requested

@onready var background: Panel = $Background
@onready var title_label: Label = $MarginContainer/VBoxContainer/LetterTitleLabel
@onready var emotion_label: Label = $MarginContainer/VBoxContainer/TopRow/EmotionLabel
@onready var body_label: Label = $MarginContainer/VBoxContainer/LetterBodyLabel
@onready var continue_button: Button = $MarginContainer/VBoxContainer/ContinueButton


func _ready() -> void:
	_apply_visual_theme()
	continue_button.pressed.connect(_on_continue_button_pressed)


func setup(mission: Dictionary) -> void:
	var country: String = str(mission.get("country", "ce pays"))
	title_label.text = str(mission.get("letter_title", "Lettre"))
	body_label.text = str(mission.get("letter_body", ""))
	emotion_label.text = "Message de Mathis depuis %s: il compte sur toi pour continuer l'aventure." % country


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#F8F3EA")
	background.add_theme_stylebox_override("panel", bg_style)

	title_label.add_theme_font_size_override("font_size", 38)
	emotion_label.add_theme_font_size_override("font_size", 19)
	emotion_label.add_theme_color_override("font_color", Color("#2F6B5F"))
	body_label.add_theme_font_size_override("font_size", 20)

	continue_button.add_theme_font_size_override("font_size", 22)


func _on_continue_button_pressed() -> void:
	continue_requested.emit()