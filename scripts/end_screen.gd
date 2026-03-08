extends Control
class_name EndScreenUI

signal restart_requested

@onready var title_label: Label = $CenterContainer/Panel/Margin/VBox/TitleLabel
@onready var message_label: Label = $CenterContainer/Panel/Margin/VBox/MessageLabel
@onready var progress_label: Label = $CenterContainer/Panel/Margin/VBox/ProgressLabel
@onready var restart_button: Button = $CenterContainer/Panel/Margin/VBox/RestartButton


func _ready() -> void:
	restart_button.pressed.connect(_on_restart_button_pressed)


func setup(mission_title: String, completion_message: String, found_fragments: int, total_fragments: int) -> void:
	title_label.text = "Mission reussie"
	message_label.text = "%s\n%s" % [mission_title, completion_message]
	progress_label.text = "Fragments recuperes: %d / %d" % [found_fragments, total_fragments]
	restart_button.grab_focus()


func _on_restart_button_pressed() -> void:
	restart_requested.emit()
