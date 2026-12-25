extends GdUnitTestSuite

const IGNORED := Hull.Result.IGNORED
const HURT := Hull.Result.HURT
const FATAL := Hull.Result.FATAL


func test_rn_002_06_comeca_cheio() -> void:
	assert_float(Hull.new(100.0, 1.0).current).is_equal(100.0)


func test_rn_002_07_dano_reduz_ate_zero() -> void:
	var hull := Hull.new(100.0, 1.0)
	assert_int(hull.take_damage(30.0)).is_equal(HURT)
	assert_float(hull.current).is_equal(70.0)
	hull = Hull.new(20.0, 1.0)
	assert_int(hull.take_damage(30.0)).is_equal(FATAL)
	assert_float(hull.current).is_equal(0.0)


func test_rn_002_08_dano_nao_positivo_e_ignorado() -> void:
	var hull := Hull.new(100.0, 1.0)
	for amount: float in [0.0, -10.0]:
		assert_int(hull.take_damage(amount)).is_equal(IGNORED)
	assert_float(hull.current).is_equal(100.0)
	assert_bool(hull.is_invulnerable()).is_false()


func test_rn_002_09_ignora_dano_sem_prolongar_a_invulnerabilidade() -> void:
	var hull := Hull.new(100.0, 1.0)
	hull.take_damage(10.0)
	assert_bool(hull.advance(0.5)).is_false()
	assert_int(hull.take_damage(10.0)).is_equal(IGNORED)
	assert_float(hull.current).is_equal(90.0)
	assert_bool(hull.advance(0.49)).is_false()
	assert_bool(hull.is_invulnerable()).is_true()
	assert_bool(hull.advance(0.01)).is_true()
	assert_bool(hull.is_invulnerable()).is_false()
	assert_bool(hull.advance(0.01)).is_false()


@warning_ignore("unused_parameter")
func test_rn_002_09_volta_a_sofrer_dano_ao_fim(steps: int, test_parameters := [[1], [30], [60], [120]]) -> void:
	var hull := Hull.new(100.0, 1.0)
	hull.take_damage(10.0)
	for i in steps:
		assert_bool(hull.is_invulnerable()).is_true()
		hull.advance(1.0 / steps)
	assert_int(hull.take_damage(10.0)).is_equal(HURT)
	assert_float(hull.current).is_equal(80.0)
	assert_bool(hull.is_invulnerable()).is_true()


func test_rn_002_09_dois_danos_no_mesmo_instante() -> void:
	var hull := Hull.new(100.0, 1.0)
	hull.take_damage(10.0)
	hull.take_damage(15.0)
	assert_float(hull.current).is_equal(90.0)


func test_rn_002_09_dano_fatal_nao_da_invulnerabilidade() -> void:
	var hull := Hull.new(10.0, 1.0)
	hull.take_damage(10.0)
	assert_bool(hull.is_destroyed()).is_true()
	assert_bool(hull.is_invulnerable()).is_false()
	assert_int(hull.take_damage(10.0)).is_equal(IGNORED)
