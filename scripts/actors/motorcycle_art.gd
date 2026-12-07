extends RefCounted
## Vista lateral compartida por los motochorros y la entrada del jefe.

const CharSkin := preload("res://scripts/actors/skin.gd")
const INK := Color("16101e")
const RUBBER := Color("34363e")
const METAL := Color("68727e")
const CHROME := Color("c0c6cc")
const SEAT := Color("383440")
const MOTO_PAINT := Color("9b394b")
const BOSS_PAINT := Color("555575")


static func draw_bike(ci: CanvasItem, facing: int, wheel_angle: float, tint: Color, paint: Color) -> void:
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1))
	_wheel(ci, Vector2(-17, -8), wheel_angle)
	_wheel(ci, Vector2(19, -8), wheel_angle)
	# Basculante, chasis y suspensión delantera detrás del motor.
	_stroke(ci, Vector2(-17, -8), Vector2(-2, -10), METAL, 3)
	_stroke(ci, Vector2(-15, -13), Vector2(-11, -21), CHROME, 2)
	for y in [-18, -16, -14]:
		ci.draw_rect(Rect2(-15, y, 4, 1), INK)
	_stroke(ci, Vector2(8, -22), Vector2(19, -8), METAL, 4)
	_stroke(ci, Vector2(11, -21), Vector2(19, -8), CHROME, 2)
	_part(ci, [Vector2(12, -15), Vector2(15, -18), Vector2(21, -18),
		Vector2(26, -14), Vector2(27, -11), Vector2(20, -15), Vector2(15, -14)], paint * tint)
	# Bloque aleteado y cárter. Con el caño cromado le dan cuerpo a la parte baja.
	_part(ci, [Vector2(-8, -18), Vector2(3, -20), Vector2(8, -17), Vector2(7, -10),
		Vector2(3, -7), Vector2(-6, -7), Vector2(-9, -11)], METAL * tint)
	for y in [-17, -15, -13]:
		ci.draw_rect(Rect2(-4, y, 9, 1), CHROME * tint)
	ci.draw_circle(Vector2(-4, -11), 3.0, INK)
	ci.draw_circle(Vector2(-4, -11), 2.0, METAL * tint)
	_stroke(ci, Vector2(6, -15), Vector2(8, -9), METAL, 2)
	_stroke(ci, Vector2(8, -9), Vector2(-7, -8), CHROME, 2)
	_part(ci, [Vector2(-25, -13), Vector2(-22, -15), Vector2(-6, -10),
		Vector2(-5, -7), Vector2(-9, -6), Vector2(-25, -10)], METAL * tint)
	ci.draw_line(Vector2(-23, -13), Vector2(-9, -9), CHROME * tint)
	# Colín, asiento escalonado y tanque ancho con una franja pintada.
	_part(ci, [Vector2(-25, -21), Vector2(-12, -22), Vector2(-4, -20), Vector2(-10, -15),
		Vector2(-19, -15), Vector2(-23, -17)], paint.darkened(0.23) * tint)
	ci.draw_rect(Rect2(-25, -20, 4, 2), Color("ff6572") * tint)
	_part(ci, [Vector2(-23, -23), Vector2(-16, -24), Vector2(-11, -23),
		Vector2(-2, -23), Vector2(-2, -20), Vector2(-21, -20)], SEAT * tint)
	_part(ci, [Vector2(-7, -21), Vector2(-4, -25), Vector2(3, -27), Vector2(10, -25),
		Vector2(12, -21), Vector2(7, -18), Vector2(-2, -17)], paint * tint)
	ci.draw_line(Vector2(-1, -24), Vector2(7, -25), paint.lightened(0.36) * tint)
	ci.draw_line(Vector2(1, -19), Vector2(9, -22), Color("e4dbbd") * tint, 2.0)
	# Faro y manillar sobresalen del tanque aun con el piloto encima.
	_stroke(ci, Vector2(11, -21), Vector2(10, -28), METAL, 2)
	_stroke(ci, Vector2(10, -28), Vector2(14, -29), CHROME, 2)
	_part(ci, [Vector2(12, -25), Vector2(17, -25), Vector2(19, -23),
		Vector2(19, -20), Vector2(13, -20)], METAL * tint)
	ci.draw_rect(Rect2(16, -24, 3, 4), Color("ffe2a2") * tint)
	ci.draw_set_transform(Vector2.ZERO)


static func draw_rider(ci: CanvasItem, face_id: String, facing: int, tint: Color, jacket: Color) -> void:
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1))
	# Rodilla doblada sobre el tanque y pie apoyado en el pedal.
	_part(ci, [Vector2(-14, -26), Vector2(-8, -27), Vector2(3, -24), Vector2(4, -20),
		Vector2(-4, -13), Vector2(-7, -14), Vector2(-3, -22), Vector2(-14, -22)], Color("272b3b") * tint)
	ci.draw_line(Vector2(-11, -24), Vector2(1, -22), Color("71778e") * tint)
	_part(ci, [Vector2(-8, -15), Vector2(-3, -15), Vector2(1, -12), Vector2(-8, -11)], SEAT * tint)
	ci.draw_rect(Rect2(-7, -12, 7, 1), Color("c9c6c1") * tint)
	# Torso inclinado y brazo que llega al manillar.
	_part(ci, [Vector2(-14, -25), Vector2(-11, -32), Vector2(-5, -35),
		Vector2(4, -32), Vector2(-1, -26), Vector2(-8, -23)], jacket * tint)
	_stroke(ci, Vector2(0, -31), Vector2(5, -27), jacket.lightened(0.20) * tint, 4)
	_stroke(ci, Vector2(5, -27), Vector2(12, -28), jacket.lightened(0.20) * tint, 3)
	ci.draw_rect(Rect2(11, -29, 4, 3), Color("c78e72") * tint)
	var face := CharSkin.head(face_id)
	if face != null:
		ci.draw_texture(face, Vector2(1 - floorf(face.get_width() * 0.5), -30 - face.get_height()), tint)
	ci.draw_set_transform(Vector2.ZERO)


static func _wheel(ci: CanvasItem, hub: Vector2, angle: float) -> void:
	ci.draw_circle(hub, 8.0, INK)
	ci.draw_circle(hub, 6.9, RUBBER)
	ci.draw_circle(hub, 5.0, METAL)
	ci.draw_circle(hub, 4.0, INK)
	for i in range(3):
		var spoke := Vector2.from_angle(angle + float(i) * TAU / 6.0) * 4.0
		ci.draw_line(hub - spoke.round(), hub + spoke.round(), METAL)
	ci.draw_circle(hub, 2.0, CHROME)


static func _part(ci: CanvasItem, points: PackedVector2Array, color: Color) -> void:
	ci.draw_colored_polygon(points, color)
	ci.draw_polyline(points + PackedVector2Array([points[0]]), INK, 1.5)


static func _stroke(ci: CanvasItem, start: Vector2, end: Vector2, color: Color, width: int) -> void:
	ci.draw_line(start, end, INK, float(width + 2))
	ci.draw_line(start, end, color, float(width))
