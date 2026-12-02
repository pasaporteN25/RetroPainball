@tool
extends StaticBody2D
## Blanco abatible (drop target): al golpearlo baja y deja de chocar; un banco
## (`kernel_bank.gd`) lo vuelve a levantar. Tiene la misma interfaz que el standup
## (`hit`, `activated`, `set_activated`), así que lo maneja el mismo banco.

const InsertLamp := preload("res://scripts/fx/insert_lamp.gd")

## La bola lo golpeó y bajó.
signal hit

## Puntos del blanco; -1 = los de TableRules.drop_target_points. Leer `points` da el valor efectivo.
@export var points_override := -1
var points: int:
	get:
		return points_override if points_override >= 0 else GameState.active_rules().drop_target_points
@export var tint := Color("#e8c46a")
@export var size := Vector2(40.0, 16.0):
	set(value):
		size = value
		queue_redraw()
## Texto debajo del blanco (por ejemplo, el nombre de un sospechoso).
@export var label := ""

## Velocidad de la bajada y la subida (fracción por segundo).
const MOVE_SPEED := 7.0

## true mientras el blanco está abajo (bajado y sin chocar).
var activated := false
var _drop := 0.0
var _raise_pending := false
var _flash := 0.0


func _ready() -> void:
	set_process(false)
	set_physics_process(false)


func on_ball_contact(_ball: RigidBody2D, _state: PhysicsDirectBodyState2D, _point: Vector2) -> void:
	if not GameState.playing or activated:
		return
	_lower.call_deferred(true)


## Baja el blanco, suma puntos y avisa. Público para probarlo sin física.
func _lower(award := true) -> void:
	if activated:
		return
	activated = true
	_raise_pending = false
	_flash = 1.0
	_set_collision(false)
	set_process(true)
	if award:
		GameState.add_score(points, global_position)
		Settings.vibrate(8)
	hit.emit()


## Lo baja (true) o lo levanta (false). Al levantar espera a que no haya una bola encima.
func set_activated(value: bool) -> void:
	if value:
		_lower(false)
		return
	if not activated:
		return
	_raise_pending = true
	set_process(true)
	set_physics_process(true)


func _physics_process(_delta: float) -> void:
	if not _raise_pending:
		set_physics_process(false)
		return
	if _ball_overlaps():
		return
	_raise_pending = false
	activated = false
	_set_collision(true)
	set_physics_process(false)


func _ball_overlaps() -> bool:
	if Engine.is_editor_hint() or not is_inside_tree():
		return false
	var shape := RectangleShape2D.new()
	shape.size = size + Vector2(8.0, 8.0)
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
	_flash = maxf(0.0, _flash - delta * 2.85)
	var goal := 1.0 if activated else 0.0
	_drop = move_toward(_drop, goal, delta * MOVE_SPEED)
	queue_redraw()
	if _flash == 0.0 and is_equal_approx(_drop, goal):
		set_process(false)


func _draw() -> void:
	var half := size / 2.0
	var slot := Rect2(-half.x - 2.0, -half.y - 2.0, size.x + 4.0, size.y + 4.0)
	draw_rect(slot, Color("#09090d"))
	draw_rect(slot, Color(tint, 0.35), false, 1.2, true)
	var light := tint.lerp(Color.WHITE, _flash * 0.8)
	var rise := 1.0 - _drop
	if rise > 0.02:
		var plate := Rect2(-half.x, -half.y - 2.0 * rise, size.x, size.y)
		draw_rect(Rect2(plate.position + Vector2(2.0, 4.0 * rise), plate.size), Color(0.0, 0.0, 0.0, 0.5 * rise))
		draw_rect(plate, Color("#2a2a36").lerp(light.darkened(0.55), 1.0 - rise))
		draw_rect(plate, light, false, 1.6, true)
		draw_line(plate.position + Vector2(3.0, 3.0), plate.position + Vector2(size.x - 3.0, 3.0), Color(light, 0.8 * rise), 2.0, true)
	else:
		InsertLamp.draw(self, Vector2.ZERO, 3.0, tint, maxf(_flash, 0.75))
	if label != "":
		var font := ThemeDB.fallback_font
		draw_set_transform(Vector2.ZERO, -rotation)
		var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var at := Vector2(-width / 2.0, half.y + 18.0)
		draw_string_outline(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color("#09090d"))
		draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, light)
