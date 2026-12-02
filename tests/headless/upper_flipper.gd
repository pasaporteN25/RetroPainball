extends SceneTree
## Mini-flipper superior de Alicia: sube con el botón de su lado y cae en reposo.

const PATH := "res://scenes/alicia.tscn"
var _checks := 0
var _errors := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if not _check(change_scene_to_file(PATH) == OK, "abre Alicia"):
		_finish()
		return
	await scene_changed
	await create_timer(0.5).timeout
	var table := current_scene.get_node("Table")
	var mini := table.get_node_or_null("UpperFlipper") as AnimatableBody2D
	if not _check(mini != null, "Alicia tiene el mini-flipper superior"):
		_finish()
		return
	var rest := mini.rotation
	_check(table.get_node("LeftFlipper").rotation != 0.0, "los flippers de abajo siguen")
	Input.action_press("flipper_right")
	await create_timer(0.3).timeout
	var raised := mini.rotation
	_check(rest < 0.0 and raised > 0.0 and absf(raised - rest) > 0.5, "sube con flipper_right")
	Input.action_release("flipper_right")
	await create_timer(0.5).timeout
	_check(is_equal_approx(mini.rotation, rest), "vuelve a reposo al soltar")
	Input.action_press("flipper_left")
	await create_timer(0.3).timeout
	_check(is_equal_approx(mini.rotation, rest), "el botón izquierdo no lo mueve")
	Input.action_release("flipper_left")
	for other in ["nautilus", "kernel_layout", "dracula"]:
		var scene := load("res://scenes/%s.tscn" % other) as PackedScene
		var inst := scene.instantiate()
		_check(inst.get_node_or_null("Table/UpperFlipper") == null, "%s no lo tiene" % other)
		inst.free()
	_finish()


func _check(ok: bool, description: String) -> bool:
	_checks += 1
	if not ok:
		_errors += 1
		printerr("FAIL: ", description)
	return ok


func _finish() -> void:
	print("upper_flipper: %d comprobaciones, %d errores" % [_checks, _errors])
	quit(1 if _errors > 0 else 0)
