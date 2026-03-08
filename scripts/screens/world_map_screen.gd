extends Control

signal mission_selected(mission_id: String)

var selected_mission_id: String = ""

@onready var background: Panel = $Background
@onready var map_panel: Panel = $MarginContainer/VBoxContainer/MapPanel
@onready var mission_button: Button = $MarginContainer/VBoxContainer/MissionButton
@onready var map_label: Label = $MarginContainer/VBoxContainer/MapPanel/MapLabel
@onready var guide_label: Label = $MarginContainer/VBoxContainer/GuideRow/GuideLabel


func _ready() -> void:
	_apply_visual_theme()
	mission_button.pressed.connect(_on_mission_button_pressed)


func setup(mission: Dictionary) -> void:
	selected_mission_id = str(mission.get("id", ""))
	var country: String = str(mission.get("country", "Destination"))
	mission_button.text = "Lancer la mission: %s" % country
	map_label.text = "Carte simplifiee\n\n[Europe]      [Asie]\n\n      * %s" % country
	guide_label.text = "Lina: on prepare le trajet. Clique pour rejoindre %s." % country


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#ECF4F4")
	background.add_theme_stylebox_override("panel", bg_style)

	var map_style: StyleBoxFlat = StyleBoxFlat.new()
	map_style.bg_color = Color("#FFFFFF")
	map_style.corner_radius_top_left = 14
	map_style.corner_radius_top_right = 14
	map_style.corner_radius_bottom_left = 14
	map_style.corner_radius_bottom_right = 14
	map_style.border_width_left = 2
	map_style.border_width_top = 2
	map_style.border_width_right = 2
	map_style.border_width_bottom = 2
	map_style.border_color = Color("#A8CACC")
	map_panel.add_theme_stylebox_override("panel", map_style)
	guide_label.add_theme_font_size_override("font_size", 18)
	mission_button.add_theme_font_size_override("font_size", 22)


func _on_mission_button_pressed() -> void:
	if selected_mission_id.is_empty():
		return
	mission_selected.emit(selected_mission_id)