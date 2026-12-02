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
	_save_fraction = fraction
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(16, 126, 692, 1674), Color("#101b25"))
	for i in 8:
		var x := 20.0 + i * 83.0
		var height := 90.0 + (i % 3) * 38.0
		draw_rect(Rect2(x, 410.0 - height, 74, height), Color("#182631"))
		for row in 3:
			for col in 2:
				draw_rect(Rect2(x + 15 + col * 30, 335 + row * 23, 7, 10), Color(0.9, 0.69, 0.35, 0.35))
	for y in [480, 720, 970]:
		draw_line(Vector2(40, y), Vector2(630, y - 18), Color(0.66, 0.74, 0.76, 0.06), 24.0, true)
	for x in [95, 577]:
		draw_line(Vector2(x, 680), Vector2(x, 800), Color("#88754f"), 4.0)
		for radius in [40.0, 28.0, 16.0]:
			draw_circle(Vector2(x, 675), radius, Color(1.0, 0.72, 0.3, 0.035))
		draw_circle(Vector2(x, 675), 8.0, Color("#e8c786"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(154, 282), "BAKER STREET", HORIZONTAL_ALIGNMENT_CENTER, 364, 37, Color("#e9d5aa"))
	draw_string(font, Vector2(206, 310), "EL EXPEDIENTE DE 221B", HORIZONTAL_ALIGNMENT_CENTER, 260, 16, Color("#c6a76c"))
	draw_string(font, Vector2(226, 390), "SCOTLAND YARD", HORIZONTAL_ALIGNMENT_CENTER, 220, 15, Color("#d9c59c"))
	draw_string(font, Vector2(490, 573), "EVIDENCIA", HORIZONTAL_ALIGNMENT_CENTER, 140, 13, Color("#c6a76c"))
	if _rules and _seconds > 0:
		draw_string(font, Vector2(200, 451), "ACUSÁ EN %d s" % _seconds, HORIZONTAL_ALIGNMENT_CENTER, 272, 22, Color("#f4d695"))
	if _save_fraction > 0.0:
		draw_arc(Vector2(336, 1155), 23, -PI / 2, -PI / 2 + TAU * _save_fraction, 24, Color("#e8c786"), 3.0, true)
