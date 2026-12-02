extends Node
## Expediente: descartá tres sospechosos, acusá al restante y encerrá dos bolas.

signal suspect_discarded(index: int)
signal accusation_started(suspect: String)
signal accusation_ended
signal ball_locked(count: int)
signal pursuit_started
signal pursuit_ended
signal completed(award: int)

var accusation_left := 0.0
var locked_balls := 0
var pursuit := false
var _targets: Array[Node] = []
var _bank: Node
var _yard: Node
var _main: Node
var _culprit: Node


func _ready() -> void:
	var table := get_parent()
	_main = table.get_parent()
	_bank = table.get_node("SuspectBank")
	_yard = table.get_node("ScotlandYard")
	for i in 4:
		var target: Node = table.get_node("Suspects/Drop%d" % i)
		_targets.append(target)
		target.hit.connect(_discard.bind(i))
	_yard.ball_locked.connect(_on_locked)
	_yard.released.connect(_on_released)
	GameState.game_started.connect(reset)
	GameState.ball_lost.connect(_on_ball_lost)


func reset() -> void:
	if _culprit:
		_culprit._set_collision(true)
		_culprit = null
	accusation_left = 0.0
	locked_balls = 0
	pursuit = false
	_bank.reset()
	_yard.reset()


func _discard(index: int) -> void:
	if not GameState.playing or pursuit or accusation_left > 0.0:
		return
	suspect_discarded.emit(index)
	if _bank.hit_count() == _targets.size() - 1:
		for target in _targets:
			if not target.activated:
				_culprit = target
				target._set_collision(false)
				accusation_left = GameState.active_rules().accusation_seconds
				_yard.lock_lit = true
				_yard.lock_armed = true
				GameState.say(GameState.active_rules().text("baker_accuse", {"suspect": target.label}))
				accusation_started.emit(target.label)
				break


func _physics_process(delta: float) -> void:
	if not GameState.playing:
		return
	if pursuit:
		if _main.ball_count() <= 1:
			pursuit = false
			GameState.say(GameState.active_rules().text("baker_end"))
			pursuit_ended.emit()
	elif accusation_left > 0.0:
		accusation_left = maxf(0.0, accusation_left - delta)
		if accusation_left <= 0.0:
			_end_accusation()
			GameState.say(GameState.active_rules().text("baker_expired"))


func _end_accusation() -> void:
	accusation_left = 0.0
	_yard.lock_lit = false
	_yard.lock_armed = false
	if _culprit:
		_culprit._set_collision(true)
		_culprit = null
	_bank.reset()
	accusation_ended.emit()


func _on_locked(_ball: Node) -> void:
	_end_accusation()
	locked_balls += 1
	GameState.add_score(GameState.active_rules().baker_lock_points, _yard.global_position)
	ball_locked.emit(locked_balls)
	if not GameState.ball_in_lane:
		_main.serve_ball()
	if locked_balls >= GameState.active_rules().baker_locks_needed:
		start_pursuit()
	else:
		GameState.say(GameState.active_rules().text("baker_locked"))


## También permite probar la multibola sin completar los encierros.
func start_pursuit() -> void:
	if pursuit:
		return
	if accusation_left > 0.0:
		_end_accusation()
	pursuit = true
	_yard.release_locked()
	locked_balls = 0
	ball_locked.emit(0)
	GameState.raise_multiplier()
	GameState.say(GameState.active_rules().text("baker_start"))
	completed.emit(GameState.active_rules().baker_lock_points)
	pursuit_started.emit()


func _on_released(at: Vector2) -> void:
	if pursuit:
		var award := GameState.active_rules().baker_jackpot_points
		GameState.add_score(award, at)
		GameState.register_jackpot()
		GameState.say(GameState.active_rules().text("baker_jackpot", {"award": award}))
	else:
		GameState.add_score(GameState.active_rules().saucer_points, at)


func _on_ball_lost() -> void:
	if accusation_left > 0.0:
		_end_accusation()


func release_locked_balls() -> void:
	if locked_balls > 0:
		_yard.release_locked()
		locked_balls = 0
		ball_locked.emit(0)
		GameState.say(GameState.active_rules().text("baker_released"))
