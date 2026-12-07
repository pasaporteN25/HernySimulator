extends RefCounted
## Geometría de las manos del cuarto. Cada dedo es una superficie continua que
## pasa por falanges y articulaciones; las uñas siguen la curva de la punta.

const RING_SIDES := 14
const RING_STEPS := 3
const BEER_WRIST := Vector3(0.075, 0.029, 0.041)
const CIGARETTE_WRIST := Vector3(-0.036, -0.096, -0.017)

var _skin := _material(Color("c18d74"), 0.82)
var _nail_skin := _material(Color("e5c4b4"), 0.62)
var _sleeve := _material(Color("39546b"), 0.98)
var _hem := _material(Color("30465a"), 0.98)


func beer_grip(prop: Node3D) -> Marker3D:
	var hand := _hand(prop)
	hand.scale.x = -1.0
	_shape(hand, "Palm", [
		BEER_WRIST + Vector3(0.001, -0.007, 0.002),
		BEER_WRIST, Vector3(0.067, 0.050, 0.034), Vector3(0.061, 0.073, 0.027),
		Vector3(0.052, 0.095, 0.026), Vector3(0.047, 0.109, 0.022),
	], [
		Vector2(0.010, 0.008), Vector2(0.018, 0.013), Vector2(0.028, 0.018),
		Vector2(0.029, 0.017), Vector2(0.023, 0.014), Vector2(0.001, 0.001),
	], Vector3.FORWARD, _skin)
	# La mano derecha abraza el frente de la lata; cada dedo rodea un arco
	# distinto y queda apoyado en el metal por el lado interno.
	var end_angles := [0.16, 0.04, -0.08, -0.18]
	var widths := [0.0070, 0.0075, 0.0080, 0.0072]
	var names := ["Little", "Ring", "Middle", "Index"]
	for i in range(4):
		var y := 0.045 + i * 0.018
		var end_angle: float = end_angles[i]
		var width: float = widths[i]
		var last_joint := _around_can(end_angle + 0.22, y - 0.002, 0.051)
		var tip := _around_can(end_angle, y - 0.006, 0.049)
		_digit(hand, names[i], [
			Vector3(0.061, y, -0.013), Vector3(0.054, y + 0.001, 0.006),
			_around_can(0.68, y + 0.001, 0.053),
			last_joint, tip,
		], Vector3.UP, width)
		_nail(hand, names[i] + "Nail", last_joint, tip, _around_can(end_angle + 0.20, 0.0, 1.0), width)
	var thumb_joint := Vector3(0.022, 0.125, 0.045)
	var thumb_tip := Vector3(-0.003, 0.120, 0.048)
	_digit(hand, "Thumb", [
		Vector3(0.074, 0.064, 0.014),
		Vector3(0.058, 0.106, 0.030), Vector3(0.043, 0.125, 0.042),
		thumb_joint, thumb_tip,
	], Vector3.UP, 0.011)
	_nail(hand, "ThumbNail", thumb_joint, thumb_tip, Vector3(0, 0.30, 1), 0.011)
	var wrist := _wrist(hand, BEER_WRIST)
	wrist.rotation.y = PI * 0.5
	return wrist


