extends Area3D
class_name LetterFragment3D

@export var fragment_id: String = "fragment_1"
@export var starts_visible: bool = true
@export var requires_skill: bool = false
@export var locked_until_npc: bool = false

signal collected(fragment_id: String, fragment_text: String)
signal dialogue_requested(speaker: String, text: String)

var mission_manager: MissionManager
var base_visual_y: float = 0.6
var float_phase: float = 0.0

@onready var visual: Node3D = $Visual
@onready var gem_mesh: MeshInstance3D = $Visual/Gem
@onready var label_3d: Label3D = $Visual/Label3D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitorable = true
	monitoring = true
	base_visual_y = visual.position.y
	_apply_style()
	_update_label()


func _process(delta: float) -> void:
	if not visible:
		return

	float_phase += delta * 2.4
	visual.rotation.y += delta * 1.8
	visual.position.y = base_visual_y + sin(float_phase) * 0.12


func setup(manager: MissionManager) -> void:
	mission_manager = manager
	sync_with_mission()


func sync_with_mission() -> void:
	if mission_manager == null:
		return

	if mission_manager.is_fragment_collected(fragment_id):
		_set_available(false)
		return

	var available: bool = starts_visible

	if locked_until_npc:
		available = bool(mission_manager.get_flag("fragment_2_available", false))

	if requires_skill:
		var skill_name: String = mission_manager.get_unlock_skill_name()
		available = available and mission_manager.is_skill_unlocked(skill_name)

	_set_available(available)


func interact(_player: Node) -> void:
	if mission_manager == null:
		return

	if not visible:
		return

	if mission_manager.collect_fragment(fragment_id):
		var text: String = mission_manager.get_fragment_text(fragment_id)
		collected.emit(fragment_id, text)
		dialogue_requested.emit("Mathis", "Fragment trouve: %s" % text)
		_set_available(false)


func get_interaction_prompt() -> String:
	if not visible:
		return ""
	return "Ramasser un fragment (Espace/E)"


func _set_available(value: bool) -> void:
	visible = value
	monitoring = value
	monitorable = value


func _update_label() -> void:
	label_3d.text = fragment_id.replace("fragment_", "F")


func _apply_style() -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color("#F6B74B")
	material.emission_enabled = true
	material.emission = Color("#ECA93A")
	material.emission_energy_multiplier = 0.8
	material.roughness = 0.2
	gem_mesh.set_surface_override_material(0, material)