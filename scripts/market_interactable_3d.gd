extends Area3D
class_name MarketInteractable3D

@export var interaction_id: String = "spice_stand"
@export var display_name: String = "Etal"
@export_multiline var interaction_text: String = "Le marche est vivant et parfume."
@export_multiline var repeat_text: String = "Tu observes encore les details de cet etal."
@export var speed_boost_multiplier: float = 1.0
@export var speed_boost_duration: float = 0.0
@export var grants_hint: bool = false

signal dialogue_requested(speaker: String, text: String)
signal speed_boost_requested(multiplier: float, duration: float)
signal hint_requested(interaction_id: String)

var used_once: bool = false
var hover_phase: float = 0.0
var base_y: float = 0.8

@onready var visual: Node3D = $Visual
@onready var base_mesh: MeshInstance3D = $Visual/BaseMesh
@onready var accent_mesh: MeshInstance3D = $Visual/AccentMesh
@onready var label_3d: Label3D = $Visual/Label3D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitorable = true
	monitoring = true
	base_y = visual.position.y
	label_3d.text = display_name
	_apply_style()


func _process(delta: float) -> void:
	hover_phase += delta * 1.6
	visual.position.y = base_y + sin(hover_phase) * 0.03
	accent_mesh.rotation.y += delta * 0.45


func interact(_player: Node) -> void:
	if not used_once:
		dialogue_requested.emit(display_name, interaction_text)
		if speed_boost_multiplier > 1.01 and speed_boost_duration > 0.0:
			speed_boost_requested.emit(speed_boost_multiplier, speed_boost_duration)
		if grants_hint:
			hint_requested.emit(interaction_id)
		used_once = true
		return

	var text: String = repeat_text if not repeat_text.is_empty() else interaction_text
	dialogue_requested.emit(display_name, text)
	if grants_hint:
		hint_requested.emit(interaction_id)


func get_interaction_prompt() -> String:
	return "Interagir avec %s (Espace/E)" % display_name


func _apply_style() -> void:
	var base_material: StandardMaterial3D = StandardMaterial3D.new()
	var accent_material: StandardMaterial3D = StandardMaterial3D.new()

	if interaction_id == "spice_stand":
		base_material.albedo_color = Color("#8B4A2D")
		accent_material.albedo_color = Color("#E39A3B")
		accent_material.emission_enabled = true
		accent_material.emission = Color("#C16C2A")
		accent_material.emission_energy_multiplier = 0.35
	else:
		base_material.albedo_color = Color("#2D4A63")
		accent_material.albedo_color = Color("#D9B25C")
		accent_material.emission_enabled = true
		accent_material.emission = Color("#F2D08A")
		accent_material.emission_energy_multiplier = 0.85

	base_material.roughness = 0.82
	accent_material.roughness = 0.45
	base_mesh.set_surface_override_material(0, base_material)
	accent_mesh.set_surface_override_material(0, accent_material)