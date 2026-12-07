extends RefCounted
## Geometry and original packaging for the two small desk props.

const CAN_SEGMENTS := 40
const CAN_HEIGHT := 0.184
const PACK_HALF_SIZE := Vector3(0.065, 0.023, 0.093)
const PACK_BEVEL := 0.004


static func add_can(parent: Node3D) -> void:
	var ink := _printed_material(_can_label(), 0.41, 0.16)
	var aluminum := _material(Color("b4c6d2"), 0.33, 0.34)
	var well := _material(Color("7d929f"), 0.49, 0.22)
	var opening := _material(Color("17212a"), 0.88, 0.0)
	# The inset base, narrowed shoulder and rolled edges break up the cylinder.
	_revolve(parent, "CanBody", PackedVector2Array([
		Vector2(0.036, 0.008), Vector2(0.041, 0.013), Vector2(0.045, 0.024),
		Vector2(0.046, 0.034), Vector2(0.046, 0.149), Vector2(0.045, 0.159),
		Vector2(0.041, 0.171), Vector2(0.040, 0.178),
	]), ink)
	_revolve(parent, "CanFoot", PackedVector2Array([
		Vector2(0.032, 0.006), Vector2(0.034, 0.002), Vector2(0.039, 0.002),
		Vector2(0.041, 0.006), Vector2(0.042, 0.011), Vector2(0.041, 0.014),
	]), aluminum)
	_disc(parent, "CanBottom", Vector3(0, 0.007, 0), Vector3(0.034, 0.002, 0.034), well)
	_revolve(parent, "CanRim", PackedVector2Array([
		Vector2(0.040, 0.173), Vector2(0.042, 0.176), Vector2(0.043, 0.180),
		Vector2(0.041, CAN_HEIGHT), Vector2(0.038, CAN_HEIGHT), Vector2(0.036, 0.180),
	]), aluminum)
	_disc(parent, "CanLid", Vector3(0, 0.178, 0), Vector3(0.038, 0.004, 0.038), well)
	_disc(parent, "CanOpening", Vector3(0, 0.1805, -0.019), Vector3(0.013, 0.002, 0.011), opening)
	_disc(parent, "CanRivet", Vector3(0, 0.182, 0), Vector3(0.004, 0.003, 0.004), aluminum)
	var tab := TorusMesh.new()
	tab.inner_radius = 0.0055
	tab.outer_radius = 0.010
	tab.rings = 24
	tab.ring_segments = 8
	var pull_tab := _instance(parent, "CanPullTab", tab, aluminum)
	pull_tab.position = Vector3(0, 0.183, 0.010)
	pull_tab.scale = Vector3(1.0, 0.60, 1.26)


static func add_pack(parent: Node3D, spot: Vector3) -> void:
	var size := PACK_HALF_SIZE
	var bevel := PACK_BEVEL
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := _pack_loop(size, -size.y, bevel)
	var sides_low := _pack_loop(size, -size.y + bevel, 0.0)
	var sides_high := _pack_loop(size, size.y - bevel, 0.0)
	var face := _pack_loop(size, size.y, bevel)
	_pack_wall(shell, base, sides_low)
	_pack_wall(shell, sides_low, sides_high)
	_pack_wall(shell, sides_high, face)
	for i in face.size():
		var next := (i + 1) % face.size()
		_pack_triangle(shell, Vector3(0, size.y, 0), face[next], face[i])
		_pack_triangle(shell, Vector3(0, -size.y, 0), base[i], base[next])
	var carton := _instance(parent, "CigarettePack", shell.commit(), _printed_material(_pack_print(), 0.69))
	carton.position = spot
	carton.rotation.y = -0.19


static func _can_label() -> Image:
	const WIDTH := 256
	const HEIGHT := 96
	var image := Image.create_empty(WIDTH, HEIGHT, false, Image.FORMAT_RGB8)
	var navy := Color("183f78")
	var blue := Color("468ac3")
	var ice := Color("e6eff3")
	var pale_blue := Color("a2cde4")
	var golden := Color("d5a966")
	var silver := Color("b8cbd5")
	for y in HEIGHT:
		var v := (float(y) + 0.5) / HEIGHT
		for x in WIDTH:
			var u := (float(x) + 0.5) / WIDTH
			var wave := 0.54 + 0.075 * cos(u * TAU * 2.0 - 0.45)
			var distance := absf(v - wave)
			var pigment := navy.lerp(blue, 1.0 - smoothstep(0.08, 0.92, v))
			pigment = pigment.lerp(pale_blue, 1.0 - smoothstep(0.212, 0.222, distance))
			pigment = pigment.lerp(ice, 1.0 - smoothstep(0.169, 0.178, distance))
			# A small geometric sun on both sides of the printed sleeve.
			var sun := Vector2((fposmod(u * 2.0 + 0.5, 1.0) - 0.5) * 1.8, v - 0.605)
			if sun.length() < 0.105:
				pigment = navy
				if sun.length() < 0.073 and absf(sun.y - 0.026) > 0.007:
					pigment = golden
			if v < 0.072 or v > 0.90:
				pigment = silver
			var brushed := 1.0 + 0.019 * sin(y * 2.53) + 0.013 * sin(x * 0.29 + y * 0.37)
			image.set_pixel(x, y, pigment * brushed)
	return image


