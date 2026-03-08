extends Node
class_name MissionManager

const MISSIONS_FILE_PATH: String = "res://data/missions.json"

var missions: Array = []
var current_mission: Dictionary = {}

var session_state: Dictionary = {
	"quiz_answers": [],
	"quiz_score": 0,
	"quiz_total": 0,
	"culture_score": 0,
	"culture_total": 0,
	"writing_text": ""
}

signal missions_loaded(count: int)
signal mission_selected(mission_id: String)


func load_missions() -> bool:
	missions.clear()
	current_mission.clear()
	reset_session()

	if not FileAccess.file_exists(MISSIONS_FILE_PATH):
		push_error("MissionManager: missions.json not found at %s" % MISSIONS_FILE_PATH)
		return false

	var file: FileAccess = FileAccess.open(MISSIONS_FILE_PATH, FileAccess.READ)
	if file == null:
		push_error("MissionManager: unable to open missions file.")
		return false

	var json_text: String = file.get_as_text()
	file.close()

	var json: JSON = JSON.new()
	var parse_result: int = json.parse(json_text)
	if parse_result != OK:
		push_error("MissionManager: JSON parse error on line %d (%s)." % [json.get_error_line(), json.get_error_message()])
		return false

	if typeof(json.data) != TYPE_DICTIONARY:
		push_error("MissionManager: root JSON value must be an object.")
		return false

	var root: Dictionary = json.data
	if not root.has("missions") or typeof(root["missions"]) != TYPE_ARRAY:
		push_error("MissionManager: 'missions' must be an array.")
		return false

	for raw_mission in root["missions"]:
		if _is_valid_mission(raw_mission):
			missions.append(raw_mission)
		else:
			push_warning("MissionManager: skipped invalid mission entry.")

	if missions.is_empty():
		push_error("MissionManager: no valid mission found in JSON.")
		return false

	current_mission = missions[0]
	missions_loaded.emit(missions.size())
	mission_selected.emit(get_current_mission_id())
	return true


func _is_valid_mission(mission_data: Variant) -> bool:
	if typeof(mission_data) != TYPE_DICTIONARY:
		return false

	var required_fields: Array = [
		"id",
		"country",
		"title",
		"letter_title",
		"letter_body",
		"quiz_questions",
		"culture_items",
		"badge_name"
	]

	for field_name in required_fields:
		if not mission_data.has(field_name):
			push_warning("MissionManager: missing field '%s'." % field_name)
			return false

	if typeof(mission_data["quiz_questions"]) != TYPE_ARRAY:
		return false

	if typeof(mission_data["culture_items"]) != TYPE_ARRAY:
		return false

	return true


func get_all_missions() -> Array:
	return missions


func select_mission_by_index(index: int) -> bool:
	if index < 0 or index >= missions.size():
		return false

	current_mission = missions[index]
	mission_selected.emit(get_current_mission_id())
	return true


func select_mission_by_id(mission_id: String) -> bool:
	for mission in missions:
		if str(mission.get("id", "")) == mission_id:
			current_mission = mission
			mission_selected.emit(mission_id)
			return true
	return false


func get_current_mission() -> Dictionary:
	return current_mission


func get_current_mission_id() -> String:
	return str(current_mission.get("id", ""))


func get_quiz_questions() -> Array:
	if current_mission.is_empty():
		return []

	var quiz_questions: Variant = current_mission.get("quiz_questions", [])
	if typeof(quiz_questions) == TYPE_ARRAY:
		return quiz_questions
	return []


func get_culture_items() -> Array:
	if current_mission.is_empty():
		return []

	var culture_items: Variant = current_mission.get("culture_items", [])
	if typeof(culture_items) == TYPE_ARRAY:
		return culture_items
	return []


func calculate_quiz_score(user_answers: Array) -> int:
	var questions: Array = get_quiz_questions()
	var score: int = 0

	for index in range(mini(questions.size(), user_answers.size())):
		var question: Dictionary = questions[index]
		var expected_index: int = int(question.get("correct_index", -1))
		var selected_index: int = int(user_answers[index])
		if selected_index == expected_index:
			score += 1

	return score


func reset_session() -> void:
	session_state = {
		"quiz_answers": [],
		"quiz_score": 0,
		"quiz_total": 0,
		"culture_score": 0,
		"culture_total": 0,
		"writing_text": ""
	}


func set_quiz_result(answers: Array, score: int, total: int) -> void:
	session_state["quiz_answers"] = answers.duplicate()
	session_state["quiz_score"] = maxi(score, 0)
	session_state["quiz_total"] = maxi(total, 0)


func set_culture_result(score: int, total: int) -> void:
	session_state["culture_score"] = maxi(score, 0)
	session_state["culture_total"] = maxi(total, 0)


func set_writing_text(text: String) -> void:
	session_state["writing_text"] = text.strip_edges()


func get_session_state() -> Dictionary:
	return session_state


func build_result_data() -> Dictionary:
	var quiz_score: int = int(session_state.get("quiz_score", 0))
	var quiz_total: int = int(session_state.get("quiz_total", 0))
	var culture_score: int = int(session_state.get("culture_score", 0))
	var culture_total: int = int(session_state.get("culture_total", 0))

	var quiz_ratio: float = 0.0 if quiz_total == 0 else float(quiz_score) / float(quiz_total)
	var culture_ratio: float = 0.0 if culture_total == 0 else float(culture_score) / float(culture_total)
	var combined_ratio: float = (quiz_ratio + culture_ratio) * 0.5
	var progression_level: int = clampi(1 + int(round(combined_ratio * 4.0)), 1, 5)
	var badge_name: String = str(current_mission.get("badge_name", "Explorateur"))
	var writing_text: String = str(session_state.get("writing_text", ""))

	return {
		"quiz_score": quiz_score,
		"quiz_total": quiz_total,
		"culture_score": culture_score,
		"culture_total": culture_total,
		"badge_name": badge_name,
		"progression_level": progression_level,
		"writing_text": writing_text
	}