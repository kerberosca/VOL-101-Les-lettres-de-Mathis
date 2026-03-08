extends Control

signal read_letter_requested

@onready var background: Panel = $Background
@onready var title_label: Label = $MarginContainer/VBoxContainer/TitleLabel
@onready var summary_label: Label = $MarginContainer/VBoxContainer/SummaryLabel
@onready var coach_label: Label = $MarginContainer/VBoxContainer/CharacterPanel/CharacterRow/CoachLabel
@onready var character_panel: Panel = $MarginContainer/VBoxContainer/CharacterPanel
@onready var read_button: Button = $MarginContainer/VBoxContainer/ReadLetterButton


func _ready() -> void:
	_apply_visual_theme()
	read_button.pressed.connect(_on_read_button_pressed)


func setup(mission: Dictionary) -> void:
	var country: String = str(mission.get("country", "Destination"))
	title_label.text = str(mission.get("title", "Mission"))
	var fallback_summary: String = "Destination: %s" % country
	summary_label.text = str(mission.get("summary", fallback_summary))
	coach_label.text = "Mathis: cap sur %s. Termine la mission pour gagner ton badge." % country

	character_panel.scale = Vector2(0.98, 0.98)
	var pulse_tween: Tween = create_tween()
	pulse_tween.tween_property(character_panel, "scale", Vector2(1.0, 1.0), 0.22)


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#F6F1E7")
	background.add_theme_stylebox_override("panel", bg_style)

	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color("#FFFFFF")
	panel_style.corner_radius_top_left = 14
	panel_style.corner_radius_top_right = 14
	panel_style.corner_radius_bottom_left = 14
	panel_style.corner_radius_bottom_right = 14
	panel_style.border_width_left = 2
	panel_style.border_width_top = 2
	panel_style.border_width_right = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color("#CFC0A6")
	character_panel.add_theme_stylebox_override("panel", panel_style)

	title_label.add_theme_font_size_override("font_size", 38)
	summary_label.add_theme_font_size_override("font_size", 21)
	coach_label.add_theme_font_size_override("font_size", 20)
	coach_label.add_theme_color_override("font_color", Color("#245A55"))

	read_button.add_theme_font_size_override("font_size", 24)


func _on_read_button_pressed() -> void:
	read_letter_requested.emit()