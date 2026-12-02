@tool
extends Node2D
## Londres nocturno original, dibujado con geometría y halos suaves.

var _save_fraction := 0.0
var _rules: Node
var _seconds := -1

func _ready() -> void:
	_rules = get_node_or_null("../BakerRules")

func _process(_delta: float) -> void:
	if not _rules:
		return
	var seconds := ceili(_rules.accusation_left)
	if seconds != _seconds:
		_seconds = seconds
		queue_redraw()

func pulse_score() -> void:
	queue_redraw()

func set_ball_save_fraction(fraction: float) -> void:
	_save_fraction = clampf(fraction, 0.0, 1.0)
	queue_redraw()

## Pseudoaleatorio determinista (el arte no puede cambiar de un dibujo al siguiente).
func _rnd(i: int, salt: int) -> float:
	var h := (i * 73856093) ^ (salt * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _draw() -> void:
	_draw_sky()
	_draw_skyline()
	_draw_street()
	_draw_fog()
	_draw_lupa()
	_draw_red_string()
	_draw_lamps()
	_draw_texts()


## Cielo de noche: bandas que se aclaran hacia el horizonte, luna velada y estrellas.
func _draw_sky() -> void:
	var top := Color("#080e15")
	var low := Color("#1d3040")
	for i in 24:
		var t := float(i) / 23.0
		draw_rect(Rect2(16, 126 + i * 15.0, 692, 16), top.lerp(low, t * t))
	draw_rect(Rect2(16, 486, 692, 1314), Color("#0f1a24"))
	for i in 40:
		var at := Vector2(40 + _rnd(i, 1) * 630.0, 140 + _rnd(i, 2) * 200.0)
		draw_circle(at, 0.9 + _rnd(i, 3) * 0.8, Color(0.95, 0.92, 0.8, 0.25 + _rnd(i, 4) * 0.4))
	var moon := Vector2(560, 240)
	for r in [70.0, 52.0, 38.0]:
		draw_circle(moon, r, Color(0.93, 0.9, 0.78, 0.03))
	draw_circle(moon, 24.0, Color("#e6dcbc"))
	draw_circle(moon + Vector2(9, -5), 22.0, Color("#1b2c3b"))


## Dos capas de edificios, una torre del reloj, chimeneas con humo y ventanas encendidas.
func _draw_skyline() -> void:
	var base := 430.0
	for i in 9:
		var x := 16.0 + i * 78.0
		var h := 120.0 + _rnd(i, 5) * 80.0
		draw_rect(Rect2(x, base - h, 80, h), Color("#142330"))
		var roof := PackedVector2Array([Vector2(x - 2, base - h), Vector2(x + 40, base - h - 22 - _rnd(i, 6) * 14.0), Vector2(x + 82, base - h)])
		draw_colored_polygon(roof, Color("#101c27"))
	# Torre del reloj (genérica, a la derecha, detrás del cartel).
	var tower := Rect2(590, 250, 46, 180)
	draw_rect(tower, Color("#0f1a24"))
	draw_colored_polygon(PackedVector2Array([Vector2(586, 250), Vector2(613, 205), Vector2(640, 250)]), Color("#0c151e"))
	draw_circle(Vector2(613, 285), 14.0, Color("#d8c690", 0.8))
	draw_arc(Vector2(613, 285), 14.0, 0.0, TAU, 20, Color("#2a3a46"), 1.6, true)
	draw_line(Vector2(613, 285), Vector2(613, 276), Color("#2a3a46"), 1.6, true)
	draw_line(Vector2(613, 285), Vector2(620, 288), Color("#2a3a46"), 1.6, true)
	for i in 9:
		var x := 16.0 + i * 78.0 + 6.0
		var h := 80.0 + _rnd(i, 7) * 90.0
		draw_rect(Rect2(x, base - h, 66, h), Color("#1a2c3b"))
		for row in int(h / 26.0):
			for col in 3:
				var lit := _rnd(i * 31 + row * 7 + col, 8)
				if lit > 0.5:
					var warm := Color(0.95, 0.72, 0.36, 0.55 if lit > 0.8 else 0.28)
					draw_rect(Rect2(x + 9 + col * 19, base - h + 12 + row * 26.0, 8, 12), warm)
		if _rnd(i, 9) > 0.55:
			var chim := Vector2(x + 48, base - h)
			draw_rect(Rect2(chim.x, chim.y - 20, 8, 20), Color("#0e1821"))
			for k in 3:
				draw_circle(chim + Vector2(4 + k * 4.0, -28 - k * 14.0), 7.0 + k * 3.0, Color(0.7, 0.75, 0.78, 0.07 - k * 0.018))


## Adoquines con perspectiva, muy tenues para no competir con la bola.
func _draw_street() -> void:
	var y := 440.0
	var row := 0
	while y < 1340.0:
		var gap := 16.0 + (y - 440.0) * 0.03
		var wide := 30.0 + (y - 440.0) * 0.045
		var x := 16.0 - (wide * 0.5 if row % 2 == 1 else 0.0)
		while x < 708.0:
			var shade := 0.025 + _rnd(row * 53 + int(x), 10) * 0.025
			draw_rect(Rect2(x + 1, y + 1, wide - 2, gap - 2), Color(0.7, 0.78, 0.82, shade), false, 1.0)
			x += wide
		y += gap
		row += 1


## Niebla: bandas translúcidas que cruzan la mesa, más densas abajo del horizonte.
func _draw_fog() -> void:
	for i in 7:
		var y := 450.0 + i * 120.0
		var shift := _rnd(i, 11) * 80.0 - 40.0
		draw_line(Vector2(30 + shift, y), Vector2(690 + shift, y - 22), Color(0.7, 0.76, 0.8, 0.045), 34.0 + _rnd(i, 12) * 18.0, true)


## El saucer de Scotland Yard es la lente de una lupa: aro de latón y mango.
func _draw_lupa() -> void:
	var c := Vector2(336, 340)
	draw_arc(c, 38.0, 0.0, TAU, 40, Color(0.78, 0.62, 0.3, 0.9), 4.0, true)
	draw_arc(c, 43.0, 0.0, TAU, 40, Color(0.78, 0.62, 0.3, 0.25), 6.0, true)
	var dir := Vector2(0.7, 0.7).normalized()
	draw_line(c + dir * 42.0, c + dir * 88.0, Color("#5b4426"), 9.0, true)
	draw_line(c + dir * 42.0, c + dir * 88.0, Color("#a9843f"), 3.0, true)
	draw_circle(c + dir * 90.0, 6.0, Color("#a9843f"))
	draw_arc(c, 31.0, 3.6, 4.9, 12, Color(1, 1, 1, 0.22), 2.0, true)


## Hilo rojo del tablero de pistas entre los cuatro sospechosos, con chinches.
func _draw_red_string() -> void:
	var xs := [170.0, 280.0, 390.0, 500.0]
	var string_color := Color(0.78, 0.2, 0.22, 0.5)
	for i in 3:
		draw_line(Vector2(xs[i], 462), Vector2(xs[i + 1], 462), string_color, 1.6, true)
	for x in xs:
		draw_circle(Vector2(x, 462), 3.4, Color("#c9433f"))
		draw_circle(Vector2(x - 1, 461), 1.2, Color(1, 1, 1, 0.6))


## Farolas de gas a los lados con su halo.
func _draw_lamps() -> void:
	for x in [95.0, 577.0]:
		var top := Vector2(x, 660.0)
		for radius in [70.0, 50.0, 34.0, 20.0]:
			draw_circle(top, radius, Color(1.0, 0.72, 0.3, 0.03))
		draw_line(Vector2(x, 800), Vector2(x, 672), Color("#2a2418"), 8.0, true)
		draw_line(Vector2(x, 800), Vector2(x, 672), Color("#88754f"), 3.0, true)
		draw_rect(Rect2(x - 9, 790, 18, 8), Color("#5b4426"))
		draw_colored_polygon(PackedVector2Array([top + Vector2(-9, 12), top + Vector2(9, 12), top + Vector2(12, -6), top + Vector2(-12, -6)]), Color("#2a2418"))
		draw_colored_polygon(PackedVector2Array([top + Vector2(-6, 9), top + Vector2(6, 9), top + Vector2(8, -3), top + Vector2(-8, -3)]), Color("#f1cf8a"))
		draw_colored_polygon(PackedVector2Array([top + Vector2(-14, -6), top + Vector2(14, -6), top + Vector2(0, -18)]), Color("#3b3020"))


func _draw_texts() -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(154, 258), "BAKER STREET", HORIZONTAL_ALIGNMENT_CENTER, 364, 37, 6, Color("#0a1118"))
	draw_string(font, Vector2(154, 258), "BAKER STREET", HORIZONTAL_ALIGNMENT_CENTER, 364, 37, Color("#e9d5aa"))
	draw_string(font, Vector2(206, 284), "EL EXPEDIENTE DE 221B", HORIZONTAL_ALIGNMENT_CENTER, 260, 16, Color("#c6a76c"))
	draw_string_outline(font, Vector2(226, 408), "SCOTLAND YARD", HORIZONTAL_ALIGNMENT_CENTER, 220, 15, 5, Color("#0a1118"))
	draw_string(font, Vector2(226, 408), "SCOTLAND YARD", HORIZONTAL_ALIGNMENT_CENTER, 220, 15, Color("#d9c59c"))
	draw_string_outline(font, Vector2(372, 590), "EVIDENCIA", HORIZONTAL_ALIGNMENT_CENTER, 140, 13, 4, Color("#0a1118"))
	draw_string(font, Vector2(372, 590), "EVIDENCIA", HORIZONTAL_ALIGNMENT_CENTER, 140, 13, Color("#c6a76c"))
	if _rules and _seconds > 0:
		draw_string_outline(font, Vector2(200, 451), "ACUSÁ EN %d s" % _seconds, HORIZONTAL_ALIGNMENT_CENTER, 272, 22, 6, Color("#0a1118"))
		draw_string(font, Vector2(200, 451), "ACUSÁ EN %d s" % _seconds, HORIZONTAL_ALIGNMENT_CENTER, 272, 22, Color("#f4d695"))
	if _save_fraction > 0.0:
		draw_arc(Vector2(336, 1155), 23, -PI / 2, -PI / 2 + TAU * _save_fraction, 24, Color("#e8c786"), 3.0, true)
