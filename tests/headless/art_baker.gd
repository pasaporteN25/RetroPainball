extends SceneTree
## Tarjeta y arte de Baker Street (A-08 / S-08): dibujan sin errores y sin nodos huérfanos.

const Card := preload("res://scripts/ui/baker_card.gd")
const Art := preload("res://scripts/table/baker_art.gd")

class CardControl extends Control:
	func _draw() -> void:
		Card.draw(self, Rect2(0, 0, 400, 200))
		Card.draw(self, Rect2(0, 0, 300, 220))
		Card.draw(self, Rect2(10, 10, 120, 60))

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var card := CardControl.new()
	root.add_child(card)
	var parent := Node2D.new()
	root.add_child(parent)
	var art := Art.new()
	parent.add_child(art)
	art.pulse_score()
	art.set_ball_save_fraction(2.0)
	_check(art._save_fraction == 1.0, "el arte acota la fracción del salvabolas")
	card.queue_redraw()
	await process_frame
	await process_frame
	var card_ref: WeakRef = weakref(card)
	var art_ref: WeakRef = weakref(art)
	card.queue_free()
	parent.queue_free()
	await process_frame
	_check(card_ref.get_ref() == null and art_ref.get_ref() == null, "tarjeta y arte liberados")
	_check(Card._rnd(3, 5) == Card._rnd(3, 5), "el pseudoaleatorio es determinista")
	print("Arte Baker Street: %d fallos" % failures)
	quit(1 if failures else 0)


func _check(ok: bool, message: String) -> void:
	print(("OK: " if ok else "FALLÓ: ") + message)
	if not ok:
		failures += 1
