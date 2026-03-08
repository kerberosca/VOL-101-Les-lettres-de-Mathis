extends Node3D
class_name DustField3D

@export var particle_count: int = 90
@export var area_size: Vector3 = Vector3(30, 6, 22)
@export var drift_speed: float = 0.4

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var dust_nodes: Array[MeshInstance3D] = []
var drift_vectors: Array[Vector3] = []
var pulse_offsets: Array[float] = []


func _ready() -> void:
	rng.randomize()
	_generate_dust()


func _process(delta: float) -> void:
	for i in range(dust_nodes.size()):
		var mote: MeshInstance3D = dust_nodes[i]
		if mote == null or not is_instance_valid(mote):
			continue

		var drift: Vector3 = drift_vectors[i] * drift_speed * delta
		mote.position += drift
		mote.position = _wrap_local_position(mote.position)

		var pulse: float = sin(Time.get_ticks_msec() * 0.0016 + pulse_offsets[i]) * 0.12 + 0.88
		mote.scale = Vector3.ONE * pulse * 0.05


func _generate_dust() -> void:
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = 0.08
	mesh.height = 0.16

	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.94, 0.84, 0.28)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true

	for _index in range(particle_count):
		var mote: MeshInstance3D = MeshInstance3D.new()
		mote.mesh = mesh
		mote.material_override = material
		mote.position = Vector3(
			rng.randf_range(-area_size.x * 0.5, area_size.x * 0.5),
			rng.randf_range(0.3, area_size.y),
			rng.randf_range(-area_size.z * 0.5, area_size.z * 0.5)
		)
		mote.scale = Vector3.ONE * rng.randf_range(0.03, 0.06)
		add_child(mote)
		dust_nodes.append(mote)

		var drift: Vector3 = Vector3(
			rng.randf_range(-0.7, 0.7),
			rng.randf_range(-0.15, 0.22),
			rng.randf_range(-0.7, 0.7)
		).normalized()
		drift_vectors.append(drift)
		pulse_offsets.append(rng.randf_range(0.0, TAU))


func _wrap_local_position(pos: Vector3) -> Vector3:
	var wrapped: Vector3 = pos
	if wrapped.x > area_size.x * 0.5:
		wrapped.x = -area_size.x * 0.5
	elif wrapped.x < -area_size.x * 0.5:
		wrapped.x = area_size.x * 0.5

	if wrapped.z > area_size.z * 0.5:
		wrapped.z = -area_size.z * 0.5
	elif wrapped.z < -area_size.z * 0.5:
		wrapped.z = area_size.z * 0.5

	if wrapped.y > area_size.y:
		wrapped.y = 0.25
	elif wrapped.y < 0.2:
		wrapped.y = area_size.y

	return wrapped