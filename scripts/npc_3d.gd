extends Area3D
class_name NPC3DInteractable

@export var npc_id: String = "npc_1"
@export var npc_name: String = "PNJ"
@export var enable_life_motion: bool = true
@export var patrol_radius: float = 0.75
@export var patrol_speed: float = 0.8

signal dialogue_requested(speaker: String, text: String)
signal skill_unlock_requested(skill_name: String)
signal fragment_reward_requested(fragment_id: String)

var mission_manager: MissionManager
var has_spoken_once: bool = false
var base_position: Vector3 = Vector3.ZERO
var move_phase: float = 0.0

@onready var name_label: Label3D = $Visual/NameLabel3D
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var visual_root: Node3D = $Visual


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitorable = true
	monitoring = true
	name_label.text = npc_name
	base_position = global_position
	move_phase = randf() * TAU
	_apply_style()


func _process(delta: float) -> void:
	if not enable_life_motion:
		return

	move_phase += delta * patrol_speed
	var offset: Vector3 = Vector3(cos(move_phase), 0.0, sin(move_phase * 0.72)) * patrol_radius
	var target_position: Vector3 = base_position + offset
	global_position = global_position.lerp(target_position, min(1.0, delta * 2.4))

	var direction: Vector3 = target_position - global_position
	if direction.length() > 0.03:
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(direction.x, direction.z), min(1.0, delta * 4.0))


func setup(manager: MissionManager) -> void:
	mission_manager = manager


func interact(_player: Node) -> void:
	if mission_manager == null:
		return

	if npc_id == "npc_1":
		_interact_npc_1()
	elif npc_id == "npc_2":
		_interact_npc_2()
	else:
		dialogue_requested.emit(npc_name, "Bonjour, jeune explorateur.")


func get_interaction_prompt() -> String:
	return "Parler a %s (Espace/E)" % npc_name


func _interact_npc_1() -> void:
	if not has_spoken_once:
		has_spoken_once = true
		var intro_line: String = mission_manager.get_dialogue(
			"npc_1",
			"intro",
			"Le vent du marche a disperse la lettre de Mathis. Cherche bien autour des etals."
		)
		dialogue_requested.emit(npc_name, intro_line)
		return

	if mission_manager.is_fragment_collected("fragment_1"):
		var after_line: String = mission_manager.get_dialogue(
			"npc_1",
			"after_fragment",
			"Bravo ! Tu as retrouve un premier fragment. Continue ton exploration."
		)
		dialogue_requested.emit(npc_name, after_line)
	else:
		var reminder_line: String = mission_manager.get_dialogue(
			"npc_1",
			"reminder",
			"Indice: regarde pres des paniers d'epices au centre du marche."
		)
		dialogue_requested.emit(npc_name, reminder_line)


func _interact_npc_2() -> void:
	var skill_name: String = mission_manager.get_unlock_skill_name()

	if not mission_manager.is_fragment_collected("fragment_1"):
		var intro_line: String = mission_manager.get_dialogue(
			"npc_2",
			"intro",
			"Retrouve d'abord un fragment visible, puis reviens me voir pour l'epreuve."
		)
		dialogue_requested.emit(npc_name, intro_line)
		return

	if not mission_manager.is_skill_unlocked(skill_name):
		var question_line: String = mission_manager.get_dialogue(
			"npc_2",
			"question",
			"Question: quel objet du marche sent tres bon ? Reponse: les epices. Bien joue !"
		)
		dialogue_requested.emit(npc_name, question_line)
		skill_unlock_requested.emit(skill_name)
		fragment_reward_requested.emit("fragment_2")
		return

	if mission_manager.is_fragment_collected("fragment_2"):
		var after_skill_line: String = mission_manager.get_dialogue(
			"npc_2",
			"after_skill",
			"Ton Oeil d'explorateur est actif. Le dernier fragment cache est maintenant revelable."
		)
		dialogue_requested.emit(npc_name, after_skill_line)
	else:
		var reward_line: String = mission_manager.get_dialogue(
			"npc_2",
			"reward",
			"Je t'ai donne acces au deuxieme fragment, il est juste a cote de moi."
		)
		dialogue_requested.emit(npc_name, reward_line)


func _apply_style() -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	if npc_id == "npc_2":
		material.albedo_color = Color("#7BB8C9")
	else:
		material.albedo_color = Color("#C68E5F")
	material.roughness = 0.8
	body_mesh.set_surface_override_material(0, material)