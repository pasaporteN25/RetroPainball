@tool
extends StaticBody2D
## Pop bumper: cuando la bola lo toca la despide hacia afuera y suma puntos.

signal impact(strength: float, direction: Vector2)

const ScreenShake := preload("res://scripts/fx/screen_shake.gd")

@export var radius := 32.0:
	set(value):
		radius = value
		_rebuild()
@export var kick_speed := 1300.0
## Puntos de este bumper; -1 = los de TableRules.bumper_points de la mesa activa.
@export var points := -1
@export var color := Color("#ff6e5f"):
	set(value):
		color = value
		queue_redraw()
@export var cap_color := Color("#182830"):
	set(value):
		cap_color = value
		queue_redraw()

var _shape_node: CollisionShape2D
var _flash := 0.0
var _tangent_keep := 0.5
var _blink_time := 0.0
## Solo Drácula: tiempo de la llama del candelabro y el redibujado a ~15 Hz.
var _flame_time := 0.0
var _flame_redraw := 0.0
static var _flame_shape := PackedVector2Array()


func _ready() -> void:
	if not Engine.is_editor_hint():
		var mat := PhysicsMaterial.new()
		var phys := TablePhysics.active()
		mat.bounce = phys.bumper_bounce
		kick_speed = phys.bumper_kick_speed
		_tangent_keep = phys.bumper_tangent_keep
		physics_material_override = mat
	_rebuild()
	var alice_rules := get_node_or_null("../AliceRules")
	if alice_rules and not Engine.is_editor_hint():
		alice_rules.size_changed.connect(func(_state: int) -> void: queue_redraw())


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _shape_node == null:
		_shape_node = CollisionShape2D.new()
		add_child(_shape_node)
	var circle := CircleShape2D.new()
	circle.radius = radius
	_shape_node.shape = circle
	queue_redraw()


## Lo llama la bola desde su paso de física, al empezar el contacto.
func on_ball_contact(_ball: RigidBody2D, state: PhysicsDirectBodyState2D, _point: Vector2) -> void:
	var dir := (state.transform.origin - global_position).normalized()
	var v := state.linear_velocity
	var tangent := v - dir * v.dot(dir)
	state.linear_velocity = tangent * _tangent_keep + dir * kick_speed
	_flash = 1.0
	GameState.add_score.call_deferred(points if points >= 0 else GameState.active_rules().bumper_points, global_position)
	impact.emit.call_deferred(ScreenShake.contact_strength(state, self, dir), dir)
	Settings.vibrate(8)
	Sfx.play(&"bumper", randf_range(0.92, 1.08))


