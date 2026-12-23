extends GdUnitTestSuite

const DEAD_ZONE := 0.2
const AREA := Rect2(0, 0, 1920, 1080)
const SIZE := Vector2(100, 60)


func test_rn_002_01_converte_em_oito_direcoes() -> void:
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			var expected := Vector2i(x, y)
			assert_that(Movement.to_direction(Vector2(expected), DEAD_ZONE)).is_equal(expected)


@warning_ignore("unused_parameter")
func test_rn_002_01_analogico_vai_para_a_direcao_mais_proxima(raw: Vector2, expected: Vector2i, test_parameters := [
	[Vector2(0.1, 0.1), Vector2i.ZERO],
	[Vector2(0.5, 0.0), Vector2i.RIGHT],
	[Vector2(0.9, 0.2), Vector2i.RIGHT],
	[Vector2(0.6, 0.5), Vector2i(1, 1)],
	[Vector2(-0.2, -0.9), Vector2i.UP],
	[Vector2(-0.7, 0.6), Vector2i(-1, 1)],
]) -> void:
	assert_that(Movement.to_direction(raw, DEAD_ZONE)).is_equal(expected)


@warning_ignore("unused_parameter")
func test_rn_002_03_grupos_se_combinam(groups: Array[Vector2i], expected: Vector2i, test_parameters := [
	[[Vector2i.LEFT, Vector2i.RIGHT], Vector2i.ZERO],
	[[Vector2i.RIGHT, Vector2i.RIGHT], Vector2i.RIGHT],
	[[Vector2i.RIGHT, Vector2i.UP], Vector2i(1, -1)],
	[[Vector2i(1, 1), Vector2i.LEFT], Vector2i.DOWN],
	[[Vector2i.ZERO, Vector2i.ZERO, Vector2i.DOWN], Vector2i.DOWN],
]) -> void:
	assert_that(Movement.combine(groups)).is_equal(expected)


func test_rn_002_02_mesma_velocidade_em_todas_as_direcoes() -> void:
	for direction: Vector2i in [Vector2i.RIGHT, Vector2i.UP, Vector2i(1, 1), Vector2i(-1, 1)]:
		assert_float(Movement.displacement(direction, 400.0, 1.0).length()).is_equal_approx(400.0, 0.001)
	assert_that(Movement.displacement(Vector2i.ZERO, 400.0, 1.0)).is_equal(Vector2.ZERO)


@warning_ignore("unused_parameter")
func test_rn_002_04_desenho_inteiro_dentro_da_area(position: Vector2, expected: Vector2, test_parameters := [
	[Vector2(-500, 540), Vector2(50, 540)],
	[Vector2(5000, 540), Vector2(1870, 540)],
	[Vector2(960, -500), Vector2(960, 30)],
	[Vector2(960, 5000), Vector2(960, 1050)],
	[Vector2(-1, -1), Vector2(50, 30)],
	[Vector2(5000, -1), Vector2(1870, 30)],
	[Vector2(-1, 5000), Vector2(50, 1050)],
	[Vector2(5000, 5000), Vector2(1870, 1050)],
	[Vector2(960, 540), Vector2(960, 540)],
]) -> void:
	assert_that(Movement.keep_inside(position, SIZE, AREA)).is_equal(expected)
