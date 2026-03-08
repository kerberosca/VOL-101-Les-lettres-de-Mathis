extends Control

signal back_to_map_requested

@onready var background: Panel = $Background
@onready var title_label: Label = $MarginContainer/VBoxContainer/TitleLabel
@onready var stars_label: Label = $MarginContainer/VBoxContainer/CelebrationRow/StarsLabel
@onready var badge_icon: TextureRect = $MarginContainer/VBoxContainer/CelebrationRow/BadgeIcon
@onready var quiz_label: Label = $MarginContainer/VBoxContainer/QuizLabel
@onready var culture_label: Label = $MarginContainer/VBoxContainer/CultureLabel
@onready var badge_label: Label = $MarginContainer/VBoxContainer/BadgeLabel
@onready var progression_label: Label = $MarginContainer/VBoxContainer/ProgressionLabel
@onready var recap_label: Label = $MarginContainer/VBoxContainer/RecapLabel
@onready var back_button: Button = $MarginContainer/VBoxContainer/BackToMapButton


func _ready() -> void:
	_apply_visual_theme()
	back_button.pressed.connect(_on_back_button_pressed)


func setup(mission: Dictionary, result: Dictionary) -> void:
	var country: String = str(mission.get("country", ""))
	var quiz_score: int = int(result.get("quiz_score", 0))
	var quiz_total: int = int(result.get("quiz_total", 0))
	var culture_score: int = int(result.get("culture_score", 0))
	var culture_total: int = int(result.get("culture_total", 0))
	var badge_name: String = str(result.get("badge_name", "Explorateur"))
	var progression_level: int = int(result.get("progression_level", 1))

	var ratio_quiz: float = 0.0 if quiz_total == 0 else float(quiz_score) / float(quiz_total)
	var ratio_culture: float = 0.0 if culture_total == 0 else float(culture_score) / float(culture_total)
	var global_ratio: float = (ratio_quiz + ratio_culture) * 0.5
	var star_count: int = clampi(int(round(global_ratio * 3.0)), 1, 3)

	title_label.text = "Mission terminee: %s" % country
	stars_label.text = "Etoiles: %s%s" % ["*".repeat(star_count), "-".repeat(3 - star_count)]
	quiz_label.text = "Score comprehension: %d / %d" % [quiz_score, quiz_total]
	culture_label.text = "Score activite culturelle: %d / %d" % [culture_score, culture_total]
	badge_label.text = "Badge debloque: %s" % badge_name
	progression_label.text = "Progression: niveau %d / 5" % progression_level
	recap_label.text = "Bravo ! Tu avances dans ton passeport de voyage."

	_play_reward_animation()


func _play_reward_animation() -> void:
	badge_icon.scale = Vector2(0.85, 0.85)
	var tween: Tween = create_tween()
	tween.tween_property(badge_icon, "scale", Vector2(1.0, 1.0), 0.2)
	tween.tween_property(badge_icon, "scale", Vector2(0.95, 0.95), 0.18)
	tween.tween_property(badge_icon, "scale", Vector2(1.0, 1.0), 0.18)


func _apply_visual_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#EFF5EA")
	background.add_theme_stylebox_override("panel", bg_style)

	title_label.add_theme_font_size_override("font_size", 38)
	stars_label.add_theme_font_size_override("font_size", 24)
	recap_label.add_theme_font_size_override("font_size", 20)
	back_button.add_theme_font_size_override("font_size", 22)


func _on_back_button_pressed() -> void:
	back_to_map_requested.emit()