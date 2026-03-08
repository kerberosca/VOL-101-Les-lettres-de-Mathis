extends Node

const LEVEL_SCENE: PackedScene = preload("res://scenes/Level_Maroc_3D.tscn")
const UI_SCENE: PackedScene = preload("res://scenes/UI.tscn")
const END_SCREEN_SCENE: PackedScene = preload("res://scenes/EndScreen.tscn")
const MISSION_PATH: String = "res://data/mission_maroc.json"

@onready var level_container: Node = $LevelContainer
@onready var ui_container: Node = $UIContainer
@onready var overlay_container: Node = $OverlayContainer

var mission_manager: MissionManager
var level_root: Node3D
var player: Player3DController
var ui: MissionUI
var end_screen: EndScreenUI
var fragment_nodes: Array[LetterFragment3D] = []
var exit_gate: ExitGate3DInteractable


func _ready() -> void:
	mission_manager = MissionManager.new()
	add_child(mission_manager)

	if not mission_manager.load_mission(MISSION_PATH):
		push_error("Main3D: impossible de charger la mission du Maroc.")
		return

	_connect_mission_signals()
	_spawn_level()
	_spawn_ui()
	_spawn_end_screen()
	_bind_level_entities()
	_refresh_world()
	_refresh_ui()
	_show_intro_message()


func _connect_mission_signals() -> void:
	mission_manager.state_changed.connect(_on_mission_state_changed)
	mission_manager.skill_unlocked.connect(_on_skill_unlocked)
	mission_manager.fragment_collected.connect(_on_fragment_collected)
	mission_manager.mission_completed.connect(_on_mission_completed)


func _spawn_level() -> void:
	var level_instance: Node = LEVEL_SCENE.instantiate()
	if level_instance == null:
		push_error("Main3D: echec d'instanciation de Level_Maroc_3D.")
		return

	level_root = level_instance as Node3D
	if level_root == null:
		push_error("Main3D: la scene Level_Maroc_3D doit etre de type Node3D.")
		return

	level_container.add_child(level_root)


func _spawn_ui() -> void:
	var ui_instance: Node = UI_SCENE.instantiate()
	if ui_instance == null:
		push_error("Main3D: echec d'instanciation de UI.")
		return

	ui = ui_instance as MissionUI
	if ui == null:
		push_error("Main3D: la scene UI doit contenir le script MissionUI.")
		return

	ui_container.add_child(ui)
	ui.setup_mission(
		mission_manager.get_title(),
		mission_manager.get_objective(),
		mission_manager.get_unlock_skill_name()
	)


func _spawn_end_screen() -> void:
	var end_instance: Node = END_SCREEN_SCENE.instantiate()
	if end_instance == null:
		push_error("Main3D: echec d'instanciation de EndScreen.")
		return

	end_screen = end_instance as EndScreenUI
	if end_screen == null:
		push_error("Main3D: la scene EndScreen doit contenir le script EndScreenUI.")
		return

	overlay_container.add_child(end_screen)
	end_screen.visible = false
	end_screen.restart_requested.connect(_on_restart_requested)


func _bind_level_entities() -> void:
	if level_root == null:
		return

	player = level_root.get_node_or_null("Player3D") as Player3DController
	if player != null:
		player.interaction_hint_changed.connect(_on_interaction_hint_changed)

	fragment_nodes.clear()
	exit_gate = null

	for child_node in level_root.get_children():
		if child_node is LetterFragment3D:
			var fragment: LetterFragment3D = child_node
			fragment.setup(mission_manager)
			fragment.dialogue_requested.connect(_on_dialogue_requested)
			fragment_nodes.append(fragment)
			continue

		if child_node is NPC3DInteractable:
			var npc: NPC3DInteractable = child_node
			npc.setup(mission_manager)
			npc.dialogue_requested.connect(_on_dialogue_requested)
			npc.skill_unlock_requested.connect(_on_npc_skill_unlock_requested)
			npc.fragment_reward_requested.connect(_on_npc_fragment_reward_requested)
			continue

		if child_node is ExitGate3DInteractable:
			var gate: ExitGate3DInteractable = child_node
			exit_gate = gate
			exit_gate.setup(mission_manager)
			exit_gate.dialogue_requested.connect(_on_dialogue_requested)
			exit_gate.exit_requested.connect(_on_exit_requested)
			continue

		if child_node is MarketInteractable3D:
			var market_object: MarketInteractable3D = child_node
			market_object.dialogue_requested.connect(_on_dialogue_requested)
			market_object.speed_boost_requested.connect(_on_market_speed_boost_requested)
			market_object.hint_requested.connect(_on_market_hint_requested)


