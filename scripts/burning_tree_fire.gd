extends Node3D

const CROWN_HEIGHT := 1.0


func _ready() -> void:
	_add_visible_flames()
	_add_flame_column()
	_add_inner_glow()
	_add_smoke()
	_add_embers()


func _add_visible_flames() -> void:
	_add_flame_mesh(
		"OuterFlame",
		Vector3(0.0, CROWN_HEIGHT * 0.95, 0.0),
		Vector3.ZERO,
		0.38,
		0.04,
		1.0,
		_flame_mesh_material(Color(1.0, 0.20, 0.02, 0.78), Color(1.0, 0.12, 0.01), 2.4)
	)
	_add_flame_mesh(
		"BrightCore",
		Vector3(0.0, CROWN_HEIGHT * 1.02, 0.0),
		Vector3(0.0, 18.0, 0.0),
		0.23,
		0.02,
		0.88,
		_flame_mesh_material(Color(1.0, 0.72, 0.06, 0.86), Color(1.0, 0.36, 0.02), 3.1)
	)
	_add_flame_mesh(
		"LeftFlame",
		Vector3(-0.14, CROWN_HEIGHT * 0.92, 0.03),
		Vector3(0.0, -18.0, 8.0),
		0.20,
		0.02,
		0.72,
		_flame_mesh_material(Color(1.0, 0.33, 0.02, 0.74), Color(1.0, 0.18, 0.01), 2.2)
	)
	_add_flame_mesh(
		"RightFlame",
		Vector3(0.14, CROWN_HEIGHT * 0.92, -0.02),
		Vector3(0.0, 20.0, -8.0),
		0.20,
		0.02,
		0.72,
		_flame_mesh_material(Color(1.0, 0.33, 0.02, 0.74), Color(1.0, 0.18, 0.01), 2.2)
	)


func _add_flame_mesh(
	node_name: String,
	local_position: Vector3,
	rotation: Vector3,
	bottom_radius: float,
	top_radius: float,
	height: float,
	material: Material
) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom_radius
	mesh.top_radius = top_radius
	mesh.height = height
	mesh.radial_segments = 9
	mesh.rings = 3
	mesh.material = material

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.mesh = mesh
	mesh_instance.position = local_position
	mesh_instance.rotation_degrees = rotation
	add_child(mesh_instance)


func _add_flame_column() -> void:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.24
	process.direction = Vector3.UP
	process.spread = 28.0
	process.initial_velocity_min = 0.35
	process.initial_velocity_max = 0.95
	process.gravity = Vector3(0.0, 2.2, 0.0)
	process.scale_min = 0.26
	process.scale_max = 0.48
	process.color_ramp = _gradient_texture([
		Color(1.0, 0.86, 0.08, 1.0),
		Color(1.0, 0.20, 0.02, 0.92),
		Color(0.45, 0.05, 0.0, 0.0),
	], [0.0, 0.55, 1.0])

	_add_particles("FlameColumn", 28, 0.8, Vector3(0.0, CROWN_HEIGHT * 0.96, 0.0), _sphere_mesh(0.52, _flame_material()), process)


func _add_inner_glow() -> void:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.10
	process.direction = Vector3.UP
	process.spread = 45.0
	process.initial_velocity_min = 0.05
	process.initial_velocity_max = 0.30
	process.gravity = Vector3(0.0, 0.8, 0.0)
	process.scale_min = 0.30
	process.scale_max = 0.58
	process.color_ramp = _gradient_texture([
		Color(1.0, 0.78, 0.08, 0.82),
		Color(1.0, 0.14, 0.02, 0.72),
		Color(0.25, 0.03, 0.0, 0.0),
	], [0.0, 0.62, 1.0])

	_add_particles("CrownGlow", 12, 1.05, Vector3(0.0, CROWN_HEIGHT * 0.9, 0.0), _sphere_mesh(0.66, _flame_material()), process)


func _add_smoke() -> void:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.20
	process.direction = Vector3.UP
	process.spread = 35.0
	process.initial_velocity_min = 0.38
	process.initial_velocity_max = 0.95
	process.gravity = Vector3(0.0, 1.05, 0.0)
	process.scale_min = 0.24
	process.scale_max = 0.56
	process.color_ramp = _gradient_texture([
		Color(0.16, 0.14, 0.12, 0.0),
		Color(0.12, 0.10, 0.09, 0.55),
		Color(0.09, 0.08, 0.07, 0.0),
	], [0.0, 0.38, 1.0])

	_add_particles("Smoke", 12, 1.75, Vector3(0.0, CROWN_HEIGHT * 1.18, 0.0), _sphere_mesh(0.76, _smoke_material()), process)


func _add_embers() -> void:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.18
	process.direction = Vector3.UP
	process.spread = 55.0
	process.initial_velocity_min = 0.35
	process.initial_velocity_max = 1.05
	process.gravity = Vector3(0.0, 0.45, 0.0)
	process.scale_min = 0.055
	process.scale_max = 0.11
	process.color_ramp = _gradient_texture([
		Color(1.0, 0.82, 0.08, 1.0),
		Color(1.0, 0.18, 0.02, 0.72),
		Color(0.08, 0.02, 0.0, 0.0),
	], [0.0, 0.52, 1.0])

	_add_particles("Embers", 14, 1.15, Vector3(0.0, CROWN_HEIGHT * 0.96, 0.0), _sphere_mesh(0.22, _ember_material()), process)


func _add_particles(
	node_name: String,
	amount: int,
	lifetime: float,
	local_position: Vector3,
	mesh: Mesh,
	process_material: ParticleProcessMaterial
) -> void:
	var particles := GPUParticles3D.new()
	particles.name = node_name
	particles.amount = amount
	particles.lifetime = lifetime
	particles.fixed_fps = 30
	particles.local_coords = true
	particles.emitting = true
	particles.draw_passes = 1
	particles.process_material = process_material
	particles.position = local_position
	particles.set_draw_pass_mesh(0, mesh)
	add_child(particles)


func _sphere_mesh(radius: float, material: Material) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 1.7
	mesh.radial_segments = 8
	mesh.rings = 4
	mesh.material = material
	return mesh


func _flame_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(1.0, 0.35, 0.04, 0.78)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.28, 0.03)
	material.emission_energy_multiplier = 1.8
	return material


func _flame_mesh_material(albedo: Color, emission: Color, emission_energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = albedo
	material.emission_enabled = true
	material.emission = emission
	material.emission_energy_multiplier = emission_energy
	return material


func _smoke_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(0.16, 0.14, 0.12, 0.28)
	return material


func _ember_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(1.0, 0.36, 0.04, 1.0)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.28, 0.02)
	material.emission_energy_multiplier = 2.2
	return material


func _gradient_texture(colors: Array[Color], offsets: Array[float]) -> GradientTexture1D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray(colors)
	gradient.offsets = PackedFloat32Array(offsets)

	var texture := GradientTexture1D.new()
	texture.gradient = gradient
	return texture
