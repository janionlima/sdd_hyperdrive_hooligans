extends Node
## Teste de carga: a partida real com ao menos 1.000 projéteis ativos (RN-002-24).
##
## Rode por tools/carga.py, que fixa um passo de jogo por quadro e avalia o relatório.
## Argumentos, depois de "--": [code]--segundos=N[/code] reais ou [code]--quadros=N[/code].

const MARK := "CARGA "
const REQUIRED := 1000
## Repostos antes de cada passo. A sobra cobre os que saem da tela durante o próprio passo.
const TARGET := REQUIRED + 50
const WARMUP_FRAMES := 300
const PROJECTILE := "res://data/projectiles/pulso_laser.json"

var _projectiles: ProjectileSystem
var _data: Dictionary
var _spawned := 0

var _duration_us := 0
var _frame_limit := 0

var _frame := 0
var _steps := 0
var _last_us := 0
var _elapsed_us := 0
var _times_us := PackedInt32Array()
var _lowest_active := 0
var _initial_capacity := 0


func _ready() -> void:
	for argument in OS.get_cmdline_user_args():
		var parts := argument.split("=")
		match parts[0]:
			"--segundos": _duration_us = int(parts[1]) * 1_000_000
			"--quadros": _frame_limit = int(parts[1])
	var main: Main = load("res://src/presentation/main.tscn").instantiate()
	add_child(main)
	if main.run == null or (_duration_us <= 0 and _frame_limit <= 0):
		push_error("teste de carga sem partida ou sem duração")
		_stop()
		return
	_data = JSON.parse_string(FileAccess.get_file_as_string(PROJECTILE))
	_projectiles = main.run.projectiles
	_projectiles.updated.connect(_on_step)
	# Espalhados pela tela, para que saiam aos poucos e não todos juntos.
	var width := Run.play_area().size.x
	for i in TARGET:
		_spawn(width * i / TARGET)


## Roda antes do passo da partida, que é filha deste nó.
func _physics_process(_delta: float) -> void:
	while _projectiles.active_count() < TARGET:
		_spawn(0.0)


func _spawn(x: float) -> void:
	var height := Run.play_area().size.y
	# Passo primo com 1080: percorre todas as alturas sem sorteio.
	var y := fposmod(_spawned * 397.0, height)
	_spawned += 1
	_projectiles.spawn(
		Vector2(x, y), Vector2.RIGHT * float(_data["velocidade"]), _data["raio"], 1.0, _data["id"]
	)


func _on_step() -> void:
	_steps += 1
	_lowest_active = mini(_lowest_active, _projectiles.active_count())


## Mede de um quadro ao seguinte: inclui simulação, desenho e espera pela placa de vídeo.
func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	_frame += 1
	if _frame > WARMUP_FRAMES:
		_times_us.append(now - _last_us)
		_elapsed_us += now - _last_us
		if _finished():
			_report()
			_stop()
	elif _frame == WARMUP_FRAMES:
		_steps = 0
		_lowest_active = _projectiles.active_count()
		_initial_capacity = _projectiles.capacity()
	_last_us = now


func _finished() -> bool:
	return _times_us.size() >= _frame_limit if _frame_limit > 0 else _elapsed_us >= _duration_us


func _report() -> void:
	if _steps != _times_us.size():
		push_error("%d passos de jogo em %d quadros: a medição não vale" % [_steps, _times_us.size()])
	print(MARK + JSON.stringify({
		"tempos_us": _times_us,
		"ativos_min": _lowest_active,
		"capacidade_inicio": _initial_capacity,
		"capacidade_fim": _projectiles.capacity(),
		"processador": OS.get_processor_name(),
		"video": RenderingServer.get_video_adapter_name(),
	}))


func _stop() -> void:
	set_process(false)
	set_physics_process(false)
	get_tree().quit()
