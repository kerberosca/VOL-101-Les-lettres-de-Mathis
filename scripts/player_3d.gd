extends CharacterBody3D
class_name Player3DController

const RUN_SPEED: float = 8.0
const ACCELERATION: float = 20.0
const DRAG: float = 26.0

signal interaction_hint_changed(hint_text: String)

var controls_enabled: bool = true
var nearby_interactables: Array[Node3D] = []
var last_hint_text: String = ""
var run_cycle: float = 0.0
var torso_base_y: float = 1.05
var head_base_y: float = 2.03
var speed_multiplier: float = 1.0
var speed_boost_timer: float = 0.0

@onready var visual_rig: Node3D = $VisualRig
@onready var torso: Node3D = $VisualRig/Torso
@onready var head: Node3D = $VisualRig/Head
@onready var left_arm_pivot: Node3D = $VisualRig/LeftArmPivot
@onready var right_arm_pivot: Node3D = $VisualRig/RightArmPivot
@onready var left_leg_pivot: Node3D = $VisualRig/LeftLegPivot
@onready var right_leg_pivot: Node3D = $VisualRig/RightLegPivot
@onready var interaction_area: Area3D = $InteractionArea


func _ready() -> void:
	interaction_area.area_entered.connect(_on_interaction_area_entered)
	interaction_area.area_exited.connect(_on_interaction_area_exited)
	torso_base_y = torso.position.y
	head_base_y = head.position.y
	_emit_hint_if_changed("")


func _process(delta: float) -> void:
	if speed_boost_timer > 0.0:
		speed_boost_timer -= delta
		if speed_boost_timer <= 0.0:
			speed_boost_timer = 0.0
			speed_multiplier = 1.0


func _physics_process(delta: float) -> void:
	if not controls_enabled:
		velocity.x = move_toward(velocity.x, 0.0, DRAG * delta)
		velocity.z = move_toward(velocity.z, 0.0, DRAG * delta)
		velocity.y = -0.1
		move_and_slide()
		_update_run_pose(delta, Vector3.ZERO, RUN_SPEED * max(1.0, speed_multiplier))
		_update_interaction_hint()
		return

	var input_vector: Vector2 = _read_move_input()
	var target_speed: float = RUN_SPEED * speed_multiplier
	var target_velocity: Vector3 = Vector3(input_vector.x, 0.0, input_vector.y) * target_speed
	var horizontal_velocity: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var accel: float = ACCELERATION if input_vector.length() > 0.01 else DRAG
	horizontal_velocity = horizontal_velocity.move_toward(target_velocity, accel * delta)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z
	velocity.y = -0.1
	move_and_slide()

	_update_run_pose(delta, horizontal_velocity, target_speed)
	_update_interaction_hint()


func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return

	if event.is_action_pressed("ui_accept"):
		_try_interact()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey:
		var key_event: InputEventKey = event
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_E:
			_try_interact()
			get_viewport().set_input_as_handled()


func set_controls_enabled(value: bool) -> void:
	controls_enabled = value
	if not controls_enabled:
		velocity = Vector3.ZERO


func apply_speed_boost(multiplier: float, duration: float) -> void:
	if multiplier <= 1.0 or duration <= 0.0:
		return

	speed_multiplier = max(speed_multiplier, multiplier)
	speed_boost_timer = max(speed_boost_timer, duration)


func _read_move_input() -> Vector2:
	var arrow_vector: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	var wasd_x: int = int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	var wasd_y: int = int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	var wasd_vector: Vector2 = Vector2(float(wasd_x), float(wasd_y))

	var combined: Vector2 = arrow_vector
	if wasd_vector.length() > combined.length():
		combined = wasd_vector

	if combined.length() > 1.0:
		combined = combined.normalized()

	return combined


func _update_run_pose(delta: float, horizontal_velocity: Vector3, max_speed: float) -> void:
	var speed_ratio: float = clamp(horizontal_velocity.length() / max(0.01, max_speed), 0.0, 1.0)

	if speed_ratio > 0.05:
		run_cycle += delta * (8.0 + 7.0 * speed_ratio)
		var facing: Vector3 = horizontal_velocity.normalized()
		var target_yaw: float = atan2(facing.x, facing.z)
		visual_rig.rotation.y = lerp_angle(visual_rig.rotation.y, target_yaw, min(1.0, delta * 12.0))
	else:
		run_cycle = lerpf(run_cycle, 0.0, delta * 6.0)

	var stride: float = sin(run_cycle) * speed_ratio
	left_leg_pivot.rotation.x = stride * 0.9
	right_leg_pivot.rotation.x = -stride * 0.9
	left_arm_pivot.rotation.x = -stride * 0.7
	right_arm_pivot.rotation.x = stride * 0.7

	torso.rotation.z = sin(run_cycle * 0.5) * 0.06 * speed_ratio
	torso.position.y = torso_base_y + abs(sin(run_cycle)) * 0.08 * speed_ratio
	head.position.y = head_base_y + abs(sin(run_cycle)) * 0.03 * speed_ratio


func _on_interaction_area_entered(area: Area3D) -> void:
	var interactable: Node3D = _resolve_interactable(area)
	if interactable == null:
		return

	if nearby_interactables.has(interactable):
		return

	nearby_interactables.append(interactable)
	_update_interaction_hint()


func _on_interaction_area_exited(area: Area3D) -> void:
	var interactable: Node3D = _resolve_interactable(area)
	if interactable == null:
		return

	nearby_interactables.erase(interactable)
	_update_interaction_hint()


func _resolve_interactable(area: Area3D) -> Node3D:
	if area == null:
		return null

	if area != self and area.has_method("interact"):
		return area

	var parent_node: Node = area.get_parent()
	if parent_node != null and parent_node is Node3D and parent_node.has_method("interact"):
		return parent_node as Node3D

	return null


func _try_interact() -> void:
	var target: Node3D = _get_best_interactable()
	if target == null:
		_emit_hint_if_changed("")
		return

	target.call("interact", self)
	_update_interaction_hint()


func _get_best_interactable() -> Node3D:
	var best_target: Node3D = null
	var best_distance: float = INF

	for interactable in nearby_interactables:
		if interactable == null or not is_instance_valid(interactable):
			continue

		if not interactable.visible:
			continue

		var distance: float = global_position.distance_to(interactable.global_position)
		if distance < best_distance:
			best_distance = distance
			best_target = interactable

	return best_target


func _update_interaction_hint() -> void:
	var best_target: Node3D = _get_best_interactable()
	if best_target == null:
		_emit_hint_if_changed("")
		return

	var prompt_text: String = "Interagir (Espace/E)"
	if best_target.has_method("get_interaction_prompt"):
		prompt_text = str(best_target.call("get_interaction_prompt"))

	if prompt_text.is_empty():
		prompt_text = "Interagir (Espace/E)"

	_emit_hint_if_changed(prompt_text)


func _emit_hint_if_changed(text: String) -> void:
	if text == last_hint_text:
		return
	last_hint_text = text
	interaction_hint_changed.emit(text)