extends RefCounted
## Modelo de las manos del cuarto, en las coordenadas de cada objeto. Una sola
## superficie une la palma, los nudillos, el pulgar y las yemas.

const RING_SIDES := 14
const RING_STEPS := 3
const HAND_STEP := 0.0026
const WEB_BLEND := 0.0052
const BEER_WRIST := Vector3(0.100, 0.023, 0.022)
const CIGARETTE_WRIST := Vector3(-0.064, -0.082, 0.010)

const CELL_EDGES := [Vector2i(0, 1), Vector2i(2, 3), Vector2i(4, 5), Vector2i(6, 7),
	Vector2i(0, 2), Vector2i(1, 3), Vector2i(4, 6), Vector2i(5, 7),
	Vector2i(0, 4), Vector2i(1, 5), Vector2i(2, 6), Vector2i(3, 7)]

var _skin := _material(Color("c58e76"), 0.82)
var _nail := _material(Color("dba694"), 0.61)
var _sleeve := _material(Color("39546b"), 0.98)
var _hem := _material(Color("30465a"), 0.98)


func beer_grip(prop: Node3D) -> Marker3D:
	var hand := _hand(prop)
	var field := HandVolume.new(Vector3(-0.076, -0.014, -0.080), Vector3(0.126, 0.149, 0.086))
	# Muñeca, metacarpos y almohadillas de la palma, del lado derecho de la lata.
	field.pad(BEER_WRIST + Vector3(-0.004, 0.006, 0.0), Vector3(0.013, 0.017, 0.018), Vector3(0.17, -0.42, -0.45))
	field.pad(Vector3(0.084, 0.045, 0.013), Vector3(0.019, 0.032, 0.020), Vector3(-0.28, 0.25, 0.28))
	field.pad(Vector3(0.062, 0.075, -0.021), Vector3(0.020, 0.036, 0.021), Vector3(-0.13, 0.35, -0.06))
	field.pad(Vector3(0.066, 0.076, 0.026), Vector3(0.015, 0.026, 0.019), Vector3(-0.32, -0.35, -0.40))

	# Los dedos salen de los nudillos por detrás de la lata. El índice queda
	# arriba, el meñique se recoge más abajo y el pulgar presiona desde el frente.
	var nails: Array = []
	for finger in 4:
		var height: float = [0.106, 0.086, 0.066, 0.046][finger]
		var reach: float = [4.30, 4.57, 4.46, 3.98][finger]
		var width: float = [0.0107, 0.0109, 0.0096, 0.0082][finger]
		var knuckle := _can_point(2.06 + finger * 0.10, height, 0.059 + finger * 0.0015)
		var bend := _can_point(2.77, height + 0.003, 0.057)
		var joint := _can_point(lerpf(2.77, reach, 0.60), height - 0.002, 0.059)
		var tip := _can_point(reach, height - 0.011 + finger * 0.002, 0.054)
		field.digit([knuckle, bend, joint, tip], width, width * 0.76)
		var facing := Vector3(tip.x, 0.0, tip.z).normalized()
		nails.append([joint.lerp(tip, 0.73), (tip - joint).normalized(), facing, Vector2(0.005, width * 0.57)])

	var thumb_joint := Vector3(0.024, 0.107, 0.051)
	var thumb_tip := Vector3(-0.004, 0.100, 0.052)
	field.digit([Vector3(0.071, 0.065, 0.029), Vector3(0.050, 0.096, 0.055),
		thumb_joint, thumb_tip], 0.0135, 0.0088)
	nails.append([thumb_joint.lerp(thumb_tip, 0.78), (thumb_tip - thumb_joint).normalized(),
		Vector3(0, 0.33, 0.94), Vector2(0.0078, 0.0060)])
	_make_skin(hand, field, nails)
	return _wrist(hand, BEER_WRIST, Vector3(0.72, 0.03, -0.69))


