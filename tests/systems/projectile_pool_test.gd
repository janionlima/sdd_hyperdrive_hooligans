extends GdUnitTestSuite

const RADIUS := 10.0
const STEP := 1.0 / 60.0


func create_system(capacity: int) -> ProjectileSystem:
	return auto_free(ProjectileSystem.new(capacity))


func spawn_still(system: ProjectileSystem, position: Vector2) -> void:
	system.spawn(position, Vector2.ZERO, RADIUS, 1.0, "parado")


func test_rn_002_20_atirar_por_60_segundos_nao_cria_projeteis() -> void:
	var projectile := {"id": "tiro", "velocidade": 900.0, "raio": 6.0}
	var level := {"dano": 8.0, "cadencia_s": 0.1, "projeteis": 3.0}
	var weapon := Weapon.new({"espacamento": 20.0, "niveis": [level]}, projectile)
	var system := create_system(1)
	var fire := func(seconds: int) -> void:
		for i in seconds * 60:
			system.advance(STEP)
			weapon.advance(STEP, Vector2(300, 500), system)
	fire.call(5)
	var capacity := system.capacity()
	assert_int(capacity).is_greater(1)
	fire.call(60)
	assert_int(system.capacity()).is_equal(capacity)
	assert_int(system.active_count()).is_between(1, capacity)


## Em cada borda: encostado por dentro, ainda com uma parte visível, e inteiramente fora.
@warning_ignore("unused_parameter")
func test_rn_002_21_volta_ao_pool_so_inteiramente_fora(
	edge: Vector2, outward: Vector2, test_parameters := [
		[Vector2(1920, 500), Vector2.RIGHT],
		[Vector2(0, 500), Vector2.LEFT],
		[Vector2(900, 0), Vector2.UP],
		[Vector2(900, 1080), Vector2.DOWN],
	]
) -> void:
	var system := create_system(4)
	system.spawn(edge, outward * (RADIUS - 1.0), RADIUS, 1.0, "teste")
	system.advance(1.0)
	assert_int(system.active_count()).is_equal(1)
	system.advance(1.0)
	assert_int(system.active_count()).is_equal(0)


## Fora pelo canto, o círculo não toca a área mesmo sem ter passado um raio inteiro de cada borda.
func test_rn_002_21_volta_ao_pool_pelo_canto() -> void:
	var system := create_system(4)
	spawn_still(system, Vector2(1920, 1080) + Vector2(0.6, 0.6) * RADIUS)
	spawn_still(system, Vector2(1920, 1080) + Vector2(0.8, 0.8) * RADIUS)
	system.advance(STEP)
	assert_int(system.active_count()).is_equal(1)
	assert_float(system.position_of(0).x).is_equal(1926.0)


func test_rn_002_21_varios_saem_no_mesmo_passo_e_os_demais_seguem() -> void:
	var system := create_system(8)
	for x: float in [2000.0, 100.0, 2100.0, 200.0, 2200.0, 2300.0]:
		system.spawn(Vector2(x, 500), Vector2(60, 0), RADIUS, x, "tiro %d" % x)
	system.advance(STEP)
	assert_int(system.active_count()).is_equal(2)
	var found := {}
	for i in 2:
		found[system.type_of(i)] = [system.position_of(i), system.damage_of(i)]
	assert_dict(found).is_equal({
		"tiro 100": [Vector2(101, 500), 100.0], "tiro 200": [Vector2(201, 500), 200.0],
	})


func test_rn_002_22_reaproveitado_se_comporta_como_novo() -> void:
	var system := create_system(1)
	system.spawn(Vector2(1900, 100), Vector2(900, 0), 12.0, 8.0, "antigo")
	system.advance(1.0)
	assert_int(system.active_count()).is_equal(0)
	system.spawn(Vector2(200, 700), Vector2(0, 300), 4.0, 5.0, "novo")
	assert_int(system.capacity()).is_equal(1)
	assert_vector(system.position_of(0)).is_equal(Vector2(200, 700))
	assert_array([system.damage_of(0), system.radius_of(0), system.type_of(0)]).is_equal([5.0, 4.0, "novo"])
	system.advance(0.5)
	assert_vector(system.position_of(0)).is_equal_approx(Vector2(200, 850), Vector2(0.01, 0.01))


func test_rn_002_23_cresce_sem_perder_disparo_nem_interromper() -> void:
	var system := create_system(10)
	for i in 10:
		spawn_still(system, Vector2(100 * i, 500))
	assert_int(system.capacity()).is_equal(10)
	spawn_still(system, Vector2(1000, 500))
	assert_int(system.active_count()).is_equal(11)
	for i in 11:
		assert_vector(system.position_of(i)).is_equal(Vector2(100 * i, 500))
	var capacity := system.capacity()
	assert_int(capacity).is_greater_equal(11)

	system = create_system(10)
	for turn in 2:
		for i in 11:
			system.spawn(Vector2(100 * i, 500), Vector2(9000, 0), RADIUS, 1.0, "teste")
		assert_int(system.active_count()).is_equal(11)
		assert_int(system.capacity()).is_equal(capacity)
		system.advance(1.0)
		assert_int(system.active_count()).is_equal(0)
