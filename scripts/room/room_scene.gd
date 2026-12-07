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


# Geometría repetida en una sola llamada de dibujo, útil para teclas y luces.
func _box_batch(parent: Node3D, node_name: String, size: Vector3, positions: Array, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = positions.size()
	for i in positions.size():
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY, positions[i]))
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = batch
	parent.add_child(instance)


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
	var wood_trim := _material(Color("392b2c"))
	var dim_gold := _material(Color("9d7945"))
	var cool_glass := _material(Color("6f8fa8"), true)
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
	# Zócalos y cornisa ayudan a leer la profundidad incluso sin sombras dinámicas.
	_box(self, "BackBaseboard", Vector3(0, 0.085, -1.48), Vector3(3.2, 0.17, 0.035), wood_trim)
	_box(self, "LeftBaseboard", Vector3(-1.58, 0.085, 0), Vector3(0.035, 0.17, 3.0), wood_trim)
	_box(self, "RightBaseboard", Vector3(1.58, 0.085, 0), Vector3(0.035, 0.17, 3.0), wood_trim)
	_box(self, "BackCornice", Vector3(0, 2.43, -1.48), Vector3(3.2, 0.10, 0.04), wood_trim)
	_box(self, "DeskTop", Vector3(0, 0.76, -0.56), Vector3(2.05, 0.09, 0.92), wood)
	for x in [-0.9, 0.9]:
		for z in [-0.9, -0.22]:
			_box(self, "DeskLeg", Vector3(x, 0.37, z), Vector3(0.09, 0.74, 0.09), wood)
	# Cajones debajo de la tapa, con tiradores que captan la luz de la lámpara.
	for x in [-0.65, 0.65]:
		_box(self, "DeskDrawer", Vector3(x, 0.61, -0.12), Vector3(0.50, 0.20, 0.035), wood_trim)
		_box(self, "DrawerPanel", Vector3(x, 0.61, -0.099), Vector3(0.44, 0.14, 0.012), wood)
		_box(self, "DrawerPull", Vector3(x, 0.62, -0.09), Vector3(0.11, 0.018, 0.015), dim_gold)
	# Monitor y pantalla miran hacia +Z; el QuadMesh mantiene la relación 16:9.
	_box(self, "MonitorFoot", Vector3(0, 0.83, -0.78), Vector3(0.4, 0.05, 0.28), dark)
	_box(self, "MonitorFootHighlight", Vector3(0, 0.858, -0.78), Vector3(0.32, 0.008, 0.18), metal)
	_box(self, "MonitorStand", Vector3(0, 0.94, -0.85), Vector3(0.12, 0.2, 0.12), dark)
	_box(self, "MonitorCase", Vector3(0, 1.22, -0.91), Vector3(0.94, 0.61, 0.22), dark)
	_box(self, "MonitorBezel", Vector3(0, 1.22, -0.785), Vector3(0.88, 0.55, 0.04), black)
	_box(self, "MonitorIndicator", Vector3(0.37, 0.962, -0.761), Vector3(0.018, 0.012, 0.008), _material(Color("75d7c8"), true))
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
	# Rejillas y bahías dan escala al gabinete sin luces ni texturas extra.
	for y in [0.88, 0.92, 0.96, 1.00]:
		_box(self, "TowerVent", Vector3(0.76, y, -0.562), Vector3(0.18, 0.012, 0.008), metal)
	_box(self, "TowerDrive", Vector3(0.73, 1.15, -0.562), Vector3(0.14, 0.025, 0.008), metal)
	_box(self, "TowerButton", Vector3(0.69, 1.22, -0.56), Vector3(0.035, 0.035, 0.01), metal)
	_box(self, "TowerBadge", Vector3(0.84, 0.86, -0.56), Vector3(0.03, 0.04, 0.01), blue)
	_box(self, "TowerLED", Vector3(0.84, 1.22, -0.56), Vector3(0.025, 0.025, 0.01), _material(Color("67d9b0"), true))
	_box(self, "Keyboard", Vector3(-0.03, 0.83, -0.38), Vector3(0.65, 0.035, 0.22), black)
	var keys: Array = []
	for row in range(3):
		for col in range(12):
			keys.append(Vector3(-0.30 + col * 0.049, 0.851, -0.45 + row * 0.055))
	_box_batch(self, "Keys", Vector3(0.035, 0.009, 0.034), keys, metal)
	_box(self, "SpaceBar", Vector3(-0.03, 0.857, -0.319), Vector3(0.22, 0.009, 0.025), metal)
	# Parlantes a ambos lados refuerzan la silueta del puesto de la PC.
	for x in [-0.56, 0.56]:
		_box(self, "Speaker", Vector3(x, 0.96, -0.80), Vector3(0.13, 0.30, 0.19), black)
		_cylinder(self, "SpeakerCone", Vector3(x, 0.94, -0.699), 0.043, 0.012, metal).rotation.x = PI / 2.0
		_cylinder(self, "SpeakerTweeter", Vector3(x, 1.055, -0.699), 0.018, 0.012, metal).rotation.x = PI / 2.0
	_box(self, "MousePad", Vector3(0.44, 0.815, -0.34), Vector3(0.24, 0.008, 0.23), blue)
	_box(self, "Mouse", Vector3(0.44, 0.84, -0.34), Vector3(0.10, 0.045, 0.15), dark)
	_box(self, "MouseWheel", Vector3(0.44, 0.865, -0.375), Vector3(0.012, 0.008, 0.035), metal)
	# Un cuaderno, con hojas y elástico de color, suma una silueta reconocible
	# en el primer plano sin acercarse al recorrido animado de la cerveza.
	_box(self, "NotebookCover", Vector3(0.86, 0.817, -0.13), Vector3(0.24, 0.025, 0.17), blue).rotation.y = -0.14
	_box(self, "NotebookPages", Vector3(0.86, 0.832, -0.13), Vector3(0.22, 0.009, 0.15), cream).rotation.y = -0.14
	_box(self, "NotebookBand", Vector3(0.82, 0.838, -0.13), Vector3(0.012, 0.004, 0.15), red).rotation.y = -0.14
	_box(self, "HeadphoneBand", Vector3(-0.72, 0.85, -0.50), Vector3(0.25, 0.025, 0.04), black)
	for x in [-0.84, -0.60]:
		_box(self, "HeadphoneCup", Vector3(x, 0.85, -0.45), Vector3(0.07, 0.06, 0.12), dark)
	_box(self, "Cable", Vector3(0.48, 0.81, -0.61), Vector3(0.025, 0.012, 0.38), black)
	_cylinder(self, "LampBase", Vector3(-0.83, 0.83, -0.88), 0.10, 0.04, dark)
	_cylinder(self, "LampStem", Vector3(-0.83, 1.02, -0.88), 0.018, 0.36, metal)
	var shade := _cylinder(self, "LampShade", Vector3(-0.83, 1.23, -0.88), 0.12, 0.14, _material(Color("c58b59"), true))
	(shade.mesh as CylinderMesh).top_radius = 0.065
	_cylinder(self, "LampGlow", Vector3(-0.83, 1.155, -0.88), 0.105, 0.012, amber)
	_light(self, "DeskLampLight", Vector3(-0.80, 1.20, -0.78), Color("ffbc78"), 1.1, 2.4)
	# Una taza baja da escala al escritorio y conserva libre la trayectoria de la lata.
	_cylinder(self, "Mug", Vector3(0.89, 0.862, -0.32), 0.048, 0.10, cream)
	_cylinder(self, "MugCoffee", Vector3(0.89, 0.914, -0.32), 0.038, 0.005, wood_trim)
	_box(self, "MugHandleTop", Vector3(0.949, 0.88, -0.32), Vector3(0.025, 0.012, 0.018), cream)
	_box(self, "MugHandleSide", Vector3(0.961, 0.859, -0.32), Vector3(0.012, 0.046, 0.018), cream)
	_box(self, "MugHandleBottom", Vector3(0.949, 0.838, -0.32), Vector3(0.025, 0.012, 0.018), cream)
	# Ventana lateral: el paisaje se dibuja apenas delante de la pared.
	_box(self, "WindowFrame", Vector3(-1.585, 1.65, -0.48), Vector3(0.06, 0.96, 1.12), wood)
	_box(self, "NightSky", Vector3(-1.545, 1.65, -0.48), Vector3(0.025, 0.82, 0.98), _material(Color("182039"), true))
	# Luna y estrellas forman parte del paisaje plano y usan materiales sin iluminar.
	_box(self, "Moon", Vector3(-1.525, 1.91, -0.78), Vector3(0.012, 0.10, 0.10), _material(Color("d8d9c4"), true))
	_box_batch(self, "Stars", Vector3(0.012, 0.018, 0.018), [Vector3(-1.525, 1.97, -0.55), Vector3(-1.525, 1.86, -0.20), Vector3(-1.525, 1.98, -0.06), Vector3(-1.525, 1.78, -0.91)], cool_glass)
	for z in [-0.85, -0.55, -0.25, -0.05]:
		_box(self, "DistantBuilding", Vector3(-1.525, 1.48, z), Vector3(0.02, 0.4, 0.20), _material(Color("293047"), true))
		for y in [1.40, 1.57]:
			_box(self, "BuildingWindow", Vector3(-1.51, y, z), Vector3(0.012, 0.045, 0.05), amber)
	_box(self, "KioskSign", Vector3(-1.50, 1.32, -0.24), Vector3(0.012, 0.09, 0.28), _material(Color("e1504d"), true))
	# Cruceta, alféizar y reflejo frío separan la ventana de la pared.
	_box(self, "WindowMullion", Vector3(-1.48, 1.65, -0.48), Vector3(0.05, 0.82, 0.035), wood)
	_box(self, "WindowSill", Vector3(-1.46, 1.20, -0.48), Vector3(0.20, 0.06, 1.14), wood)
	_box(self, "WindowGlint", Vector3(-1.475, 1.85, -0.78), Vector3(0.01, 0.22, 0.025), _material(Color("7085a4"), true))
	for y in [1.75, 1.85, 1.95, 2.05]:
		_box(self, "ShutterSlat", Vector3(-1.49, y, -0.48), Vector3(0.04, 0.065, 1.0), wood)
	# Afiches con figuras grandes, sin texto diminuto.
	_box(self, "FlagPoster", Vector3(-0.85, 1.87, -1.49), Vector3(0.55, 0.38, 0.025), blue)
	_box(self, "FlagStripe", Vector3(-0.85, 1.87, -1.47), Vector3(0.55, 0.12, 0.01), cream)
	_box(self, "GamePoster", Vector3(0.85, 1.90, -1.49), Vector3(0.42, 0.57, 0.025), dark)
	_box(self, "PosterMat", Vector3(0.85, 1.90, -1.474), Vector3(0.37, 0.52, 0.01), blue)
	_box(self, "PosterHorizon", Vector3(0.85, 1.76, -1.462), Vector3(0.37, 0.10, 0.01), dim_gold)
	_box(self, "GamePosterFigure", Vector3(0.85, 1.87, -1.452), Vector3(0.16, 0.30, 0.01), red)
	# Repisa en el sector derecho, visible al fondo sin tapar el monitor.
	_box(self, "WallShelf", Vector3(1.29, 1.54, -1.39), Vector3(0.52, 0.045, 0.23), wood_trim)
	_box(self, "ShelfBracket", Vector3(1.13, 1.46, -1.43), Vector3(0.035, 0.13, 0.12), wood_trim)
	_box(self, "ShelfBracket", Vector3(1.45, 1.46, -1.43), Vector3(0.035, 0.13, 0.12), wood_trim)
	_box(self, "BookBlue", Vector3(1.10, 1.67, -1.39), Vector3(0.055, 0.22, 0.13), blue)
	_box(self, "BookCream", Vector3(1.16, 1.65, -1.39), Vector3(0.055, 0.18, 0.13), cream)
	_box(self, "BookRed", Vector3(1.22, 1.66, -1.39), Vector3(0.045, 0.20, 0.13), red)
	var pot := _cylinder(self, "PlantPot", Vector3(1.42, 1.605, -1.39), 0.065, 0.11, dim_gold)
	(pot.mesh as CylinderMesh).top_radius = 0.075
	_box(self, "PlantStem", Vector3(1.42, 1.72, -1.39), Vector3(0.018, 0.18, 0.018), _material(Color("607448")))
	var leaf_mat := _material(Color("718852"))
	for i in range(4):
		var leaf := _box(self, "PlantLeaf", Vector3(1.42 + (0.045 if i % 2 == 0 else -0.045), 1.69 + i * 0.035, -1.39), Vector3(0.09, 0.025, 0.035), leaf_mat)
		leaf.rotation.z = (0.5 if i % 2 == 0 else -0.5)
	# Guirnalda cálida contrastada con el azul del monitor.
	_box(self, "GarlandWire", Vector3(0, 2.25, -1.47), Vector3(2.8, 0.018, 0.018), black)
	var bulb_colors := [Color("ff6c54"), Color("f6d878"), Color("72d9a0"), Color("7baafa")]
	for color_index in bulb_colors.size():
		var bulbs: Array = []
		for i in range(color_index, 15, bulb_colors.size()):
			bulbs.append(Vector3(-1.3 + i * 0.185, 2.21 - 0.06 * sin(float(i) * 0.8), -1.45))
		_box_batch(self, "GarlandBulbs", Vector3(0.055, 0.06, 0.03), bulbs, _material(bulb_colors[color_index], true))
	# Cama y objetos detrás y a la derecha de la silla.
	_box(self, "BedFrame", Vector3(1.13, 0.25, 0.62), Vector3(0.78, 0.25, 1.65), wood)
	_box(self, "Mattress", Vector3(1.13, 0.43, 0.62), Vector3(0.75, 0.18, 1.58), cream)
	_box(self, "MessyBlanket", Vector3(1.12, 0.54, 0.81), Vector3(0.76, 0.09, 1.05), blue).rotation.y = 0.08
	_box(self, "BlanketFold", Vector3(1.10, 0.595, 0.47), Vector3(0.69, 0.025, 0.09), _material(Color("496989"))).rotation.y = 0.08
	_box(self, "Pillow", Vector3(1.13, 0.56, -0.02), Vector3(0.55, 0.13, 0.3), cream).rotation.y = -0.12
	_box(self, "Clothes", Vector3(-0.90, 0.035, 0.75), Vector3(0.5, 0.06, 0.35), red).rotation.y = 0.35
	_box(self, "PizzaBox", Vector3(0.65, 0.06, 0.45), Vector3(0.40, 0.09, 0.40), _material(Color("b98d5b"))).rotation.y = 0.2
	_cylinder(self, "EmptyBottle", Vector3(-0.52, 0.12, 0.70), 0.045, 0.24, _material(Color("55735a"))).rotation.z = 1.4
	# El soporte inclina el rotor para que mire hacia el cuarto. Sus aspas están
	# en el plano XZ: room.gd anima fan.rotation.y y así giran sobre su eje.
	_cylinder(self, "FanBase", Vector3(-1.18, 0.04, 0.92), 0.18, 0.07, dark)
	_cylinder(self, "FanPole", Vector3(-1.18, 0.53, 0.92), 0.025, 0.95, metal)
	var fan_mount := Node3D.new()
	fan_mount.name = "FanMount"
	fan_mount.position = Vector3(-1.18, 1.04, 0.92)
	fan_mount.rotation.x = PI / 2.0
	add_child(fan_mount)
	fan = Node3D.new()
	fan.name = "Fan"
	fan_mount.add_child(fan)
	_cylinder(fan, "FanHub", Vector3.ZERO, 0.075, 0.09, metal)
	for i in range(3):
		var angle := float(i) * TAU / 3.0
		var blade := _box(fan, "FanBlade", Vector3(sin(angle), 0, cos(angle)) * 0.17, Vector3(0.10, 0.025, 0.32), metal)
		blade.rotation.y = angle
	# La rejilla queda fija; el rotor conserva su nodo y animación existentes.
	var guard := Node3D.new()
	guard.name = "FanGuard"
	guard.position = fan_mount.position + Vector3(0, 0, 0.055)
	add_child(guard)
	for i in range(8):
		var angle := float(i) * TAU / 8.0
		var wire := _box(guard, "GuardWire", Vector3(-sin(angle), cos(angle), 0) * 0.18, Vector3(0.012, 0.35, 0.012), dark)
		wire.rotation.z = angle
	_cylinder(self, "Ashtray", Vector3(-0.47, 0.82, -0.25), 0.13, 0.035, metal)
	for i in range(3):
		var butt := _cylinder(self, "CigaretteButt", Vector3(-0.52 + i * 0.05, 0.85, -0.25), 0.009, 0.07, cream)
		butt.rotation.z = PI / 2.0
	_box(self, "CigarettePack", Vector3(-0.68, 0.84, -0.21), Vector3(0.12, 0.045, 0.20), cream)
	_box(self, "PackStripe", Vector3(-0.68, 0.865, -0.21), Vector3(0.12, 0.006, 0.06), red)
	_box(self, "Lighter", Vector3(-0.51, 0.83, -0.13), Vector3(0.035, 0.025, 0.08), red)
	_box(self, "LighterCap", Vector3(-0.51, 0.833, -0.17), Vector3(0.036, 0.027, 0.018), metal)
	beer = Node3D.new()
	beer.name = "Beer"
	beer.position = Vector3(0.65, 0.81, -0.22)
	add_child(beer)
	_cylinder(beer, "Can", Vector3(0, 0.09, 0), 0.045, 0.18, _material(Color("c3a248")))
	_cylinder(beer, "CanBand", Vector3(0, 0.10, 0), 0.046, 0.045, red)
	_cylinder(beer, "CanRim", Vector3(0, 0.012, 0), 0.046, 0.012, metal)
	_cylinder(beer, "CanTop", Vector3(0, 0.181, 0), 0.042, 0.008, metal)
	_box(beer, "CanTab", Vector3(0, 0.187, 0), Vector3(0.018, 0.004, 0.032), dark)
	var skin := _material(Color("c88e70"))
	var sleeve := _material(Color("476a8c"))
	var beer_hand := Node3D.new()
	beer_hand.name = "Hand"
	beer.add_child(beer_hand)
	_box(beer_hand, "Palm", Vector3(0.045, 0.08, 0.035), Vector3(0.08, 0.10, 0.08), skin)
	_box(beer_hand, "Wrist", Vector3(0.09, 0.025, 0.08), Vector3(0.085, 0.08, 0.14), sleeve)
	_box(beer_hand, "Thumb", Vector3(-0.02, 0.105, 0.05), Vector3(0.04, 0.025, 0.035), skin)
	beer_hand.visible = false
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
	var cig_hand := Node3D.new()
	cig_hand.name = "Hand"
	cigarette.add_child(cig_hand)
	_box(cig_hand, "Palm", Vector3(0.035, -0.03, 0.01), Vector3(0.07, 0.075, 0.06), skin)
	_box(cig_hand, "Fingers", Vector3(0.01, 0.005, 0), Vector3(0.025, 0.065, 0.025), skin)
	_box(cig_hand, "Sleeve", Vector3(0.06, -0.055, 0.02), Vector3(0.055, 0.055, 0.06), sleeve)
	cig_hand.visible = false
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
	beer_drink = camera.transform * Transform3D(Basis.IDENTITY, Vector3(0.13, -0.24, -0.42))
	cig_smoke = camera.transform * Transform3D(Basis.from_euler(Vector3(-0.65, 0, -0.75)), Vector3(-0.15, -0.13, -0.45))
