extends Node
## Entrada abstracta por "fuente": dos mitades de teclado, hasta 4 joysticks y bots.
## Cada jugador queda asociado a la fuente con la que se sumó.

const ACTIONS := ["left", "right", "up", "down", "fire", "jump", "grenade", "weapon_next", "start"]
const STICK_DEADZONE := 0.45

## Teclas físicas (posición QWERTY), así andan igual en teclado latinoamericano.
const KEYS := {
	"kb1": {
		"left": [KEY_A], "right": [KEY_D], "up": [KEY_W], "down": [KEY_S],
		"fire": [KEY_J, KEY_F], "jump": [KEY_K, KEY_SPACE, KEY_G], "grenade": [KEY_L, KEY_H],
		"weapon_next": [KEY_Q],
		"start": [KEY_ENTER],
	},
	"kb2": {
		"left": [KEY_LEFT], "right": [KEY_RIGHT], "up": [KEY_UP], "down": [KEY_DOWN],
		"fire": [KEY_COMMA, KEY_Z, KEY_KP_1], "jump": [KEY_PERIOD, KEY_X, KEY_KP_2],
		"grenade": [KEY_SLASH, KEY_C, KEY_KP_3], "weapon_next": [KEY_PAGEUP],
		"start": [KEY_KP_ENTER],
	},
}

var bots: Dictionary = {}  # "bot0" -> {accion: bool}
var _now: Dictionary = {}
var _prev: Dictionary = {}

func _ready() -> void:
	process_physics_priority = -100

func _physics_process(_delta: float) -> void:
	_prev = _now
	_now = {}
	for source: String in sources():
		_now[source] = _read(source)

func sources() -> Array:
	var list: Array = ["kb1", "kb2"]
	for id in Input.get_connected_joypads():
		list.append("pad%d" % id)
	list.append_array(bots.keys())
	return list

func held(source: String, action: String) -> bool:
	return _now.get(source, {}).get(action, false)

func pressed(source: String, action: String) -> bool:
	return held(source, action) and not _prev.get(source, {}).get(action, false)

## ¿Esta fuente apretó algo que sirve para sumarse o confirmar?
func confirm_pressed(source: String) -> bool:
	return pressed(source, "fire") or pressed(source, "start")

func label(source: String) -> String:
	if source.begins_with("kb"):
		return "TECLADO WASD" if source == "kb1" else "TECLADO FLECHAS"
	if source.begins_with("pad"):
		return "JOYSTICK %d" % (source.substr(3).to_int() + 1)
	return "BOT"

func _read(source: String) -> Dictionary:
	var state := {}
	if source.begins_with("bot"):
		return bots[source].duplicate()
	if source.begins_with("kb"):
		for action: String in ACTIONS:
			for key: int in KEYS[source][action]:
				if Input.is_physical_key_pressed(key):
					state[action] = true
		return state
	var id := source.substr(3).to_int()
	var x := Input.get_joy_axis(id, JOY_AXIS_LEFT_X)
	var y := Input.get_joy_axis(id, JOY_AXIS_LEFT_Y)
	state.left = x < -STICK_DEADZONE or Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_LEFT)
	state.right = x > STICK_DEADZONE or Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_RIGHT)
	state.up = y < -0.6 or Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_UP)
	state.down = y > 0.6 or Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_DOWN)
	state.jump = Input.is_joy_button_pressed(id, JOY_BUTTON_A)
	state.fire = Input.is_joy_button_pressed(id, JOY_BUTTON_X) or Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT) > 0.5
	state.grenade = Input.is_joy_button_pressed(id, JOY_BUTTON_B) or Input.is_joy_button_pressed(id, JOY_BUTTON_Y) \
		or Input.is_joy_button_pressed(id, JOY_BUTTON_RIGHT_SHOULDER)
	state.weapon_next = Input.is_joy_button_pressed(id, JOY_BUTTON_LEFT_SHOULDER)
	state.start = Input.is_joy_button_pressed(id, JOY_BUTTON_START)
	return state
