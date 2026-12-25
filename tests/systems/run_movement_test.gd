extends GdUnitTestSuite

const SHIP := {
	"id": "teste", "velocidade": 400.0, "tamanho": {"largura": 100.0, "altura": 60.0},
	"casco_max": 100.0, "invulnerabilidade_s": 1.0, "hitbox_raio": 5.0,
}

const WEAPON := {
	"id": "arma", "projetil": "tiro", "espacamento": 0.0,
	"niveis": [{"dano": 1.0, "cadencia_s": 1.0, "projeteis": 1.0}],
}
const PROJECTILE := {"id": "tiro", "velocidade": 900.0, "raio": 6.0}

var direction := Vector2i.ZERO


func create_run() -> Run:
	var run := Run.new(SHIP, WEAPON, PROJECTILE, func() -> Vector2i: return direction)
	add_child(auto_free(run))
	run.set_physics_process(false)
	return run


func advance(run: Run, seconds: float, fps: int) -> void:
	for i in roundi(seconds * fps):
		run.advance(1.0 / fps)


@warning_ignore("unused_parameter")
func test_rn_002_02_mesmo_deslocamento_em_qualquer_taxa(fps: int, test_parameters := [[30], [60], [120]]) -> void:
	for command: Vector2i in [Vector2i.RIGHT, Vector2i(1, 1), Vector2i(1, -1)]:
		var run := create_run()
		var start := run.ship.position
		direction = command
		advance(run, 1.0, fps)
		assert_float(run.ship.position.distance_to(start)).is_equal_approx(400.0, 0.05)


func test_rn_002_01_para_quando_o_comando_termina() -> void:
	var run := create_run()
	direction = Vector2i.UP
	advance(run, 0.1, 60)
	var position := run.ship.position
	direction = Vector2i.ZERO
	advance(run, 0.5, 60)
	assert_that(run.ship.position).is_equal(position)


func test_rn_002_04_para_nas_bordas_e_cantos() -> void:
	var limits := Run.play_area().grow_individual(-50, -30, -50, -30)
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			var run := create_run()
			run.ship.position = limits.get_center()
			direction = Vector2i(x, y)
			advance(run, 8.0, 60)
			assert_vector(run.ship.position).is_equal_approx(
				limits.get_center() + Vector2(x, y) * limits.size / 2.0, Vector2(0.01, 0.01)
			)


func test_rn_002_04_desliza_pela_borda() -> void:
	var run := create_run()
	run.ship.position = Vector2(500, 30)
	direction = Vector2i(1, -1)
	advance(run, 0.5, 60)
	assert_float(run.ship.position.y).is_equal(30.0)
	assert_float(run.ship.position.x).is_greater(600.0)
