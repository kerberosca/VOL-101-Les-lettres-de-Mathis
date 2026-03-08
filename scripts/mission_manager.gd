extends Node
class_name MissionManager

const DEFAULT_MISSION_PATH: String = "res://data/mission_maroc.json"

var mission_data: Dictionary = {}
var collected_fragments: Dictionary = {}
var unlocked_skills: Dictionary = {}
var flags: Dictionary = {}
var mission_finished: bool = false

signal mission_loaded
signal state_changed(state: Dictionary)
signal fragment_collected(fragment_id: String, found_count: int, total_count: int)
signal skill_unlocked(skill_name: String)
signal mission_completed


func load_mission(path: String = DEFAULT_MISSION_PATH) -> bool:
	if not FileAccess.file_exists(path):
		push_error("MissionManager: mission file not found: %s" % path)
		return false

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("MissionManager: cannot open mission file.")
		return false

	var json_text: String = file.get_as_text()
	file.close()

	var json: JSON = JSON.new()
	var parse_result: int = json.parse(json_text)
	if parse_result != OK:
		push_error("MissionManager: JSON parse error line %d (%s)." % [json.get_error_line(), json.get_error_message()])
		return false

	if typeof(json.data) != TYPE_DICTIONARY:
		push_error("MissionManager: mission root must be a dictionary.")
		return false

	mission_data = json.data
	if not _has_required_fields(mission_data):
		push_error("MissionManager: mission JSON missing required fields.")
		return false

	reset_progress()
	mission_loaded.emit()
	return true


func _has_required_fields(data: Dictionary) -> bool:
	var required_fields: Array = [
		"mission_id",
		"title",
		"objective",
		"npc_dialogues",
		"fragment_texts",
		"unlock_skill_name",
		"completion_message"
	]

	for field_name in required_fields:
		if not data.has(field_name):
			push_warning("MissionManager: missing field '%s'." % str(field_name))
			return false

	return true


func reset_progress() -> void:
	collected_fragments.clear()
	unlocked_skills.clear()
	flags.clear()
	flags["fragment_2_available"] = false
	mission_finished = false
	_emit_state_changed()


func get_mission_id() -> String:
	return str(mission_data.get("mission_id", ""))


func get_title() -> String:
	return str(mission_data.get("title", "Mission"))


func get_objective() -> String:
	return str(mission_data.get("objective", ""))


func get_unlock_skill_name() -> String:
	return str(mission_data.get("unlock_skill_name", "Oeil d'explorateur"))


func get_completion_message() -> String:
	return str(mission_data.get("completion_message", "Mission reussie."))


func get_total_fragments() -> int:
	var fragment_texts: Dictionary = _get_fragment_texts_dict()
	return fragment_texts.size()


func get_found_fragment_count() -> int:
	return collected_fragments.size()


func is_fragment_collected(fragment_id: String) -> bool:
	return collected_fragments.has(fragment_id)


func has_fragment_id(fragment_id: String) -> bool:
	var fragment_texts: Dictionary = _get_fragment_texts_dict()
	return fragment_texts.has(fragment_id)


func collect_fragment(fragment_id: String) -> bool:
	if mission_finished:
		return false

	if fragment_id.is_empty():
		return false

	if not has_fragment_id(fragment_id):
		push_warning("MissionManager: unknown fragment id '%s'." % fragment_id)
		return false

	if collected_fragments.has(fragment_id):
		return false

	collected_fragments[fragment_id] = true

	var found_count: int = get_found_fragment_count()
	var total_count: int = get_total_fragments()
	fragment_collected.emit(fragment_id, found_count, total_count)
	_emit_state_changed()
	return true


func get_fragment_text(fragment_id: String) -> String:
	var fragment_texts: Dictionary = _get_fragment_texts_dict()
	return str(fragment_texts.get(fragment_id, ""))


func _get_fragment_texts_dict() -> Dictionary:
	var value: Variant = mission_data.get("fragment_texts", {})
	if typeof(value) == TYPE_DICTIONARY:
		return value
	return {}


func unlock_skill(skill_name: String) -> bool:
	if skill_name.is_empty():
		return false

	if unlocked_skills.has(skill_name):
		return false

	unlocked_skills[skill_name] = true
	skill_unlocked.emit(skill_name)
	_emit_state_changed()
	return true


func is_skill_unlocked(skill_name: String) -> bool:
	if skill_name.is_empty():
		return false
	return unlocked_skills.has(skill_name)


func set_flag(flag_name: String, value: Variant) -> void:
	flags[flag_name] = value
	_emit_state_changed()


func get_flag(flag_name: String, default_value: Variant = false) -> Variant:
	return flags.get(flag_name, default_value)


func is_exit_unlocked() -> bool:
	var total: int = get_total_fragments()
	if total <= 0:
		return false
	return get_found_fragment_count() >= total


func complete_mission() -> void:
	if mission_finished:
		return

	mission_finished = true
	mission_completed.emit()
	_emit_state_changed()


func is_mission_completed() -> bool:
	return mission_finished


func get_dialogue(npc_id: String, line_key: String, fallback: String = "") -> String:
	var npc_dialogues_value: Variant = mission_data.get("npc_dialogues", {})
	if typeof(npc_dialogues_value) != TYPE_DICTIONARY:
		return fallback

	var npc_dialogues: Dictionary = npc_dialogues_value
	if not npc_dialogues.has(npc_id):
		return fallback

	var npc_lines_value: Variant = npc_dialogues.get(npc_id, {})
	if typeof(npc_lines_value) != TYPE_DICTIONARY:
		return fallback

	var npc_lines: Dictionary = npc_lines_value
	return str(npc_lines.get(line_key, fallback))


func get_state() -> Dictionary:
	var skill_name: String = get_unlock_skill_name()
	return {
		"title": get_title(),
		"objective": get_objective(),
		"fragments_found": get_found_fragment_count(),
		"fragments_total": get_total_fragments(),
		"skill_name": skill_name,
		"skill_unlocked": is_skill_unlocked(skill_name),
		"exit_unlocked": is_exit_unlocked(),
		"mission_completed": mission_finished
	}


func _emit_state_changed() -> void:
	state_changed.emit(get_state())