func _process(delta: float) -> void:
	if not Engine.is_editor_hint() and GameState.table_id == GameState.KERNEL_PANIC:
		var was_blinking := fmod(_blink_time, 5.1) < 0.15
		_blink_time += delta
		if was_blinking != (fmod(_blink_time, 5.1) < 0.15):
			queue_redraw()
	elif not Engine.is_editor_hint() and GameState.table_id == GameState.DRACULA:
		_flame_time += delta
		_flame_redraw += delta
		if _flame_redraw >= 1.0 / 15.0:
			_flame_redraw = 0.0
			queue_redraw()
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 3.5)
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint() and GameState.table_id == GameState.ALICIA:
		AliceVisuals.draw_mushroom(self, radius * _alice_scale(), _flash)
		return
	var light := color.lightened(0.14 + 0.64 * _flash)
	var bright_radius := radius * 0.85
	draw_circle(Vector2(4, 7), radius + 6.0, Color(0.01, 0.02, 0.03, 0.43), true, -1.0, true)
	draw_circle(Vector2(2, 3), radius + 3.0, Color("#101820"), true, -1.0, true)
	if _flash > 0.0:
		var wave_radius := radius + lerpf(4.0, 40.0, 1.0 - _flash)
		draw_arc(Vector2.ZERO, wave_radius, 0.0, TAU, 52, Color(light, 0.14 * _flash), 8.0, true)
		draw_arc(Vector2.ZERO, wave_radius, 0.0, TAU, 52, Color(light, 0.85 * _flash), 2.0, true)
	draw_circle(Vector2.ZERO, radius, Color("#081116"), true, -1.0, true)
	draw_circle(Vector2.ZERO, radius * 0.95, Color("#556b73"), true, -1.0, true)
	draw_circle(Vector2.ZERO, radius * 0.91, Color("#1b2c34"), true, -1.0, true)
	draw_circle(Vector2.ZERO, bright_radius, color.darkened(0.63), true, -1.0, true)
	draw_circle(Vector2.ZERO, radius * 0.68, Color("#0a171c"), true, -1.0, true)
	draw_circle(Vector2.ZERO, radius * 0.59, cap_color.lerp(color, _flash * 0.31), true, -1.0, true)
	draw_arc(Vector2.ZERO, radius * 0.94, 3.65, 5.68, 24, Color("#b2c6cc"), 1.7, true)
	for i in 6:
		var a := i * TAU / 6.0
		draw_arc(Vector2.ZERO, radius * 0.77, a - 0.35, a + 0.35, 9, Color(color, 0.25 + _flash * 0.55), radius * 0.18, true)
		draw_arc(Vector2.ZERO, radius * 0.78, a - 0.32, a + 0.32, 9, light, radius * 0.065, true)
	for i in 3:
		var angle := PI * 0.5 + i * TAU / 3.0
		var screw := Vector2.from_angle(angle) * (radius * 1.015)
		draw_circle(screw, 2.7, Color("#0d161c"), true, -1.0, true)
		draw_line(screw + Vector2(-1.2, -0.5), screw + Vector2(1.2, 0.5), Color("#adbdc1"), 1.0, true)

	if not Engine.is_editor_hint() and GameState.table_id == GameState.KERNEL_PANIC:
		_draw_daemon(light)
		return
	if not Engine.is_editor_hint() and GameState.table_id == GameState.DRACULA:
		_draw_candelabra(light)
		return
	var font := ThemeDB.fallback_font
	var font_size := maxi(8, roundi(radius * 0.47))
	var shown := points if points >= 0 or Engine.is_editor_hint() else GameState.active_rules().bumper_points
	var label := str(shown)
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := Vector2(-width * 0.5, (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5 - 1.0)
	draw_string(font, baseline, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, light)
	draw_line(Vector2(-5.0, radius * 0.32), Vector2(5.0, radius * 0.32), Color(light, 0.7), 1.0, true)


## Alicia: tamaño de dibujo del hongo según el tamaño de la regla. Solo es aspecto, la colisión no cambia.
func _alice_scale() -> float:
	var rules := get_node_or_null("../AliceRules")
	if rules == null:
		return 1.0
	var scales := GameState.active_rules().mushroom_draw_scale
	return scales[rules.size_state] if rules.size_state < scales.size() else 1.0


func _draw_daemon(light: Color) -> void:
	var bounce := -sin((1.0 - _flash) * PI) * radius * 0.12 if _flash > 0.0 else 0.0
	var c := Vector2(0, bounce)
	var ink := Color("#102d2c")
	var edge := Color("#69e4bc").lerp(light, _flash * 0.5)
	# A compact terminal creature inside the original bumper hardware.
	draw_circle(c, radius * 0.46, ink, true, -1.0, true)
	draw_arc(c, radius * 0.46, 0, TAU, 24, edge, 1.5, true)
	for side in [-1.0, 1.0]:
		draw_line(c + Vector2(side * radius * 0.27, -radius * 0.30), c + Vector2(side * radius * 0.40, -radius * 0.53), edge, 2.0, true)
		draw_circle(c + Vector2(side * radius * 0.40, -radius * 0.53), 2.0, edge)
		var h := 1.5 if fmod(_blink_time, 5.1) < 0.15 else 4.0 + _flash * 3.0
		draw_rect(Rect2(c + Vector2(side * radius * 0.18 - 2.0, -h * 0.5), Vector2(4.0 + _flash * 2.0, h)), edge)
	draw_line(c + Vector2(-4, radius * 0.23), c + Vector2(4, radius * 0.23), edge, 1.5)


func _draw_candelabra(light: Color) -> void:
	# Candelabro de tres brazos visto desde arriba: llamas que se mecen y se avivan con el golpe.
	if _flame_shape.is_empty():
		_flame_shape = PackedVector2Array([Vector2(0, -1.0), Vector2(0.55, -0.45), Vector2(0.4, 0.15),
			Vector2(0, 0.55), Vector2(-0.4, 0.15), Vector2(-0.55, -0.45)])
	var brass := Color("#c9a35a").lerp(Color.WHITE, _flash * 0.3)
	var wax := Color("#e9e1cf")
	var phase := global_position.x * 0.013 + global_position.y * 0.007
	draw_circle(Vector2.ZERO, radius * 0.22, brass.darkened(0.35), true, -1.0, true)
	draw_arc(Vector2.ZERO, radius * 0.22, 0, TAU, 16, brass, 1.5, true)
	for i in 3:
		var angle := -PI * 0.5 + i * TAU / 3.0
		var tip := Vector2.from_angle(angle) * radius * 0.34
		draw_line(Vector2.ZERO, tip, brass, 2.2, true)
		draw_circle(tip, radius * 0.115, brass.darkened(0.25), true, -1.0, true)
		draw_circle(tip, radius * 0.085, wax, true, -1.0, true)
		var sway := sin(_flame_time * 2.1 + phase + i * 2.0) * 0.5 + sin(_flame_time * 3.3 + phase * 1.7 + i) * 0.5
		var height := radius * (0.38 + 0.08 * sway + 0.22 * _flash)
		var base := tip + Vector2(0, -radius * 0.06)
		draw_circle(base + Vector2(0, -height * 0.5), height * (1.15 + _flash), Color(light, 0.1 + 0.12 * _flash), true, -1.0, true)
		draw_set_transform(base, sway * 0.16, Vector2(height * 0.62, height))
		draw_colored_polygon(_flame_shape, Color("#e0502f", 0.95))
		draw_set_transform(base + Vector2(0, -height * 0.04), sway * 0.2, Vector2(height * 0.36, height * 0.62))
		draw_colored_polygon(_flame_shape, Color("#f2b256"))
		draw_set_transform(base + Vector2(0, height * 0.05), 0.0, Vector2(height * 0.16, height * 0.3))
		draw_colored_polygon(_flame_shape, Color("#fff1c9"))
		draw_set_transform(Vector2.ZERO)
