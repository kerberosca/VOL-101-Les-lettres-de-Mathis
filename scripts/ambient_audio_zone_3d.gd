extends Area3D
class_name AmbientAudioZone3D

@export var zone_name: String = "Marche"
@export_enum("crowd", "wind", "chimes") var ambience_type: String = "crowd"
@export var base_volume_db: float = -18.0
@export var tone_gain: float = 0.32

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var phase_a: float = 0.0
var phase_b: float = 0.0
var phase_c: float = 0.0
var listener_count: int = 0

@onready var player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var label_3d: Label3D = $Label3D


func _ready() -> void:
	rng.randomize()
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	label_3d.text = zone_name
	label_3d.visible = false

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	var generator: AudioStreamGenerator = AudioStreamGenerator.new()
	generator.mix_rate = 44100
	generator.buffer_length = 0.35
	player.stream = generator
	player.volume_db = base_volume_db - 24.0
	player.play()


func _process(delta: float) -> void:
	_update_volume(delta)
	_fill_audio_buffer()


func _on_body_entered(body: Node) -> void:
	if body is Player3DController:
		listener_count += 1


func _on_body_exited(body: Node) -> void:
	if body is Player3DController:
		listener_count = max(0, listener_count - 1)


func _update_volume(delta: float) -> void:
	var target_volume: float = base_volume_db if listener_count > 0 else base_volume_db - 22.0
	player.volume_db = lerpf(player.volume_db, target_volume, min(1.0, delta * 2.8))


func _fill_audio_buffer() -> void:
	var playback: AudioStreamGeneratorPlayback = player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return

	var frames: int = playback.get_frames_available()
	for _frame_index in range(frames):
		var sample: float = _generate_sample()
		playback.push_frame(Vector2(sample, sample))


func _generate_sample() -> float:
	var mix_rate: float = 44100.0
	phase_a += TAU * 83.0 / mix_rate
	phase_b += TAU * 127.0 / mix_rate
	phase_c += TAU * 211.0 / mix_rate

	if phase_a > TAU:
		phase_a -= TAU
	if phase_b > TAU:
		phase_b -= TAU
	if phase_c > TAU:
		phase_c -= TAU

	var noise: float = rng.randf_range(-1.0, 1.0)
	var sample: float = 0.0

	if ambience_type == "wind":
		sample = sin(phase_a) * 0.05 + sin(phase_b) * 0.03 + noise * 0.04
	elif ambience_type == "chimes":
		sample = sin(phase_a * 2.1) * 0.05 + sin(phase_b * 3.1) * 0.03 + sin(phase_c * 4.2) * 0.02
	else:
		sample = sin(phase_a) * 0.08 + sin(phase_b) * 0.06 + noise * 0.05

	sample *= tone_gain
	return clampf(sample, -0.95, 0.95)