static func _pack_print() -> Image:
	const WIDTH := 96
	const HEIGHT := 144
	var image := Image.create_empty(WIDTH, HEIGHT, false, Image.FORMAT_RGB8)
	var paper := Color("ebe2d5")
	var crimson := Color("b72e38")
	var dark_red := Color("7c2230")
	var foil := Color("b69379")
	for y in HEIGHT:
		var v := (float(y) + 0.5) / HEIGHT
		for x in WIDTH:
			var u := (float(x) + 0.5) / WIDTH
			var division := 0.40 - u * 0.18
			var pigment := paper.lerp(crimson.lerp(dark_red, 0.38 * u), 1.0 - smoothstep(division - 0.004, division + 0.004, v))
			if absf(v - (division + 0.033)) < 0.007 or absf(v - (division + 0.055)) < 0.004:
				pigment = foil
			# The flip-top scored fold crosses the face and wraps along its edges.
			if absf(v - (0.174 + 0.025 * (1.0 - u))) < 0.006:
				pigment = pigment.darkened(0.34)
			# An offset metallic lozenge stays legible without a logo or tiny type.
			var stamp := Vector2((u - 0.70) * 1.4, v - 0.59).rotated(-0.32)
			var outline := absf(stamp.x) * 1.08 + absf(stamp.y) * 1.46
			if outline < 0.115 and outline > 0.087:
				pigment = foil
			if v > 0.87:
				pigment = pigment.darkened(0.20)
			var fiber := sin(x * 0.46 + y * 1.21) * sin(x * 1.97 - y * 0.24)
			image.set_pixel(x, y, pigment * (1.0 + 0.017 * fiber))
	return image


static func _revolve(parent: Node3D, node_name: String, profile: PackedVector2Array, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(profile.size() - 1):
		for side in CAN_SEGMENTS:
			_can_vertex(surface, profile, i, side)
			_can_vertex(surface, profile, i + 1, side)
			_can_vertex(surface, profile, i, side + 1)
			_can_vertex(surface, profile, i, side + 1)
			_can_vertex(surface, profile, i + 1, side)
			_can_vertex(surface, profile, i + 1, side + 1)
	_instance(parent, node_name, surface.commit(), material)


static func _can_vertex(surface: SurfaceTool, profile: PackedVector2Array, row: int, side: int) -> void:
	var u := float(side) / CAN_SEGMENTS
	var radial := Vector3(sin(u * TAU), 0, cos(u * TAU))
	var ring := profile[row]
	var tangent := (profile[min(row + 1, profile.size() - 1)] - profile[max(row - 1, 0)]).normalized()
	surface.set_normal(radial * tangent.y - Vector3.UP * tangent.x)
	surface.set_uv(Vector2(u, 1.0 - ring.y / CAN_HEIGHT))
	surface.add_vertex(radial * ring.x + Vector3.UP * ring.y)


static func _pack_loop(size: Vector3, y: float, inset: float) -> PackedVector3Array:
	var x := size.x - inset
	var z := size.z - inset
	var corner := PACK_BEVEL * 2.0 - inset * 0.6
	return PackedVector3Array([
		Vector3(-x + corner, y, z), Vector3(x - corner, y, z),
		Vector3(x, y, z - corner), Vector3(x, y, -z + corner),
		Vector3(x - corner, y, -z), Vector3(-x + corner, y, -z),
		Vector3(-x, y, -z + corner), Vector3(-x, y, z - corner),
	])


static func _pack_wall(surface: SurfaceTool, bottom: PackedVector3Array, top: PackedVector3Array) -> void:
	for i in bottom.size():
		var next := (i + 1) % bottom.size()
		_pack_triangle(surface, bottom[i], top[i], bottom[next])
		_pack_triangle(surface, bottom[next], top[i], top[next])


static func _pack_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	for point: Vector3 in [a, b, c]:
		surface.set_normal(normal)
		surface.set_uv(Vector2(point.x / PACK_HALF_SIZE.x, point.z / PACK_HALF_SIZE.z) * 0.5 + Vector2(0.5, 0.5))
		surface.add_vertex(point)


static func _disc(parent: Node3D, node_name: String, spot: Vector3, size: Vector3, material: Material) -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 1.0
	disc.radial_segments = 32
	var instance := _instance(parent, node_name, disc, material)
	instance.position = spot
	instance.scale = size


static func _instance(parent: Node3D, node_name: String, mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	parent.add_child(instance)
	return instance


static func _printed_material(image: Image, roughness: float, metallic := 0.0) -> StandardMaterial3D:
	image.generate_mipmaps()
	var material := _material(Color.WHITE, roughness, metallic)
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return material


static func _material(color: Color, roughness: float, metallic: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material
