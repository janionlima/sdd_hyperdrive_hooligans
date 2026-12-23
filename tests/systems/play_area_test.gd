extends GdUnitTestSuite

var _original: Vector2i


func before_test() -> void:
	_original = get_window().size


func after_test() -> void:
	get_window().size = _original


@warning_ignore("unused_parameter")
func test_rn_002_05_mesma_area_inteira_em_qualquer_tela(size: Vector2i, test_parameters := [
	[Vector2i(1920, 1080)], [Vector2i(1280, 800)], [Vector2i(3440, 1440)],
]) -> void:
	var window := get_window()
	window.size = size
	await await_idle_frame()
	assert_that(window.get_visible_rect()).is_equal(Run.play_area())
	assert_that(Run.play_area()).is_equal(Rect2(0, 0, 1920, 1080))
	var shown := window.get_final_transform() * Run.play_area()
	assert_bool(Rect2(Vector2.ZERO, size).grow(1.0).encloses(shown)).is_true()
	assert_float(shown.size.aspect()).is_equal_approx(16.0 / 9.0, 0.01)