func cigarette_grip(prop: Node3D) -> Marker3D:
	var hand := _hand(prop)
	var field := HandVolume.new(Vector3(-0.099, -0.110, -0.047), Vector3(0.051, 0.047, 0.064))
	field.pad(CIGARETTE_WRIST + Vector3(0.002, 0.006, 0.0), Vector3(0.017, 0.015, 0.014), Vector3(0.0, 0.0, -0.33))
	field.pad(Vector3(-0.043, -0.058, 0.011), Vector3(0.029, 0.028, 0.015), Vector3(0.17, 0.09, -0.33))
	field.pad(Vector3(-0.036, -0.036, 0.005), Vector3(0.033, 0.020, 0.015), Vector3(0.12, -0.30, -0.48))
	field.pad(Vector3(-0.027, -0.054, -0.004), Vector3(0.021, 0.024, 0.014), Vector3(0.53, 0.42, -0.43))

	# El papel pasa entre dos yemas a distinta altura. Anular y meñique se
	# recogen hacia la palma y dejan libre toda la punta del cigarrillo.
	# Las dos yemas llegan hasta el papel y dejan la colilla pinzada, sin flotar.
	var index_joint := Vector3(0.017, 0.013, -0.006)
	var index_tip := Vector3(-0.002, 0.026, -0.004)
	field.digit([Vector3(-0.013, -0.025, 0.011), Vector3(0.013, -0.009, 0.009),
		index_joint, index_tip], 0.0104, 0.0079)
	var middle_joint := Vector3(-0.010, 0.014, 0.018)
	var middle_tip := Vector3(-0.002, 0.027, 0.006)
	field.digit([Vector3(-0.032, -0.024, 0.011), Vector3(-0.021, -0.003, 0.021),
		middle_joint, middle_tip], 0.0107, 0.0083)
	field.digit([Vector3(-0.052, -0.028, 0.002), Vector3(-0.050, -0.008, 0.005),
		Vector3(-0.046, -0.007, -0.014), Vector3(-0.039, -0.021, -0.017)], 0.0098, 0.0075)
	field.digit([Vector3(-0.066, -0.041, -0.003), Vector3(-0.069, -0.026, -0.006),
		Vector3(-0.066, -0.022, -0.023), Vector3(-0.058, -0.032, -0.026)], 0.0088, 0.0068)
	var thumb_joint := Vector3(0.004, -0.012, -0.014)
	var thumb_tip := Vector3(0.005, 0.018, 0.004)
	field.digit([Vector3(-0.038, -0.064, 0.006), Vector3(-0.019, -0.050, -0.007),
		thumb_joint, thumb_tip], 0.0128, 0.0093)
	_make_skin(hand, field, [
		[index_joint.lerp(index_tip, 0.75), (index_tip - index_joint).normalized(),
			Vector3(0.63, 0.14, -0.78), Vector2(0.0061, 0.0055)],
		[middle_joint.lerp(middle_tip, 0.77), (middle_tip - middle_joint).normalized(),
			Vector3(-0.18, 0.29, 0.94), Vector2(0.0067, 0.0057)],
		[thumb_joint.lerp(thumb_tip, 0.80), (thumb_tip - thumb_joint).normalized(),
			Vector3(0.68, 0.03, -0.73), Vector2(0.0075, 0.0061)],
	])
	return _wrist(hand, CIGARETTE_WRIST, Vector3(0.77, -0.57, 0.28))


func coffee_grip(prop: Node3D) -> Marker3D:
	var hand := _hand(prop)
	var field := HandVolume.new(Vector3(0.018, -0.075, -0.035), Vector3(0.132, 0.070, 0.092))
	# Palma del lado del asa; los dedos cierran el aro alrededor de la manija.
	field.pad(Vector3(0.085, -0.002, 0.025), Vector3(0.032, 0.043, 0.041), Vector3(0.10, -0.18, 0.12))
	field.pad(Vector3(0.069, 0.023, 0.018), Vector3(0.023, 0.026, 0.034), Vector3(-0.20, 0.18, 0.0))
	var nails: Array = []
	for finger in 3:
		var y := 0.025 - finger * 0.021
		var knuckle := Vector3(0.078, y + 0.018, -0.004)
		var bend := Vector3(0.101, y + 0.012, 0.018)
		var joint := Vector3(0.105, y - 0.002, 0.039)
		var tip := Vector3(0.075, y - 0.010, 0.046)
		field.digit([knuckle, bend, joint, tip], 0.0104 - finger * 0.0005, 0.0075)
		nails.append([joint.lerp(tip, 0.72), (tip - joint).normalized(), Vector3(0, 0.1, 1), Vector2(0.0058, 0.0050)])
	var thumb_joint := Vector3(0.053, 0.034, 0.050)
	var thumb_tip := Vector3(0.072, 0.020, 0.042)
	field.digit([Vector3(0.045, -0.027, 0.066), Vector3(0.043, 0.005, 0.065),
		thumb_joint, thumb_tip], 0.012, 0.0082)
	nails.append([thumb_joint.lerp(thumb_tip, 0.78), (thumb_tip - thumb_joint).normalized(),
		Vector3(0.2, 0.3, 0.93), Vector2(0.0064, 0.0054)])
	_make_skin(hand, field, nails)
	return _wrist(hand, Vector3(0.103, -0.006, 0.018), Vector3(0.35, 0.0, -0.94))


func _make_skin(hand: Node3D, field: HandVolume, nails: Array) -> void:
	var skin := MeshInstance3D.new()
	skin.name = "HandSurface"
	skin.mesh = field.mesh()
	skin.material_override = _skin
	hand.add_child(skin)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for nail: Array in nails:
		field.nail(surface, nail[0], nail[1], nail[2], nail[3])
	var fingernails := MeshInstance3D.new()
	fingernails.name = "Fingernails"
	fingernails.mesh = surface.commit()
	fingernails.material_override = _nail
	hand.add_child(fingernails)


