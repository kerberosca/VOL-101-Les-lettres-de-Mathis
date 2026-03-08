extends Control

signal start_requested

@onready var background: Panel = $Background
@onready var title_label: Label = $MarginContainer/VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $MarginContainer/VBoxContainer/SubtitleLabel
@onready var guide_line: Label = $MarginContainer/VBoxContainer/GuideLine
@onready var start_button: Button = $MarginContainer/VBoxContainer/StartButton
@onready var mathis_card: Panel = $MarginContainer/VBoxContainer/HeroRow/MathisCard
@onready var guide_card: Panel = $MarginContainer/VBoxContainer/HeroRow/GuideCard


func _ready() -> void:
	_apply_visual_theme()
	_animate_intro()
	start_button.pressed.connect(_on_start_button_pressed)


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#F7F2E8")
	background.add_theme_stylebox_override("panel", bg_style)

	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#FFFFFF")
	card_style.corner_radius_top_left = 18
	card_style.corner_radius_top_right = 18
	card_style.corner_radius_bottom_left = 18
	card_style.corner_radius_bottom_right = 18
	card_style.border_width_left = 2
	card_style.border_width_top = 2
	card_style.border_width_right = 2
	card_style.border_width_bottom = 2
	card_style.border_color = Color("#D9C6A8")
	mathis_card.add_theme_stylebox_override("panel", card_style)
	guide_card.add_theme_stylebox_override("panel", card_style)

	title_label.add_theme_font_size_override("font_size", 44)
	subtitle_label.add_theme_font_size_override("font_size", 22)
	guide_line.add_theme_font_size_override("font_size", 19)
	title_label.add_theme_color_override("font_color", Color("#1A3640"))
	subtitle_label.add_theme_color_override("font_color", Color("#3E4E55"))
	guide_line.add_theme_color_override("font_color", Color("#2F6B5F"))

	start_button.add_theme_font_size_override("font_size", 24)
	start_button.add_theme_color_override("font_color", Color("#FFFFFF"))
	var start_style: StyleBoxFlat = StyleBoxFlat.new()
	start_style.bg_color = Color("#1F7A6C")
	start_style.corner_radius_top_left = 14
	start_style.corner_radius_top_right = 14
	start_style.corner_radius_bottom_left = 14
	start_style.corner_radius_bottom_right = 14
	start_button.add_theme_stylebox_override("normal", start_style)
	start_button.add_theme_stylebox_override("hover", start_style)


func _animate_intro() -> void:
	mathis_card.modulate = Color(1.0, 1.0, 1.0, 0.0)
	guide_card.modulate = Color(1.0, 1.0, 1.0, 0.0)
	start_button.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var intro_tween: Tween = create_tween()
	intro_tween.tween_property(mathis_card, "modulate:a", 1.0, 0.35)
	intro_tween.tween_property(guide_card, "modulate:a", 1.0, 0.35)
	intro_tween.tween_property(start_button, "modulate:a", 1.0, 0.25)


func _on_start_button_pressed() -> void:
	start_requested.emit()