extends Control

const HOME_SCENE: PackedScene = preload("res://scenes/HomeScreen.tscn")
const WORLD_MAP_SCENE: PackedScene = preload("res://scenes/WorldMapScreen.tscn")
const MISSION_SCENE: PackedScene = preload("res://scenes/MissionScreen.tscn")
const LETTER_SCENE: PackedScene = preload("res://scenes/LetterScreen.tscn")
const QUIZ_SCENE: PackedScene = preload("res://scenes/QuizScreen.tscn")
const CULTURE_SCENE: PackedScene = preload("res://scenes/CultureGameScreen.tscn")
const WRITING_SCENE: PackedScene = preload("res://scenes/WritingScreen.tscn")
const RESULT_SCENE: PackedScene = preload("res://scenes/ResultScreen.tscn")

@onready var background: Panel = $Background
@onready var screen_container: MarginContainer = $ScreenContainer

var mission_manager: MissionManager
var current_screen: Control


func _ready() -> void:
	_apply_shell_theme()

	mission_manager = MissionManager.new()
	add_child(mission_manager)

	if not mission_manager.load_missions():
		push_error("Main: failed to load missions.")
		return

	mission_manager.select_mission_by_index(0)
	_show_home()


func _swap_screen(scene_to_load: PackedScene):
	if current_screen != null and is_instance_valid(current_screen):
		current_screen.queue_free()

	var next_screen = scene_to_load.instantiate()
	if next_screen == null:
		push_error("Main: failed to instantiate scene.")
		return null

	current_screen = next_screen
	current_screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	current_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	current_screen.modulate = Color(1.0, 1.0, 1.0, 0.0)
	screen_container.add_child(current_screen)

	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(current_screen, "modulate:a", 1.0, 0.18)

	return current_screen


func _apply_shell_theme() -> void:
	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color("#E7EFEA")
	background.add_theme_stylebox_override("panel", bg_style)


func _show_home() -> void:
	var screen = _swap_screen(HOME_SCENE)
	if screen == null:
		return
	screen.start_requested.connect(_on_home_start_requested)


func _show_world_map() -> void:
	var screen = _swap_screen(WORLD_MAP_SCENE)
	if screen == null:
		return
	screen.setup(mission_manager.get_current_mission())
	screen.mission_selected.connect(_on_world_map_mission_selected)


func _show_mission() -> void:
	var screen = _swap_screen(MISSION_SCENE)
	if screen == null:
		return
	screen.setup(mission_manager.get_current_mission())
	screen.read_letter_requested.connect(_on_mission_read_letter_requested)


func _show_letter() -> void:
	var screen = _swap_screen(LETTER_SCENE)
	if screen == null:
		return
	screen.setup(mission_manager.get_current_mission())
	screen.continue_requested.connect(_on_letter_continue_requested)


func _show_quiz() -> void:
	var screen = _swap_screen(QUIZ_SCENE)
	if screen == null:
		return
	screen.setup(mission_manager.get_quiz_questions())
	screen.quiz_completed.connect(_on_quiz_completed)


func _show_culture_game() -> void:
	var screen = _swap_screen(CULTURE_SCENE)
	if screen == null:
		return
	screen.setup(mission_manager.get_culture_items())
	screen.culture_completed.connect(_on_culture_completed)


func _show_writing() -> void:
	var screen = _swap_screen(WRITING_SCENE)
	if screen == null:
		return
	screen.setup(mission_manager.get_current_mission())
	screen.writing_completed.connect(_on_writing_completed)


func _show_result() -> void:
	var screen = _swap_screen(RESULT_SCENE)
	if screen == null:
		return
	screen.setup(mission_manager.get_current_mission(), mission_manager.build_result_data())
	screen.back_to_map_requested.connect(_on_result_back_to_map_requested)


func _on_home_start_requested() -> void:
	_show_world_map()


func _on_world_map_mission_selected(mission_id: String) -> void:
	if mission_manager.select_mission_by_id(mission_id):
		mission_manager.reset_session()
		_show_mission()


func _on_mission_read_letter_requested() -> void:
	_show_letter()


func _on_letter_continue_requested() -> void:
	_show_quiz()


func _on_quiz_completed(user_answers: Array) -> void:
	var quiz_total: int = mission_manager.get_quiz_questions().size()
	var quiz_score: int = mission_manager.calculate_quiz_score(user_answers)
	mission_manager.set_quiz_result(user_answers, quiz_score, quiz_total)
	_show_culture_game()


func _on_culture_completed(score: int, total: int) -> void:
	mission_manager.set_culture_result(score, total)
	_show_writing()


func _on_writing_completed(writing_text: String) -> void:
	mission_manager.set_writing_text(writing_text)
	_show_result()


func _on_result_back_to_map_requested() -> void:
	_show_world_map()