func _can_point(angle: float, height: float, radius: float) -> Vector3:
	return Vector3(sin(angle) * radius, height, cos(angle) * radius)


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


func _wrist(hand: Node3D, position: Vector3, across: Vector3) -> Marker3D:
	var wrist := Marker3D.new()
	wrist.name = "Wrist"
	wrist.position = position
	wrist.basis = Basis(Quaternion(Vector3.RIGHT, across.normalized()))
	hand.add_child(wrist)
	return wrist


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


# Modela los tejidos como volúmenes que se unen suavemente. La misma rejilla
# produce la malla y permite apoyar las uñas sobre la superficie resultante.
class HandVolume:
	var origin: Vector3
	var size: Vector3i
	var slice: int
	var samples := PackedFloat32Array()

	func _init(low: Vector3, high: Vector3) -> void:
		origin = low
		size = Vector3i(((high - low) / HAND_STEP).ceil()) + Vector3i(1, 1, 1)
		slice = size.x * size.y
		samples.resize(slice * size.z)
		samples.fill(0.1)

	func pad(center: Vector3, radii: Vector3, angles: Vector3) -> void:
		var frame := Basis.from_euler(angles)
		# La distancia se mide en las coordenadas de la elipse local.
		var inverse := Basis.from_scale(Vector3.ONE / radii) * frame.transposed()
		var extent := frame.x.abs() * radii.x + frame.y.abs() * radii.y + frame.z.abs() * radii.z
		var low := _limit(center - extent - Vector3.ONE * WEB_BLEND, false)
		var high := _limit(center + extent + Vector3.ONE * WEB_BLEND, true)
		var scale := minf(radii.x, minf(radii.y, radii.z))
		for z in range(low.z, high.z + 1):
			for y in range(low.y, high.y + 1):
				var offset := z * slice + y * size.x
				var point := inverse * (origin + Vector3(low.x, y, z) * HAND_STEP - center)
				var step := inverse.x * HAND_STEP
				for x in range(low.x, high.x + 1):
					_blend(offset + x, (point.length() - 1.0) * scale)
					point += step

	func digit(points: Array[Vector3], base: float, tip: float) -> void:
		var widths := PackedFloat32Array([base, base * 0.95, lerpf(base, tip, 0.61), tip])
		for i in 3:
			_segment(points[i], points[i + 1], widths[i], widths[i + 1])

	func _segment(a: Vector3, b: Vector3, from_radius: float, to_radius: float) -> void:
		var margin := Vector3.ONE * (maxf(from_radius, to_radius) + WEB_BLEND)
		var low := _limit(a.min(b) - margin, false)
		var high := _limit(a.max(b) + margin, true)
		var direction := b - a
		var projection := direction / direction.length_squared()
		for z in range(low.z, high.z + 1):
			for y in range(low.y, high.y + 1):
				var offset := z * slice + y * size.x
				var point := origin + Vector3(low.x, y, z) * HAND_STEP - a
				for x in range(low.x, high.x + 1):
					var t := clampf(point.dot(projection), 0.0, 1.0)
					_blend(offset + x, (point - direction * t).length() - lerpf(from_radius, to_radius, t))
					point.x += HAND_STEP

	func _limit(point: Vector3, upper: bool) -> Vector3i:
		var grid := (point - origin) / HAND_STEP
		return Vector3i(grid.ceil() if upper else grid.floor()).clamp(Vector3i.ZERO, size - Vector3i.ONE)

	func _blend(index: int, distance: float) -> void:
		var previous := samples[index]
		var overlap := maxf(WEB_BLEND - absf(previous - distance), 0.0)
		samples[index] = minf(previous, distance) - overlap * overlap / (4.0 * WEB_BLEND)

	func mesh() -> ArrayMesh:
		var vertices := PackedVector3Array()
		var normals := PackedVector3Array()
		var indices := PackedInt32Array()
		var vertex_at := PackedInt32Array()
		vertex_at.resize(samples.size())
		vertex_at.fill(-1)
		var offsets := PackedInt32Array([0, 1, size.x, size.x + 1, slice,
			slice + 1, slice + size.x, slice + size.x + 1])
		var corners := PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP,
			Vector3(1, 1, 0), Vector3.BACK, Vector3(1, 0, 1), Vector3(0, 1, 1), Vector3.ONE])
		var values := PackedFloat32Array()
		values.resize(8)
		for z in range(1, size.z - 2):
			for y in range(1, size.y - 2):
				for x in range(1, size.x - 2):
					var cell := z * slice + y * size.x + x
					var mask := 0
					for i in 8:
						values[i] = samples[cell + offsets[i]]
						if values[i] < 0.0:
							mask |= 1 << i
					if mask == 0 or mask == 255:
						continue
					# Un vértice por celda, en el promedio de los cruces de sus aristas.
					var vertex := Vector3.ZERO
					var normal := Vector3.ZERO
					var hits := 0
					for edge: Vector2i in CELL_EDGES:
						if (values[edge.x] < 0.0) == (values[edge.y] < 0.0):
							continue
						var t := values[edge.x] / (values[edge.x] - values[edge.y])
						vertex += corners[edge.x].lerp(corners[edge.y], t)
						normal += _gradient(cell + offsets[edge.x]).lerp(_gradient(cell + offsets[edge.y]), t)
						hits += 1
					var at := vertices.size()
					vertex_at[cell] = at
					vertices.append(origin + (Vector3(x, y, z) + vertex / hits) * HAND_STEP)
					normals.append(normal.normalized())
					# Cada arista atravesada comparte los cuatro vértices que la rodean.
					# Solo se emiten las tres que empiezan en la esquina 0 de la celda.
					var inside := values[0] < 0.0
					if inside != (values[1] < 0.0):
						_quad(indices, at, vertex_at[cell - size.x], vertex_at[cell - size.x - slice], vertex_at[cell - slice], inside)
					if inside != (values[2] < 0.0):
						_quad(indices, at, vertex_at[cell - slice], vertex_at[cell - slice - 1], vertex_at[cell - 1], inside)
					if inside != (values[4] < 0.0):
						_quad(indices, at, vertex_at[cell - 1], vertex_at[cell - 1 - size.x], vertex_at[cell - size.x], inside)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_INDEX] = indices
		var result := ArrayMesh.new()
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return result

	func _gradient(i: int) -> Vector3:
		return Vector3(samples[i + 1] - samples[i - 1], samples[i + size.x] - samples[i - size.x],
			samples[i + slice] - samples[i - slice])

	func _quad(indices: PackedInt32Array, a: int, b: int, c: int, d: int, inside: bool) -> void:
		if b < 0 or c < 0 or d < 0:
			return
		if inside:
			indices.append_array([a, c, b, a, d, c])
		else:
			indices.append_array([a, b, c, a, c, d])


	func nail(surface: SurfaceTool, center: Vector3, length: Vector3, facing: Vector3, half_size: Vector2) -> void:
		var normal := (facing - length * facing.dot(length)).normalized()
		var width := normal.cross(length)
		var points := PackedVector3Array([_project(center, normal)])
		var normals := PackedVector3Array([normal])
		for i in 14:
			var angle := float(i) * TAU / 14.0
			var along := cos(angle)
			var across := sin(angle)
			var rim := center + length * half_size.x * signf(along) * pow(absf(along), 0.75)
			rim += width * half_size.y * signf(across) * pow(absf(across), 0.75)
			points.append(_project(rim, normal))
			normals.append((normal + (rim - center).normalized() * 0.36).normalized())
		for i in 14:
			_triangle(surface, points, normals, 0, i + 1, (i + 1) % 14 + 1)

	func _project(point: Vector3, normal: Vector3) -> Vector3:
		var low := -0.005
		var high := 0.021
		for _i in 10:
			var middle := (low + high) * 0.5
			if _sample(point + normal * middle) < 0.0:
				low = middle
			else:
				high = middle
		return point + normal * (high + 0.00065)

	func _sample(point: Vector3) -> float:
		var grid := (point - origin) / HAND_STEP
		var whole := Vector3i(grid.floor()).clamp(Vector3i.ZERO, size - Vector3i(2, 2, 2))
		var fraction := (grid - Vector3(whole)).clamp(Vector3.ZERO, Vector3.ONE)
		var i := whole.x + whole.y * size.x + whole.z * slice
		var near_low := lerpf(samples[i], samples[i + 1], fraction.x)
		var near_high := lerpf(samples[i + size.x], samples[i + size.x + 1], fraction.x)
		i += slice
		var far_low := lerpf(samples[i], samples[i + 1], fraction.x)
		var far_high := lerpf(samples[i + size.x], samples[i + size.x + 1], fraction.x)
		return lerpf(lerpf(near_low, near_high, fraction.y), lerpf(far_low, far_high, fraction.y), fraction.z)

	func _triangle(surface: SurfaceTool, points: PackedVector3Array, normals: PackedVector3Array,
			a: int, b: int, c: int) -> void:
		var outward := normals[a] + normals[b] + normals[c]
		if (points[b] - points[a]).cross(points[c] - points[a]).dot(outward) > 0.0:
			var swap := b
			b = c
			c = swap
		for i in [a, b, c]:
			surface.set_normal(normals[i])
			surface.add_vertex(points[i])
