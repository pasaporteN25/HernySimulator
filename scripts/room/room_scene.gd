extends Node3D

var camera: Camera3D
var camera_home: Transform3D
var camera_zoom: Transform3D
var screen: MeshInstance3D
var beer: Node3D
var beer_rest: Transform3D
var beer_drink: Transform3D
var cigarette: Node3D
var cig_rest: Transform3D
var cig_smoke: Transform3D
var smoke_origin: Marker3D
var monitor_light: OmniLight3D
var fan: Node3D


func _material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.roughness = 1.0
	if emissive:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.emission_enabled = true
		material.emission = color
	return material


func _textured(base: Color, fleck: Color, seed_value: int, boards: bool = false) -> StandardMaterial3D:
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	image.fill(base)
	for i in range(260):
		var x := rng.randi_range(0, 63)
		var y := rng.randi_range(0, 63)
		var shade := base.lerp(fleck, rng.randf_range(0.15, 0.65))
		for dx in range(rng.randi_range(1, 3)):
			image.set_pixel((x + dx) % 64, y, shade)
	if boards:
		for y in [0, 16, 32, 48]:
			for x in range(64):
				image.set_pixel(x, y, fleck)
	var material := _material(Color.WHITE)
	material.albedo_texture = ImageTexture.create_from_image(image)
	return material


func _box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	parent.add_child(instance)
	return instance


