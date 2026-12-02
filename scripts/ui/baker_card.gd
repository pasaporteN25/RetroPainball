extends RefCounted
## Tarjeta de Baker Street (A-08 / S-08): noche de Londres con el skyline, la torre del reloj,
## una farola de gas y la lupa sobre el expediente. Original, sin nada de adaptaciones.
## Mismo contrato que las otras tarjetas: `draw(card, rect)` dibuja dentro de `rect`.

const INK := Color("#0b121a")
const NIGHT := Color("#16222e")
const HOUSE := Color("#263643")
const WINDOW := Color("#e0b25f")
const BRASS := Color("#c4a56b")
const PAPER := Color("#ece2c8")
const RED := Color("#bb3940")


## Pseudoaleatorio determinista: la tarjeta se ve igual en cada dibujo.
static func _rnd(i: int, salt: int) -> float:
	var h := (i * 73856093) ^ (salt * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


static func draw(card: Control, rect: Rect2) -> void:
	var k := minf(rect.size.x / 400.0, rect.size.y / 200.0)
	var bands := 14
	for i in bands:
		var t := float(i) / float(bands - 1)
		card.draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y * float(i) / bands, rect.size.x,
			rect.size.y / bands + 1.0), INK.lerp(Color("#243a4b"), t * t))
	for i in 18:
		var p := rect.position + Vector2(_rnd(i, 1) * rect.size.x, _rnd(i, 2) * rect.size.y * 0.45)
		card.draw_circle(p, 0.9 + _rnd(i, 3), Color(PAPER, 0.25 + _rnd(i, 4) * 0.4))
	# Luna con halo.
	var moon := rect.position + Vector2(rect.size.x * 0.82, rect.size.y * 0.22)
	for i in 3:
		card.draw_circle(moon, (46 - i * 12) * k, Color(PAPER, 0.03 + i * 0.012), true, -1.0, true)
	card.draw_circle(moon, 17 * k, Color(PAPER, 0.92), true, -1.0, true)
	card.draw_circle(moon + Vector2(7, -3) * k, 15 * k, Color("#1d2f3d"), true, -1.0, true)
	# Skyline con ventanas.
	var ground := rect.end.y - 34.0 * k
	var count := 11
	for i in count:
		var w := rect.size.x / count
		var x := rect.position.x + i * w
		var h := (50.0 + _rnd(i, 5) * 56.0) * k
		card.draw_rect(Rect2(x, ground - h, w + 1.0, h), HOUSE.darkened(0.15 * float(i % 2)))
		card.draw_colored_polygon(PackedVector2Array([Vector2(x - 1, ground - h), Vector2(x + w * 0.5, ground - h - 12 * k),
			Vector2(x + w + 1, ground - h)]), HOUSE.darkened(0.35))
		for row in int(h / (16.0 * k)):
			for col in 2:
				if _rnd(i * 17 + row * 3 + col, 6) > 0.5:
					card.draw_rect(Rect2(x + w * (0.22 + col * 0.4), ground - h + (8.0 + row * 16.0) * k, 5.0 * k, 8.0 * k), Color(WINDOW, 0.7))
	# Torre del reloj.
	var tx := rect.position.x + rect.size.x * 0.9
	card.draw_rect(Rect2(tx - 12 * k, ground - 120 * k, 24 * k, 120 * k), Color("#0f1a24"))
	card.draw_colored_polygon(PackedVector2Array([Vector2(tx - 15 * k, ground - 120 * k), Vector2(tx, ground - 146 * k),
		Vector2(tx + 15 * k, ground - 120 * k)]), Color("#0c151e"))
	card.draw_circle(Vector2(tx, ground - 96 * k), 8 * k, Color(WINDOW, 0.85), true, -1.0, true)
	# Calle y niebla.
	card.draw_rect(Rect2(rect.position.x, ground, rect.size.x, rect.end.y - ground), Color("#0a1118"))
	for i in 3:
		card.draw_line(Vector2(rect.position.x, ground - (4 + i * 10) * k), Vector2(rect.end.x, ground - (12 + i * 10) * k),
			Color(0.72, 0.78, 0.82, 0.07), 10.0 * k, true)
	# Farola de gas a la izquierda.
	var lamp := rect.position + Vector2(rect.size.x * 0.12, ground - rect.position.y - 58.0 * k)
	for r in [34.0, 22.0, 12.0]:
		card.draw_circle(lamp, r * k, Color(WINDOW, 0.05), true, -1.0, true)
	card.draw_line(lamp + Vector2(0, 8 * k), Vector2(lamp.x, ground + 6 * k), BRASS.darkened(0.4), 3.0 * k, true)
	card.draw_rect(Rect2(lamp + Vector2(-5, -6) * k, Vector2(10, 14) * k), Color(WINDOW, 0.95))
	card.draw_rect(Rect2(lamp + Vector2(-7, -8) * k, Vector2(14, 16) * k), BRASS.darkened(0.45), false, 1.5 * k)
	# La lupa sobre el expediente, al centro.
	var c := rect.get_center() + Vector2(-10, -6) * k
	card.draw_circle(c, 38 * k, Color(INK, 0.55), true, -1.0, true)
	card.draw_arc(c, 38 * k, 0.0, TAU, 40, BRASS, 4.0 * k, true)
	card.draw_line(c + Vector2(27, 27) * k, c + Vector2(66, 66) * k, BRASS.darkened(0.45), 9.0 * k, true)
	card.draw_line(c + Vector2(27, 27) * k, c + Vector2(66, 66) * k, BRASS, 3.0 * k, true)
	card.draw_rect(Rect2(c + Vector2(-14, -16) * k, Vector2(28, 28) * k), Color(WINDOW, 0.9))
	card.draw_line(c + Vector2(0, -16) * k, c + Vector2(0, 12) * k, HOUSE, 2.0 * k)
	card.draw_line(c + Vector2(-14, -2) * k, c + Vector2(14, -2) * k, HOUSE, 2.0 * k)
	card.draw_arc(c, 30 * k, 3.6, 4.8, 10, Color(PAPER, 0.3), 2.0 * k, true)
	# Hilo rojo con chinches hacia la farola y la torre.
	card.draw_line(c + Vector2(-38, 0) * k, lamp, Color(RED, 0.6), 1.5 * k, true)
	card.draw_circle(c + Vector2(-38, 0) * k, 3.0 * k, RED, true, -1.0, true)
	card.draw_circle(lamp + Vector2(0, -8 * k), 3.0 * k, RED, true, -1.0, true)
	# Filete interior y esquinas.
	card.draw_rect(rect.grow(-5.0), Color(BRASS, 0.35), false, 1.0)
	for corner in [rect.position + Vector2(10, 10), Vector2(rect.end.x - 10, rect.position.y + 10),
			Vector2(rect.position.x + 10, rect.end.y - 10), rect.end - Vector2(10, 10)]:
		card.draw_colored_polygon(PackedVector2Array([corner + Vector2(0, -4), corner + Vector2(4, 0),
			corner + Vector2(0, 4), corner + Vector2(-4, 0)]), Color(RED, 0.85))
