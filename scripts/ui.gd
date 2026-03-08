extends CanvasLayer
class_name MissionUI

var skill_name: String = "Oeil d'explorateur"

@onready var mission_title_label: Label = $TopMargin/HUDPanel/HUDVBox/MissionTitleLabel
@onready var objective_label: Label = $TopMargin/HUDPanel/HUDVBox/ObjectiveLabel
@onready var fragments_label: Label = $TopMargin/HUDPanel/HUDVBox/FragmentsLabel
@onready var skill_label: Label = $TopMargin/HUDPanel/HUDVBox/SkillLabel
@onready var mission_status_label: Label = $TopMargin/HUDPanel/HUDVBox/MissionStatusLabel

@onready var dialogue_panel: Panel = $BottomMargin/DialoguePanel
@onready var dialogue_speaker_label: Label = $BottomMargin/DialoguePanel/DialogueVBox/DialogueSpeakerLabel
@onready var dialogue_text_label: Label = $BottomMargin/DialoguePanel/DialogueVBox/DialogueTextLabel
@onready var interaction_hint_label: Label = $InteractionHintLabel
@onready var dialogue_timer: Timer = $DialogueTimer


func _ready() -> void:
	dialogue_timer.timeout.connect(_on_dialogue_timer_timeout)
	set_interaction_hint("")
	dialogue_panel.visible = false


func setup_mission(title: String, objective: String, unlocked_skill_name: String) -> void:
	skill_name = unlocked_skill_name
	mission_title_label.text = title
	objective_label.text = objective
	mission_status_label.text = "Mission active: explore le marche."


func apply_state(state: Dictionary) -> void:
	var fragments_found: int = int(state.get("fragments_found", 0))
	var fragments_total: int = int(state.get("fragments_total", 3))
	var skill_unlocked: bool = bool(state.get("skill_unlocked", false))
	var exit_unlocked: bool = bool(state.get("exit_unlocked", false))
	var mission_completed: bool = bool(state.get("mission_completed", false))

	fragments_label.text = "Fragments: %d / %d" % [fragments_found, fragments_total]
	skill_label.text = "Competence %s: %s" % [
		skill_name,
		"DEBLOQUEE" if skill_unlocked else "VERROUILLEE"
	]

	if mission_completed:
		mission_status_label.text = "Mission reussie !"
	elif exit_unlocked:
		mission_status_label.text = "Sortie ouverte: dirige-toi vers la porte."
	else:
		mission_status_label.text = "Continue a chercher les fragments de la lettre."


func show_dialogue(speaker: String, text: String) -> void:
	dialogue_panel.visible = true
	dialogue_speaker_label.text = speaker
	dialogue_text_label.text = text
	dialogue_timer.start()


func show_system_message(text: String) -> void:
	show_dialogue("Systeme", text)


func set_interaction_hint(text: String) -> void:
	interaction_hint_label.text = text
	interaction_hint_label.visible = not text.is_empty()


func _on_dialogue_timer_timeout() -> void:
	dialogue_panel.visible = false