func cigarette_grip(prop: Node3D) -> Marker3D:
	var hand := _hand(prop)
	_shape(hand, "Palm", [
		CIGARETTE_WRIST + Vector3(-0.002, -0.007, -0.003),
		CIGARETTE_WRIST, Vector3(-0.032, -0.075, -0.008), Vector3(-0.028, -0.057, 0.003),
		Vector3(-0.028, -0.044, 0.006), Vector3(-0.027, -0.033, 0.006),
	], [
		Vector2(0.010, 0.008), Vector2(0.018, 0.013), Vector2(0.027, 0.017),
		Vector2(0.035, 0.017), Vector2(0.033, 0.012), Vector2(0.001, 0.001),
	], Vector3.RIGHT, _skin)
	# El papel pasa por el espacio entre índice y mayor. Los dedos bajan
	# alrededor del papel en la última falange sin invadir la brasa.
	var index_joint := Vector3(0.016, 0.012, 0.007)
	var index_tip := Vector3(0.013, 0.033, -0.005)
	_digit(hand, "Index", [
		Vector3(-0.001, -0.055, 0.003), Vector3(0.011, -0.033, 0.009),
		Vector3(0.016, -0.009, 0.013), index_joint, index_tip,
	], Vector3.RIGHT, 0.0085)
	_nail(hand, "IndexNail", index_joint, index_tip, Vector3.BACK, 0.0085)
	var middle_joint := Vector3(-0.017, 0.010, 0.009)
	var middle_tip := Vector3(-0.013, 0.037, -0.004)
	_digit(hand, "Middle", [
		Vector3(-0.021, -0.051, 0.004), Vector3(-0.019, -0.027, 0.010),
		Vector3(-0.018, -0.004, 0.015), middle_joint, middle_tip,
	], Vector3.RIGHT, 0.0091)
	_nail(hand, "MiddleNail", middle_joint, middle_tip, Vector3.BACK, 0.0091)
	var ring_joint := Vector3(-0.045, -0.019, -0.008)
	var ring_tip := Vector3(-0.038, -0.040, -0.013)
	_digit(hand, "Ring", [
		Vector3(-0.040, -0.050, 0.006), Vector3(-0.045, -0.030, 0.013),
		Vector3(-0.046, -0.015, 0.004), ring_joint, ring_tip,
	], Vector3.RIGHT, 0.0081)
	var little_joint := Vector3(-0.062, -0.029, -0.006)
	var little_tip := Vector3(-0.053, -0.047, -0.012)
	_digit(hand, "Little", [
		Vector3(-0.053, -0.056, 0.004), Vector3(-0.062, -0.043, 0.011),
		Vector3(-0.065, -0.027, 0.003), little_joint, little_tip,
	], Vector3.RIGHT, 0.0073)
	_digit(hand, "Thumb", [
		Vector3(-0.017, -0.080, -0.010), Vector3(0.002, -0.071, -0.012),
		Vector3(0.019, -0.056, -0.015), Vector3(0.015, -0.044, -0.016),
		Vector3(0.001, -0.033, -0.013),
	], Vector3.BACK, 0.011)
	return _wrist(hand, CIGARETTE_WRIST)


func make_arm(parent: Node3D, node_name: String) -> Node3D:
	var arm := Node3D.new()
	arm.name = node_name
	arm.visible = false
	parent.add_child(arm)
	_shape(arm, "Forearm", [
		Vector3(0, -0.14, 0), Vector3(0, 0.0, 0),
		Vector3(0.002, 0.30, 0), Vector3(0.004, 0.67, 0), Vector3(0.002, 1.04, 0),
	], [
		Vector2(0.010, 0.007), Vector2(0.017, 0.012), Vector2(0.022, 0.016),
		Vector2(0.029, 0.021), Vector2(0.033, 0.025),
	], Vector3.RIGHT, _skin)
	_shape(arm, "Sleeve", [
		Vector3(0.002, 0, 0), Vector3(0.002, 0.10, 0),
		Vector3(-0.002, 0.21, 0.002), Vector3(0.002, 0.37, -0.003),
		Vector3(0.007, 0.65, 0.005), Vector3(0.004, 1, 0),
	], [
		Vector2(0.035, 0.027), Vector2(0.038, 0.031),
		Vector2(0.038, 0.032), Vector2(0.045, 0.033),
		Vector2(0.049, 0.039), Vector2(0.052, 0.043),
	], Vector3.RIGHT, _sleeve)
	_shape(arm, "Cuff", [
		Vector3(0.002, -0.009, 0), Vector3(0.002, -0.007, 0),
		Vector3(0.002, -0.003, 0), Vector3(0.002, 0.006, 0), Vector3(0.002, 0.010, 0),
	], [
		Vector2(0.032, 0.024), Vector2(0.035, 0.028), Vector2(0.037, 0.029),
		Vector2(0.038, 0.030), Vector2(0.037, 0.029),
	], Vector3.RIGHT, _hem)
	return arm


func pose_arm(arm: Node3D, wrist: Marker3D, camera: Camera3D, side: float) -> void:
	arm.visible = wrist.is_visible_in_tree()
	if not arm.visible:
		return
	# El codo queda por debajo de cámara. La orientación transversal sigue
	# el agarre para que no se retuerza cuando entra o sale la mano.
	var elbow := camera.global_transform * Vector3(side * 0.31, -0.55, -0.22)
	var span := elbow - wrist.global_position
	var length := maxf(span.length(), 0.001)
	var axis := span / length
	var across := (wrist.global_basis.x - axis * wrist.global_basis.x.dot(axis)).normalized()
	if across.length_squared() < 0.01:
		across = axis.cross(camera.global_basis.z).normalized()
	arm.global_transform = Transform3D(Basis(across, axis, across.cross(axis)), wrist.global_position)
	var skin_length := minf(0.134, length * 0.48)
	arm.get_node("Forearm").scale.y = skin_length
	var sleeve := arm.get_node("Sleeve") as MeshInstance3D
	sleeve.position.y = skin_length
	sleeve.scale.y = length - skin_length
	arm.get_node("Cuff").position.y = skin_length


