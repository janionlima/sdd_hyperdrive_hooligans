extends GdUnitTestSuite


func test_rn_002_31_corre_para_a_esquerda_e_cobre_a_area() -> void:
	var background: Background = auto_free(Background.new())
	add_child(background)
	background.set_process(false)
	var area := Run.play_area()
	var repeats := 0
	var before := background.position.x
	assert_bool(background.covered().encloses(area)).is_true()
	for i in 10000:
		background.advance(1.0 / 30.0)
		var moved := background.position.x - before
		if moved > 0.0:  # recomeçou: o avanço real continua para a esquerda
			moved -= area.size.x
			repeats += 1
		assert_float(moved).is_less(0.0)
		assert_bool(background.covered().encloses(area)).is_true()
		before = background.position.x
		if repeats == 2:
			break
	assert_int(repeats).is_equal(2)


func test_rn_002_31_nao_move_a_nave() -> void:
	var main: Main = load("res://src/presentation/main.tscn").instantiate()
	add_child(auto_free(main))
	var position := main.run.ship.position
	for i in 30:
		main.background.advance(0.1)
		main.run.advance(0.1)
	assert_that(main.run.ship.position).is_equal(position)
