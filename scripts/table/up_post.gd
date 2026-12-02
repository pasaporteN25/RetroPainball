@tool
extends StaticBody2D
## Poste que sube y baja (up-post). Cierra el hueco entre los flippers por un rato como
## premio: la bola que baja por el centro rebota en él y vuelve a los flippers.
## Sube cuando el nodo de `trigger` emite `completed`; baja al pasar el tiempo o al perder la bola.

## Nodo que, al emitir `completed`, sube el poste (por ejemplo, un banco de blancos).
@export var trigger: NodePath
## Segundos arriba; -1 = TableRules.up_post_seconds. Leer `seconds` da el valor efectivo.
@export var seconds_override := -1.0
var seconds: float:
	get:
		return seconds_override if seconds_override >= 0.0 else GameState.active_rules().up_post_seconds
@export var radius := 10.0:
	set(value):
		radius = value
		queue_redraw()
@export var tint := Color("#e8c46a")

## Segundos finales en los que el poste parpadea avisando que baja.
const WARNING := 3.0

var is_up := false
var _left := 0.0
var _raise_pending := false
var _clock := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_set_collision(false)
	GameState.ball_lost.connect(lower)
	GameState.game_started.connect(lower)
	var node := get_node_or_null(trigger)
	if node != null and node.has_signal("completed"):
		node.completed.connect(func(_award: int) -> void: raise())


## Sube el poste por `seconds` (si ya estaba arriba, renueva el tiempo).
func raise() -> void:
	if not GameState.playing:
		return
	_left = seconds
	if is_up:
		return
	_raise_pending = true
	set_process(true)
	set_physics_process(true)


func lower() -> void:
	_raise_pending = false
	_left = 0.0
	if is_up:
		is_up = false
		_set_collision(false)
		queue_redraw()


func _physics_process(_delta: float) -> void:
	if not _raise_pending:
		set_physics_process(false)
		return
	if _ball_overlaps():
		return
	_raise_pending = false
	is_up = true
	_set_collision(true)
	GameState.say("POSTE ARRIBA")
	queue_redraw()


func _ball_overlaps() -> bool:
	if not is_inside_tree():
		return false
	var shape := CircleShape2D.new()
	shape.radius = radius + 6.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = global_transform
	query.collision_mask = 2
	return not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _set_collision(enabled: bool) -> void:
	for child in get_children():
		if child is CollisionShape2D:
			(child as CollisionShape2D).set_deferred("disabled", not enabled)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_clock += delta
	if is_up:
		_left -= delta
		if _left <= 0.0:
			lower()
	queue_redraw()
	if not is_up and not _raise_pending:
		set_process(false)


func _draw() -> void:
	var blink := is_up and _left < WARNING and fmod(_clock, 0.4) > 0.2
	draw_circle(Vector2.ZERO, radius + 3.0, Color("#09090d"))
	if is_up:
		var c := tint.lightened(0.5) if blink else tint
		draw_circle(Vector2(1.5, 3.0), radius, Color(0, 0, 0, 0.5))
		draw_circle(Vector2.ZERO, radius, c.darkened(0.45))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, c, 2.0, true)
		draw_circle(Vector2(-2.5, -3.0), radius * 0.28, Color(1, 1, 1, 0.7))
	else:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color(tint, 0.35), 1.4, true)