func _hand(prop: Node3D) -> Node3D:
	var hand := Node3D.new()
	hand.name = "Hand"
	hand.visible = false
	prop.add_child(hand)
	return hand


func _wrist(hand: Node3D, position: Vector3) -> Marker3D:
	var wrist := Marker3D.new()
	wrist.name = "Wrist"
	wrist.position = position
	hand.add_child(wrist)
	return wrist


func _around_can(angle: float, y: float, radius: float) -> Vector3:
	return Vector3(radius * sin(angle), y, radius * cos(angle))


func _digit(parent: Node3D, node_name: String, joints: Array[Vector3], width: Vector3, radius: float) -> void:
	var tip_base := joints[joints.size() - 2].lerp(joints.back(), 0.70)
	joints.insert(joints.size() - 1, tip_base)
	var radii: Array[Vector2] = [
		Vector2(1.10, 0.94), Vector2(1.05, 0.93), Vector2(0.96, 0.89),
		Vector2(0.86, 0.83), Vector2(0.69, 0.66), Vector2(0.03, 0.03),
	]
	for i in range(radii.size()):
		radii[i] *= radius
	_shape(parent, node_name, joints, radii, width, _skin)


func _nail(parent: Node3D, node_name: String, joint: Vector3, tip: Vector3, facing: Vector3, radius: float) -> void:
	var along := (tip - joint).normalized()
	var outward := (facing - along * facing.dot(along)).normalized()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 6
	var nail := MeshInstance3D.new()
	nail.name = node_name
	nail.mesh = mesh
	nail.material_override = _nail_skin
	var axes := Basis(along.cross(outward), along, outward)
	var size := Vector3(radius * 1.22, joint.distance_to(tip) * 0.60, radius * 0.37)
	nail.transform = Transform3D(axes * Basis.from_scale(size), joint.lerp(tip, 0.49) + outward * radius * 0.65)
	parent.add_child(nail)


func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


# Barre una elipse por la línea central. Los cambios de radio modelan nudillos,
# el estrechamiento de las puntas y las costuras junto al puño de la manga.
func _shape(parent: Node3D, node_name: String, joints: Array[Vector3], radii: Array[Vector2], width: Vector3, material: Material) -> void:
	var centers := PackedVector3Array()
	var sizes := PackedVector2Array()
	for i in range(joints.size() - 1):
		var previous := maxi(0, i - 1)
		var following := mini(joints.size() - 1, i + 2)
		for step in range(RING_STEPS):
			var t := float(step) / RING_STEPS
			centers.append(joints[i].cubic_interpolate(joints[i + 1], joints[previous], joints[following], t))
			var size := radii[i].cubic_interpolate(radii[i + 1], radii[previous], radii[following], t)
			sizes.append(size.max(Vector2(0.00025, 0.00025)))
	centers.append(joints.back())
	sizes.append(radii.back())
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in range(centers.size()):
		var axis := (centers[mini(i + 1, centers.size() - 1)] - centers[maxi(i - 1, 0)]).normalized()
		var across := (width - axis * width.dot(axis)).normalized()
		var normal := axis.cross(across)
		for side in range(RING_SIDES):
			var angle := float(side) * TAU / RING_SIDES
			vertices.append(centers[i] + across * sizes[i].x * cos(angle) + normal * sizes[i].y * sin(angle))
	for i in range(centers.size()):
		var ring := i * RING_SIDES
		var previous_ring := maxi(i - 1, 0) * RING_SIDES
		var following_ring := mini(i + 1, centers.size() - 1) * RING_SIDES
		for side in range(RING_SIDES):
			var next_side := (side + 1) % RING_SIDES
			var last_side := posmod(side - 1, RING_SIDES)
			var around := vertices[ring + next_side] - vertices[ring + last_side]
			var along := vertices[following_ring + side] - vertices[previous_ring + side]
			normals.append(around.cross(along).normalized())
			if i < centers.size() - 1:
				indices.append_array([ring + side, following_ring + side, following_ring + next_side])
				indices.append_array([ring + side, following_ring + next_side, ring + next_side])
	var surface := []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = vertices
	surface[Mesh.ARRAY_NORMAL] = normals
	surface[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	parent.add_child(instance)
