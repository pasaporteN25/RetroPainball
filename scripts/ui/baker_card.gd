extends RefCounted
## Póster original de Baker Street para el selector.

static func draw(canvas: CanvasItem, rect: Rect2) -> void:
	canvas.draw_rect(rect, Color("#101b25"))
	var u := rect.size / Vector2(192, 224)
	for i in 7:
		var x := i * 31.0
		var h := 60.0 + (i % 3) * 17.0
		canvas.draw_rect(Rect2(rect.position + Vector2(x, 194 - h) * u, Vector2(26, h) * u), Color("#263643"))
		for row in 3:
			canvas.draw_rect(Rect2(rect.position + Vector2(x + 8, 148 + row * 14) * u, Vector2(5, 7) * u), Color("#b99a61"))
	canvas.draw_circle(rect.position + Vector2(96, 99) * u, 30.0 * u.x, Color("#c4a56b"), false, 3.0 * u.x, true)
	canvas.draw_line(rect.position + Vector2(116, 120) * u, rect.position + Vector2(146, 151) * u, Color("#c4a56b"), 6.0 * u.x, true)
	canvas.draw_string(ThemeDB.fallback_font, rect.position + Vector2(10, 36) * u, "BAKER STREET", HORIZONTAL_ALIGNMENT_CENTER, 172 * u.x, maxi(10, int(19 * u.x)), Color("#f0dfb9"))
	canvas.draw_string(ThemeDB.fallback_font, rect.position + Vector2(10, 57) * u, "EL EXPEDIENTE DE 221B", HORIZONTAL_ALIGNMENT_CENTER, 172 * u.x, maxi(8, int(10 * u.x)), Color("#cfb881"))
