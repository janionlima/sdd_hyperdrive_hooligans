extends GdUnitTestSuite

const SHIPS := "res://data/ships"


func test_rn_002_11_hitbox_menor_que_o_desenho_em_todas_as_naves() -> void:
	var files := Array(DirAccess.get_files_at(SHIPS)).filter(
		func(file: String) -> bool: return file.get_extension() == "json"
	)
	assert_array(files).is_not_empty()
	for file: String in files:
		var ship: Ship = auto_free(
			Ship.new(JSON.parse_string(FileAccess.get_file_as_string(SHIPS.path_join(file))))
		)
		assert_float(ship.hitbox_radius).is_greater(0.0)
		assert_float(ship.hitbox_radius * 2.0).override_failure_message(file).is_less(minf(ship.size.x, ship.size.y))


func test_rn_002_11_continua_centrada_com_a_nave_em_movimento() -> void:
	var main: Main = load("res://src/presentation/main.tscn").instantiate()
	add_child(auto_free(main))
	var ship := main.run.ship
	for direction: Vector2i in [Vector2i.RIGHT, Vector2i(1, -1), Vector2i.DOWN]:
		var before := ship.position
		ship.move(direction, 0.1, Run.play_area())
		assert_that(ship.position).is_not_equal(before)
		assert_that(main.ship_view.hitbox_dot.global_position).is_equal(ship.position)