func _cylinder(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	parent.add_child(instance)
	return instance


func _light(parent: Node3D, node_name: String, pos: Vector3, color: Color, energy: float, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = node_name
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	parent.add_child(light)
	return light


func build() -> void:
	var wall := _textured(Color("70655b"), Color("3d3838"), 12)
	var wood := _textured(Color("664331"), Color("352a29"), 72, true)
	var dark := _material(Color("25252b"))
	var black := _material(Color("16191e"))
	var metal := _material(Color("777970"))
	var cream := _material(Color("c7bba0"))
	var blue := _material(Color("365578"))
	var amber := _material(Color("ffb757"), true)
	var red := _material(Color("a83f37"))
	var environment := WorldEnvironment.new()
	environment.name = "NightEnvironment"
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("10101f")
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("5b596c")
	environment.environment.ambient_light_energy = 0.55
	add_child(environment)
	_box(self, "Floor", Vector3(0, -0.04, 0), Vector3(3.2, 0.08, 3.0), wood)
	_box(self, "Ceiling", Vector3(0, 2.52, 0), Vector3(3.2, 0.08, 3.0), dark)
	_box(self, "BackWall", Vector3(0, 1.25, -1.53), Vector3(3.2, 2.5, 0.06), wall)
	_box(self, "LeftWall", Vector3(-1.63, 1.25, 0), Vector3(0.06, 2.5, 3.0), wall)
	_box(self, "RightWall", Vector3(1.63, 1.25, 0), Vector3(0.06, 2.5, 3.0), wall)
	_box(self, "DeskTop", Vector3(0, 0.76, -0.56), Vector3(2.05, 0.09, 0.92), wood)
	for x in [-0.9, 0.9]:
		for z in [-0.9, -0.22]:
			_box(self, "DeskLeg", Vector3(x, 0.37, z), Vector3(0.09, 0.74, 0.09), wood)
	# Monitor y pantalla miran hacia +Z; el QuadMesh mantiene la relación 16:9.
	_box(self, "MonitorFoot", Vector3(0, 0.83, -0.78), Vector3(0.4, 0.05, 0.28), dark)
	_box(self, "MonitorStand", Vector3(0, 0.94, -0.85), Vector3(0.12, 0.2, 0.12), dark)
	_box(self, "MonitorCase", Vector3(0, 1.22, -0.91), Vector3(0.94, 0.61, 0.22), dark)
	_box(self, "MonitorBezel", Vector3(0, 1.22, -0.785), Vector3(0.88, 0.55, 0.04), black)
	screen = MeshInstance3D.new()
	screen.name = "Screen"
	var screen_mesh := QuadMesh.new()
	screen_mesh.size = Vector2(0.80, 0.45)
	screen.mesh = screen_mesh
	screen.material_override = _material(Color.WHITE, true)
	screen.position = Vector3(0, 1.23, -0.762)
	add_child(screen)
	monitor_light = _light(self, "MonitorLight", Vector3(0, 1.25, -0.60), Color("79b6ff"), 0.75, 1.65)
	_box(self, "ComputerTower", Vector3(0.76, 1.05, -0.80), Vector3(0.3, 0.5, 0.43), dark)
	_box(self, "TowerFront", Vector3(0.76, 1.05, -0.575), Vector3(0.26, 0.46, 0.02), black)
	_box(self, "TowerLED", Vector3(0.84, 1.22, -0.56), Vector3(0.025, 0.025, 0.01), _material(Color("67d9b0"), true))
	_box(self, "Keyboard", Vector3(-0.03, 0.83, -0.38), Vector3(0.65, 0.035, 0.22), black)
	for row in range(3):
		for col in range(12):
			_box(self, "Key", Vector3(-0.30 + col * 0.049, 0.851, -0.45 + row * 0.055), Vector3(0.035, 0.009, 0.034), metal)
	_box(self, "Mouse", Vector3(0.44, 0.84, -0.34), Vector3(0.10, 0.045, 0.15), dark)
	_box(self, "HeadphoneBand", Vector3(-0.72, 0.85, -0.50), Vector3(0.25, 0.025, 0.04), black)
	for x in [-0.84, -0.60]:
		_box(self, "HeadphoneCup", Vector3(x, 0.85, -0.45), Vector3(0.07, 0.06, 0.12), dark)
	_box(self, "Cable", Vector3(0.48, 0.81, -0.61), Vector3(0.025, 0.012, 0.38), black)
	_cylinder(self, "LampBase", Vector3(-0.83, 0.83, -0.88), 0.10, 0.04, dark)
	_cylinder(self, "LampStem", Vector3(-0.83, 1.02, -0.88), 0.018, 0.36, metal)
	_cylinder(self, "LampShade", Vector3(-0.83, 1.23, -0.88), 0.12, 0.14, amber)
	_light(self, "DeskLampLight", Vector3(-0.80, 1.20, -0.78), Color("ffbc78"), 1.1, 2.4)
	# Ventana lateral: el paisaje se dibuja apenas delante de la pared.
	_box(self, "WindowFrame", Vector3(-1.585, 1.65, -0.48), Vector3(0.06, 0.96, 1.12), wood)
	_box(self, "NightSky", Vector3(-1.545, 1.65, -0.48), Vector3(0.025, 0.82, 0.98), _material(Color("182039"), true))
	for z in [-0.85, -0.55, -0.25, -0.05]:
		_box(self, "DistantBuilding", Vector3(-1.525, 1.48, z), Vector3(0.02, 0.4, 0.20), _material(Color("293047"), true))
		for y in [1.40, 1.57]:
			_box(self, "BuildingWindow", Vector3(-1.51, y, z), Vector3(0.012, 0.045, 0.05), amber)
	_box(self, "KioskSign", Vector3(-1.50, 1.32, -0.24), Vector3(0.012, 0.09, 0.28), _material(Color("e1504d"), true))
	for y in [1.75, 1.85, 1.95, 2.05]:
		_box(self, "ShutterSlat", Vector3(-1.49, y, -0.48), Vector3(0.04, 0.065, 1.0), wood)
	# Afiches con figuras grandes, sin texto diminuto.
	_box(self, "FlagPoster", Vector3(-0.85, 1.87, -1.49), Vector3(0.55, 0.38, 0.025), blue)
	_box(self, "FlagStripe", Vector3(-0.85, 1.87, -1.47), Vector3(0.55, 0.12, 0.01), cream)
	_box(self, "GamePoster", Vector3(0.85, 1.90, -1.49), Vector3(0.42, 0.57, 0.025), dark)
	_box(self, "GamePosterFigure", Vector3(0.85, 1.87, -1.47), Vector3(0.16, 0.30, 0.01), red)
	_box(self, "GarlandWire", Vector3(0, 2.25, -1.47), Vector3(2.8, 0.018, 0.018), black)
	var bulb_colors := [Color("ff6c54"), Color("f6d878"), Color("72d9a0"), Color("7baafa")]
	for i in range(15):
		_box(self, "GarlandBulb", Vector3(-1.3 + i * 0.185, 2.21 - 0.06 * sin(float(i) * 0.8), -1.45), Vector3(0.055, 0.06, 0.03), _material(bulb_colors[i % 4], true))
	# Cama y objetos detrás y a la derecha de la silla.
	_box(self, "BedFrame", Vector3(1.13, 0.25, 0.62), Vector3(0.78, 0.25, 1.65), wood)
	_box(self, "Mattress", Vector3(1.13, 0.43, 0.62), Vector3(0.75, 0.18, 1.58), cream)
	_box(self, "MessyBlanket", Vector3(1.12, 0.54, 0.81), Vector3(0.76, 0.09, 1.05), blue).rotation.y = 0.08
	_box(self, "Pillow", Vector3(1.13, 0.56, -0.02), Vector3(0.55, 0.13, 0.3), cream).rotation.y = -0.12
	_box(self, "Clothes", Vector3(-0.90, 0.035, 0.75), Vector3(0.5, 0.06, 0.35), red).rotation.y = 0.35
	_box(self, "PizzaBox", Vector3(0.65, 0.06, 0.45), Vector3(0.40, 0.09, 0.40), _material(Color("b98d5b"))).rotation.y = 0.2
	_cylinder(self, "EmptyBottle", Vector3(-0.52, 0.12, 0.70), 0.045, 0.24, _material(Color("55735a"))).rotation.z = 1.4
	# El nodo del ventilador contiene solo el rotor para permitir girarlo.
	_cylinder(self, "FanBase", Vector3(-1.18, 0.04, 0.92), 0.18, 0.07, dark)
	_cylinder(self, "FanPole", Vector3(-1.18, 0.53, 0.92), 0.025, 0.95, metal)
	fan = Node3D.new()
	fan.name = "Fan"
	fan.position = Vector3(-1.18, 1.04, 0.92)
	add_child(fan)
	_cylinder(fan, "FanHub", Vector3.ZERO, 0.075, 0.09, metal).rotation.x = PI / 2.0
	for i in range(3):
		var blade := _box(fan, "FanBlade", Vector3.ZERO, Vector3(0.10, 0.32, 0.025), metal)
		blade.rotation.z = i * TAU / 3.0
		blade.position = Vector3(-sin(blade.rotation.z), cos(blade.rotation.z), 0) * 0.17
	_cylinder(self, "Ashtray", Vector3(-0.47, 0.82, -0.25), 0.13, 0.035, metal)
	for i in range(3):
		var butt := _cylinder(self, "CigaretteButt", Vector3(-0.52 + i * 0.05, 0.85, -0.25), 0.009, 0.07, cream)
		butt.rotation.z = PI / 2.0
	_box(self, "CigarettePack", Vector3(-0.68, 0.84, -0.21), Vector3(0.12, 0.045, 0.20), cream)
	_box(self, "PackStripe", Vector3(-0.68, 0.865, -0.21), Vector3(0.12, 0.006, 0.06), red)
	_box(self, "Lighter", Vector3(-0.51, 0.83, -0.13), Vector3(0.035, 0.025, 0.08), red)
	beer = Node3D.new()
	beer.name = "Beer"
	beer.position = Vector3(0.65, 0.81, -0.22)
	add_child(beer)
	_cylinder(beer, "Can", Vector3(0, 0.09, 0), 0.045, 0.18, _material(Color("c3a248")))
	_cylinder(beer, "CanTop", Vector3(0, 0.181, 0), 0.042, 0.008, metal)
	beer_rest = beer.transform
	cigarette = Node3D.new()
	cigarette.name = "Cigarette"
	cigarette.position = Vector3(-0.47, 0.87, -0.25)
	cigarette.rotation.z = PI / 2.0
	add_child(cigarette)
	_cylinder(cigarette, "Paper", Vector3(0, 0.035, 0), 0.008, 0.07, cream)
	_cylinder(cigarette, "Filter", Vector3(0, -0.008, 0), 0.008, 0.025, _material(Color("bf8953")))
	_cylinder(cigarette, "Ember", Vector3(0, 0.072, 0), 0.008, 0.006, _material(Color("ff6935"), true))
	smoke_origin = Marker3D.new()
	smoke_origin.name = "SmokeOrigin"
	smoke_origin.position = Vector3(0, 0.076, 0)
	cigarette.add_child(smoke_origin)
	cig_rest = cigarette.transform
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.position = Vector3(0, 1.35, 0.65)
	camera.fov = 70.0
	add_child(camera)
	camera.look_at(to_global(Vector3(0, 1.15, -0.78)), Vector3.UP)
	camera.current = true
	camera_home = camera.global_transform
	var zoom := Transform3D(Basis.IDENTITY, Vector3(0, 1.23, -0.31))
	camera_zoom = global_transform * zoom
	beer_drink = camera.transform * Transform3D(Basis.from_euler(Vector3(0, 0, -0.45)), Vector3(0.24, -0.24, -0.53))
	cig_smoke = camera.transform * Transform3D(Basis.from_euler(Vector3(0, 0, -0.8)), Vector3(-0.24, -0.19, -0.48))