func _refresh_world() -> void:
	for fragment in fragment_nodes:
		if fragment != null and is_instance_valid(fragment):
			fragment.sync_with_mission()

	if exit_gate != null and is_instance_valid(exit_gate):
		exit_gate.sync_with_mission()


func _refresh_ui() -> void:
	if ui == null:
		return
	ui.apply_state(mission_manager.get_state())


func _show_intro_message() -> void:
	if ui == null:
		return
	ui.show_system_message(mission_manager.get_objective())


func _on_dialogue_requested(speaker: String, text: String) -> void:
	if ui == null:
		return
	ui.show_dialogue(speaker, text)


func _on_interaction_hint_changed(hint_text: String) -> void:
	if ui == null:
		return
	ui.set_interaction_hint(hint_text)


func _on_npc_skill_unlock_requested(skill_name: String) -> void:
	var did_unlock: bool = mission_manager.unlock_skill(skill_name)
	if did_unlock and ui != null:
		ui.show_system_message("Competence debloquee: %s" % skill_name)


func _on_npc_fragment_reward_requested(fragment_id: String) -> void:
	if fragment_id == "fragment_2" and not bool(mission_manager.get_flag("fragment_2_available", false)):
		mission_manager.set_flag("fragment_2_available", true)
		if ui != null:
			ui.show_system_message("Nouveau fragment accessible pres de Youssef.")


func _on_market_speed_boost_requested(multiplier: float, duration: float) -> void:
	if player == null:
		return

	player.apply_speed_boost(multiplier, duration)
	if ui != null:
		ui.show_system_message("Mathis se sent energise: vitesse +%d%% pendant %d s." % [int((multiplier - 1.0) * 100.0), int(duration)])


func _on_market_hint_requested(_interaction_id: String) -> void:
	if player == null or ui == null:
		return

	var hint_text: String = _build_fragment_hint_text()
	ui.show_system_message(hint_text)


func _build_fragment_hint_text() -> String:
	var nearest_fragment: LetterFragment3D = null
	var nearest_distance: float = INF

	for fragment in fragment_nodes:
		if fragment == null or not is_instance_valid(fragment):
			continue
		if mission_manager.is_fragment_collected(fragment.fragment_id):
			continue

		var distance: float = player.global_position.distance_to(fragment.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_fragment = fragment

	if nearest_fragment == null:
		return "Tous les fragments connus sont deja recuperes."

	var delta: Vector3 = nearest_fragment.global_position - player.global_position
	var direction: String = _direction_from_delta(delta)
	return "Indice: un fragment se trouve vers le %s du marche." % direction


func _direction_from_delta(delta: Vector3) -> String:
	var vertical: String = ""
	var horizontal: String = ""

	if delta.z < -2.0:
		vertical = "nord"
	elif delta.z > 2.0:
		vertical = "sud"

	if delta.x > 2.0:
		horizontal = "est"
	elif delta.x < -2.0:
		horizontal = "ouest"

	if vertical.is_empty() and horizontal.is_empty():
		return "centre"
	if vertical.is_empty():
		return horizontal
	if horizontal.is_empty():
		return vertical
	return "%s-%s" % [vertical, horizontal]


func _on_fragment_collected(fragment_id: String, found_count: int, total_count: int) -> void:
	if ui != null:
		ui.show_system_message("Fragment %s recupere (%d/%d)." % [fragment_id, found_count, total_count])


func _on_skill_unlocked(_skill_name: String) -> void:
	_refresh_world()


func _on_mission_state_changed(_state: Dictionary) -> void:
	_refresh_world()
	_refresh_ui()


func _on_exit_requested() -> void:
	if not mission_manager.is_exit_unlocked():
		return

	if mission_manager.is_mission_completed():
		_show_end_screen()
		return

	mission_manager.complete_mission()


func _on_mission_completed() -> void:
	_show_end_screen()


func _show_end_screen() -> void:
	if end_screen == null:
		return

	if player != null:
		player.set_controls_enabled(false)

	if ui != null:
		ui.set_interaction_hint("")

	end_screen.visible = true
	end_screen.setup(
		mission_manager.get_title(),
		mission_manager.get_completion_message(),
		mission_manager.get_found_fragment_count(),
		mission_manager.get_total_fragments()
	)


func _on_restart_requested() -> void:
	get_tree().reload_current_scene()