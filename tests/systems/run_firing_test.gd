extends GdUnitTestSuite

const SHIP := {
	"id": "teste", "velocidade": 400.0, "tamanho": {"largura": 100.0, "altura": 60.0},
	"casco_max": 100.0, "invulnerabilidade_s": 1.0, "hitbox_raio": 5.0,
}
const PROJECTILE := {"id": "tiro", "velocidade": 900.0, "raio": 6.0}
const LEVEL_1 := {"dano": 8.0, "cadencia_s": 0.25, "projeteis": 1.0}
const LEVEL_2 := {"dano": 10.0, "cadencia_s": 0.1, "projeteis": 2.0}
const TRIPLE := {"dano": 8.0, "cadencia_s": 0.25, "projeteis": 3.0}

var direction := Vector2i.ZERO


func create_run(levels: Array) -> Run:
	var weapon := {"id": "arma", "projetil": "tiro", "espacamento": 20.0, "niveis": levels}
	var run := Run.new(SHIP, weapon, PROJECTILE, func() -> Vector2i: return direction)
	add_child(auto_free(run))
	run.set_physics_process(false)
	run.ship.position = Vector2(300, 500)
	direction = Vector2i.ZERO
	return run


func test_rn_002_15_dispara_sozinha_da_frente_da_nave() -> void:
	var run := create_run([LEVEL_1])
	run.advance(0.0)
	assert_int(run.projectiles.active_count()).is_equal(1)
	assert_that(run.projectiles.position_of(0)).is_equal(Vector2(350, 500))
	run.advance(0.1)
	assert_float(run.projectiles.position_of(0).x).is_greater(350.0)


func test_rn_002_15_usa_a_arma_do_dado_da_nave() -> void:
	var main: Main = load("res://src/presentation/main.tscn").instantiate()
	add_child(auto_free(main))
	main.run.set_physics_process(false)
	main.run.advance(0.0)
	var ship: Dictionary = read_item("ships/nave_inicial")
	var weapon: Dictionary = read_item("weapons/" + ship["arma_inicial"])
	var projectile: Dictionary = read_item("projectiles/" + weapon["projetil"])
	var projectiles := main.run.projectiles
	assert_int(projectiles.active_count()).is_equal(int(weapon["niveis"][0]["projeteis"]))
	assert_str(projectiles.type_of(0)).is_equal(weapon["projetil"])
	assert_float(projectiles.damage_of(0)).is_equal(weapon["niveis"][0]["dano"])
	assert_float(projectiles.radius_of(0)).is_equal(projectile["raio"])


func read_item(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % path))


func test_rn_002_16_segue_a_cadencia_do_dado() -> void:
	var run := create_run([LEVEL_1])
	for i in 54:  # 0,9 s: disparos em 0, 0,25, 0,5 e 0,75
		run.advance(1.0 / 60.0)
	assert_int(run.projectiles.active_count()).is_equal(4)


func test_rn_002_17_usa_so_o_nivel_1() -> void:
	var run := create_run([LEVEL_1, LEVEL_2])
	run.advance(0.0)
	assert_int(run.projectiles.active_count()).is_equal(1)
	assert_float(run.projectiles.damage_of(0)).is_equal(8.0)


func test_rn_002_18_tres_projeteis_juntos_e_paralelos() -> void:
	var run := create_run([TRIPLE])
	run.advance(0.0)
	run.advance(0.2)
	assert_int(run.projectiles.active_count()).is_equal(3)
	for i in 3:
		assert_vector(run.projectiles.position_of(i)).is_equal_approx(
			Vector2(530, 480 + 20 * i), Vector2(0.01, 0.01)
		)


@warning_ignore("unused_parameter")
func test_rn_002_19_mover_a_nave_nao_desvia(fps: int, test_parameters := [[30], [60], [120]]) -> void:
	var run := create_run([LEVEL_1])
	run.advance(0.0)
	direction = Vector2i.UP
	for i in fps:
		run.advance(1.0 / fps)
	assert_float(run.ship.position.y).is_less(500.0)
	assert_vector(run.projectiles.position_of(0)).is_equal_approx(Vector2(1250, 500), Vector2(0.05, 0.0))
