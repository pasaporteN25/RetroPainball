extends SceneTree
## Poste central de Alicia: sube al completar el banco de blancos, baja por tiempo o al perder la bola.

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
	var post := table.get_node("UpPost")
	var shape := post.get_node("Shape") as CollisionShape2D
	_check(not post.is_up and shape.disabled, "arranca abajo y sin chocar")
	for i in 3:
		table.get_node("Drop%d" % i).on_ball_contact(null, null, Vector2.ZERO)
	await create_timer(0.5).timeout
	_check(post.is_up and not shape.disabled, "al completar el banco el poste sube")
	post.seconds_override = 0.5
	post.raise()
	await create_timer(1.0).timeout
	_check(not post.is_up and shape.disabled, "baja solo cuando se acaba el tiempo")
	post.seconds_override = 30.0
	post.raise()
	await create_timer(0.3).timeout
	_check(post.is_up, "sube de nuevo")
	game.ball_lost.emit()
	await physics_frame
	_check(not post.is_up and shape.disabled, "baja al perder la bola")
	# Bola real: cae por el centro y no pasa mientras el poste está arriba.
	post.raise()
	await create_timer(0.3).timeout
	var ball := table.get_node("Balls").get_child(0) as RigidBody2D
	ball.freeze = false
	PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0, Vector2(336, 1180)))
	PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_LINEAR_VELOCITY, Vector2(0, 300))
	await create_timer(1.2).timeout
	_check(is_instance_valid(ball) and ball.global_position.y < 1380, "la bola que baja por el centro no se va por el hueco")
	for other in ["nautilus", "kernel_layout", "dracula"]:
		var inst := (load("res://scenes/%s.tscn" % other) as PackedScene).instantiate()
		_check(inst.find_child("UpPost", true, false) == null, "%s no tiene poste" % other)
		inst.free()
	_finish()


func _check(ok: bool, description: String) -> bool:
	_checks += 1
	if not ok:
		_errors += 1
		printerr("FAIL: ", description)
	return ok


func _finish() -> void:
	print("up_post: %d comprobaciones, %d errores" % [_checks, _errors])
	quit(1 if _errors > 0 else 0)
