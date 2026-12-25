extends GdUnitTestSuite

const START := Vector2(100, 500)
const VELOCITY := Vector2(900, 0)


func create_system() -> ProjectileSystem:
	return auto_free(ProjectileSystem.new())


@warning_ignore("unused_parameter")
func test_rn_002_19_linha_reta_em_qualquer_taxa(fps: int, test_parameters := [[30], [60], [120]]) -> void:
	var system := create_system()
	system.spawn(START, VELOCITY, 8.0, 5.0, "teste")
	for i in fps:
		system.advance(1.0 / fps)
		assert_float(system.position_of(0).y).is_equal(START.y)
	assert_float(system.position_of(0).x).is_equal_approx(START.x + 900.0, 0.05)


func test_rn_002_17_cada_projetil_leva_os_seus_valores() -> void:
	var system := create_system()
	system.spawn(START, VELOCITY, 8.0, 5.0, "a")
	system.spawn(START, VELOCITY / 3.0, 4.0, 2.0, "b")
	system.advance(0.1)
	assert_int(system.active_count()).is_equal(2)
	assert_array([system.damage_of(0), system.radius_of(0), system.type_of(0)]).is_equal([5.0, 8.0, "a"])
	assert_array([system.damage_of(1), system.radius_of(1), system.type_of(1)]).is_equal([2.0, 4.0, "b"])
	assert_vector(system.position_of(1)).is_equal_approx(START + Vector2(30, 0), Vector2(0.01, 0.01))


func test_rn_002_19_nasce_avancado_pelo_atraso() -> void:
	var system := create_system()
	system.spawn(START, VELOCITY, 8.0, 5.0, "teste", 0.01)
	assert_vector(system.position_of(0)).is_equal_approx(START + Vector2(9, 0), Vector2(0.001, 0.001))
