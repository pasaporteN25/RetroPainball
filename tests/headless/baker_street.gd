extends SceneTree
## Recorre el expediente, el reloj, los locks y el guardado de Baker Street.

const GameSave := preload("res://scripts/util/game_save.gd")
var errors := 0
var scratch := "user://test_baker_%d" % OS.get_process_id()

func _initialize() -> void:
	_run.call_deferred()

func check(value: bool, message: String) -> void:
	print("[%s] %s" % ["PASS" if value else "FAIL", message])
	if not value:
		errors += 1

func _run() -> void:
	var game := root.get_node("GameState")
	game.save_directory = scratch
	game.record_path = scratch.path_join("records.cfg")
	change_scene_to_file("res://scenes/baker_street.tscn")
	await scene_changed
	await create_timer(0.8).timeout
	var table := current_scene.get_node("Table")
	var rules := table.get_node("BakerRules")
	var yard := table.get_node("ScotlandYard")
	var targets := table.get_node("Suspects").get_children()
	check(game.table_id == "baker_street" and targets.size() == 4, "mesa registrada y cuatro sospechosos")
	check(table.get_node("PlayfieldArt").has_method("set_ball_save_fraction") and table.has_node("EvidenceKickout") and table.has_node("UpperFlipper"), "arte y salida de la sala de evidencia presentes")
	for i in 3:
		targets[i]._lower()
	check(rules.accusation_left > 29.0 and yard.lock_armed and not targets[3].activated, "tres descartes encienden acusación de 30 segundos")
	rules._physics_process(31.0)
	await create_timer(0.2).timeout
	check(rules.accusation_left == 0.0 and not yard.lock_armed and not targets[0].activated, "al vencer se reinicia el banco")
	for round_index in 2:
		for i in 3:
			targets[i]._lower()
		var balls := table.get_node("Balls")
		var ball: Node = balls.get_child(balls.get_child_count() - 1)
		game.ball_in_lane = false
		yard._catch(ball)
		await create_timer(0.8).timeout
		if round_index == 0:
			check(rules.locked_balls == 1, "primera acusación encierra una bola")
	check(rules.pursuit and rules.locked_balls == 0 and yard.locked_count() == 0, "segunda acusación inicia persecución y libera bolas")
	check(table.get_node("UpPost").is_up, "la cadena levanta el poste")
	var score: int = game.score
	rules._on_released(yard.global_position)
	check(game.score == score + game.active_rules().baker_jackpot_points, "Scotland Yard paga jackpot durante persecución")
	current_scene.save_run()
	var saved := GameSave.load_run("baker_street", scratch)
	check(not saved.is_empty() and saved.score == game.score, "guarda la partida por mesa")
	change_scene_to_file("res://scenes/baker_street.tscn")
	await scene_changed
	check(game.score == saved.score and not current_scene.get_node("Table/BakerRules").pursuit, "reanuda puntaje y reinicia la investigación")
	current_scene.free()
	GameSave.clear_run("baker_street", scratch)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch.path_join("records.cfg")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch))
	quit(1 if errors else 0)
