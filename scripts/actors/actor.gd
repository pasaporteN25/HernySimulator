extends Node2D
## Base de todo lo que camina: posición en los pies, gravedad y plataformas de un solo sentido.

const GRAVITY := 720.0
const GROUND := 184.0
const CharSkin := preload("res://scripts/actors/skin.gd")

var world: Node2D
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var size := Vector2(14, 34)
var facing := 1
var on_ground := false
var drop_timer := 0.0
var flash := 0.0
var anim_t := 0.0
var removed := false

func hitbox() -> Rect2:
	return Rect2(pos.x - size.x / 2.0, pos.y - size.y, size.x, size.y)

func physics_move(delta: float) -> void:
	var prev_y := pos.y
	vel.y = minf(vel.y + GRAVITY * delta, 420.0)
	pos += vel * delta
	on_ground = false
	if vel.y >= 0.0:
		var floor_y: float = world.floor_below(pos.x, prev_y, pos.y, drop_timer > 0.0)
		if floor_y < INF:
			pos.y = floor_y
			vel.y = 0.0
			on_ground = true
	drop_timer -= delta

func sync() -> void:
	position = pos.round()
	queue_redraw()

func tint() -> Color:
	return Color(1.0, 0.45, 0.45) if flash > 0.0 else Color.WHITE
