extends Area3D
class_name ExitGate3DInteractable

signal exit_requested
signal dialogue_requested(speaker: String, text: String)

var mission_manager: MissionManager
var is_unlocked: bool = false

@onready var gate_mesh: MeshInstance3D = $GateMesh
@onready var status_label: Label3D = $StatusLabel3D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitorable = true
	monitoring = true
	_update_visuals()


func setup(manager: MissionManager) -> void:
	mission_manager = manager
	sync_with_mission()


func sync_with_mission() -> void:
	if mission_manager == null:
		return

	is_unlocked = mission_manager.is_exit_unlocked()
	_update_visuals()


func interact(_player: Node) -> void:
	if mission_manager == null:
		return

	if is_unlocked:
		dialogue_requested.emit("Porte", "La sortie est ouverte. Direction la prochaine escale !")
		exit_requested.emit()
	else:
		var found: int = mission_manager.get_found_fragment_count()
		var total: int = mission_manager.get_total_fragments()
		dialogue_requested.emit("Porte", "Sortie verrouillee. Fragments: %d / %d" % [found, total])


func get_interaction_prompt() -> String:
	if is_unlocked:
		return "Sortir du marche (Espace/E)"
	return "Sortie verrouillee"


func _update_visuals() -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.roughness = 0.7

	if is_unlocked:
		material.albedo_color = Color("#78C08B")
		status_label.text = "SORTIE OUVERTE"
		status_label.modulate = Color("#BAF8C8")
	else:
		material.albedo_color = Color("#B05A5A")
		status_label.text = "SORTIE VERROUILLEE"
		status_label.modulate = Color("#FFD4D4")

	gate_mesh.set_surface_override_material(0, material)