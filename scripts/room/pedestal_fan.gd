extends Node3D
## Ventilador de pie. El motor y la rejilla oscilan juntos sobre el pivote.

var swivel := Node3D.new()
var rotor := Node3D.new()
var _phase := 0.0
const REST_YAW := 1.43


func _ready() -> void:
	var enamel := _finish(Color("41686d"), 0.25, 0.35)
	var chrome := _finish(Color("bdc5bf"), 0.64, 0.30)
	var rubber := _finish(Color("242a2b"), 0.0, 0.85)
	var ivory := _finish(Color("e2c8a0"), 0.12, 0.40)
	_oval(self, "RubberFoot", Vector3(0, 0.025, 0), Vector3(0.43, 0.05, 0.38), rubber)
	_oval(self, "WeightedBase", Vector3(0, 0.05, 0), Vector3(0.42, 0.09, 0.37), enamel)
	_post("LowerColumn", 0.38, 0.63, 0.031, enamel)
	_post("Collar", 0.69, 0.055, 0.038, rubber)
	_post("ChromeColumn", 0.88, 0.37, 0.021, chrome)
	swivel.name = "OscillatingHead"
	swivel.position.y = 1.08
	swivel.rotation.y = REST_YAW
	add_child(swivel)
	_oval(swivel, "TiltJoint", Vector3.ZERO, Vector3(0.11, 0.10, 0.13), enamel)
	var basket := Node3D.new()
	basket.name = "Basket"
	basket.position = Vector3(0, 0.078, 0.055)
	basket.rotation.x = -0.09
	swivel.add_child(basket)
	_oval(basket, "MotorHousing", Vector3(0, 0, -0.10), Vector3(0.17, 0.17, 0.23), enamel)
	_oval(basket, "OscillationButton", Vector3(0, 0.082, -0.12), Vector3(0.026, 0.038, 0.026), ivory)
	rotor.name = "Rotor"
	basket.add_child(rotor)
	_build_blades(enamel)
	_build_guard(basket, chrome)
	_oval(basket, "CentreBadge", Vector3(0, 0, 0.087), Vector3(0.10, 0.10, 0.035), ivory)
	_oval(basket, "CentreInset", Vector3(0, 0, 0.104), Vector3(0.054, 0.054, 0.008), enamel)


func tick(delta: float) -> void:
	_phase = fmod(_phase + delta * TAU / 7.0, TAU)
	swivel.rotation.y = REST_YAW + deg_to_rad(38) * sin(_phase)
	rotor.rotation.z = fmod(rotor.rotation.z + delta * 23.0, TAU)


func _build_blades(material: Material) -> void:
	# El borde de ataque y el de salida se retuercen sobre el cubo.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in 3:
		for section in 10:
			for strip in 4:
				var a := _blade_point(blade, section / 10.0, strip / 4.0)
				var b := _blade_point(blade, (section + 1) / 10.0, strip / 4.0)
				var c := _blade_point(blade, (section + 1) / 10.0, (strip + 1) / 4.0)
				var d := _blade_point(blade, section / 10.0, (strip + 1) / 4.0)
				for vertex: Vector3 in [a, d, c, a, c, b]:
					surface.add_vertex(vertex)
	var blade_finish := material.duplicate() as StandardMaterial3D
	blade_finish.albedo_color = Color("9fbbc0")
	blade_finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.index()
	surface.generate_normals()
	_mesh(rotor, "PressedBlades", surface.commit(), blade_finish)
	_oval(rotor, "Spindle", Vector3(0, 0, 0.012), Vector3(0.095, 0.095, 0.065), material)


func _blade_point(blade: int, t: float, chord: float) -> Vector3:
	var radius := lerpf(0.028, 0.213, t)
	var width := 0.20 + 1.0 * pow(sin(t * PI), 0.58)
	var angle := TAU * blade / 3.0 + 0.68 * t + (chord - 0.5) * width
	return Vector3(cos(angle) * radius, sin(angle) * radius, (chord - 0.5) * 0.05 * sin(t * PI) + 0.008 * t)


func _build_guard(basket: Node3D, material: Material) -> void:
	# Toda la canasta comparte una malla; los aros apoyan en varillas arqueadas.
	var wire := SurfaceTool.new()
	wire.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in [Vector3(0.232, -0.024, 0.005), Vector3(0.232, 0.015, 0.0055),
			Vector3(0.211, 0.039, 0.0033), Vector3(0.168, 0.061, 0.0030),
			Vector3(0.11, 0.078, 0.0030), Vector3(0.088, -0.082, 0.003)]:
		var points := PackedVector3Array()
		for i in 49:
			var angle := i * TAU / 48.0
			points.append(Vector3(cos(angle) * ring.x, sin(angle) * ring.x, ring.y))
		_wire(wire, points, ring.z)
	for spoke in 18:
		var points := PackedVector3Array()
		var angle := spoke * TAU / 18.0
		for section: Vector3 in [Vector3(0.042, 0.087, -0.12), Vector3(0.14, 0.07, -0.08),
				Vector3(0.205, 0.043, -0.03), Vector3(0.232, 0.015, 0),
				Vector3(0.232, -0.024, 0), Vector3(0.213, -0.048, 0.02), Vector3(0.075, -0.083, 0.09)]:
			points.append(Vector3(cos(angle + section.z) * section.x, sin(angle + section.z) * section.x, section.y))
		_wire(wire, points, 0.0035)
	_mesh(basket, "SteelBasket", wire.commit(), material)


func _wire(surface: SurfaceTool, path: PackedVector3Array, radius: float) -> void:
	var previous := PackedVector3Array()
	var previous_normals := PackedVector3Array()
	for i in path.size():
		var axis := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var tangent := axis.cross(Vector3.BACK).normalized()
		if tangent.is_zero_approx():
			tangent = Vector3.RIGHT
		var normal := axis.cross(tangent)
		var ring := PackedVector3Array()
		var normals := PackedVector3Array()
		for j in 5:
			var direction := tangent * cos(j * TAU / 5.0) + normal * sin(j * TAU / 5.0)
			ring.append(path[i] + radius * direction)
			normals.append(direction)
		if i > 0:
			for j in 5:
				var k := (j + 1) % 5
				for pair: Vector2i in [Vector2i(0,j), Vector2i(1,j), Vector2i(1,k),
						Vector2i(0,j), Vector2i(1,k), Vector2i(0,k)]:
					surface.set_normal(previous_normals[pair.y] if pair.x == 0 else normals[pair.y])
					surface.add_vertex(previous[pair.y] if pair.x == 0 else ring[pair.y])
		previous = ring
		previous_normals = normals


func _post(node_name: String, y: float, height: float, radius: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.height = height
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.radial_segments = 24
	_mesh(self, node_name, mesh, material).position.y = y


func _oval(parent: Node3D, node_name: String, at: Vector3, size: Vector3, material: Material) -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 32
	sphere.rings = 12
	var instance := _mesh(parent, node_name, sphere, material)
	instance.scale = size
	instance.position = at


func _mesh(parent: Node3D, node_name: String, geometry: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = geometry
	instance.material_override = material
	parent.add_child(instance)
	return instance


func _finish(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material
