extends SceneTree
## Banco de blancos abatibles de Alicia: bajan al golpearlos, pagan al completar y se levantan.

const PATH := "res://scenes/alicia.tscn"
var _checks := 0
var _errors := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game := root.get_node("GameState")
	if not _check(change_scene_to_file(PATH) == OK, "abre Alicia"):
		_finish()
		return
	await scene_changed
	await create_timer(0.6).timeout
	var table := current_scene.get_node("Table")
	var bank := table.get_node("DropBank")
	var targets: Array = [table.get_node("Drop0"), table.get_node("Drop1"), table.get_node("Drop2")]
	var completions := []
	bank.completed.connect(func(award: int) -> void: completions.append(award))
	var shape := (targets[0] as Node).get_node("Shape") as CollisionShape2D
	_check(not shape.disabled and not targets[0].activated, "arranca levantado y con colisión")
	var before: int = game.score
	targets[0].on_ball_contact(null, null, Vector2.ZERO)
	await create_timer(0.2).timeout
	_check(targets[0].activated and shape.disabled, "al golpearlo baja y deja de chocar")
	_check(game.score >= before + 300, "paga los puntos del blanco")
	targets[0].on_ball_contact(null, null, Vector2.ZERO)
	await create_timer(0.1).timeout
	_check(game.score < before + 700, "uno ya bajado no paga otra vez")
	targets[1].on_ball_contact(null, null, Vector2.ZERO)
	await create_timer(0.1).timeout
	_check(completions.is_empty(), "con 2 de 3 el banco no se completa")
	targets[2].on_ball_contact(null, null, Vector2.ZERO)
	await create_timer(0.6).timeout
	_check(completions.size() == 1, "al bajar los 3 el banco paga una vez")
	var all_up := true
	for t in targets:
		all_up = all_up and not t.activated and not (t.get_node("Shape") as CollisionShape2D).disabled
	_check(all_up, "al completar se levantan los 3")
	# Con una bola encima no se levanta hasta que se libere.
	var ball := table.get_node("Balls").get_child(0) as RigidBody2D
	targets[1].on_ball_contact(null, null, Vector2.ZERO)
	await create_timer(0.2).timeout
	ball.freeze = true
	ball.global_position = targets[1].global_position
	await physics_frame
	targets[1].set_activated(false)
	await create_timer(0.3).timeout
	_check(targets[1].activated, "no se levanta con una bola encima")
	ball.global_position = Vector2(336, 1000)
	await create_timer(0.3).timeout
	_check(not targets[1].activated, "se levanta cuando la bola se va")
	for other in ["nautilus", "kernel_layout", "dracula"]:
		var inst := (load("res://scenes/%s.tscn" % other) as PackedScene).instantiate()
		_check(inst.find_child("Drop0", true, false) == null, "%s no tiene blancos abatibles" % other)
		inst.free()
	_finish()


func _check(ok: bool, description: String) -> bool:
	_checks += 1
	if not ok:
		_errors += 1
		printerr("FAIL: ", description)
	return ok


func _finish() -> void:
	print("drop_targets: %d comprobaciones, %d errores" % [_checks, _errors])
	quit(1 if _errors > 0 else 0)
