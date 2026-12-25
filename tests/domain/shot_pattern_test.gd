extends GdUnitTestSuite


@warning_ignore("unused_parameter")
func test_rn_002_18_alturas_em_torno_do_centro(count: int, spacing: float, expected: Array, test_parameters := [
	[1, 20.0, [0.0]],
	[2, 20.0, [-10.0, 10.0]],
	[3, 20.0, [-20.0, 0.0, 20.0]],
	[3, 0.0, [0.0, 0.0, 0.0]],
]) -> void:
	assert_array(Array(ShotPattern.heights(count, spacing))).is_equal(expected)
