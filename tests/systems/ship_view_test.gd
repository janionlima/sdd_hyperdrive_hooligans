extends GdUnitTestSuite

var main: Main
var ship: Ship
var view: ShipView


func before_test() -> void:
	main = load("res://src/presentation/main.tscn").instantiate()
	add_child(auto_free(main))
	main.run.set_physics_process(false)
	ship = main.run.ship
	view = main.ship_view
	view.set_process(false)


## Avança partida e visão juntas e devolve quantas vezes a nave escureceu.
func count_blinks(seconds: float) -> int:
	var blinks := 0
	var was_dim := false
	for i in roundi(seconds * 60):
		main.run.advance(1.0 / 60.0)
		view.advance(1.0 / 60.0)
		var dim := view.self_modulate.a < 0.9
		blinks += int(dim and not was_dim)
		was_dim = dim
		assert_dot_visible()
	return blinks


func assert_dot_visible() -> void:
	assert_bool(view.hitbox_dot.is_visible_in_tree()).is_true()
	assert_float(view.modulate.a * view.hitbox_dot.modulate.a * view.hitbox_dot.color.a).is_equal(1.0)


func test_rn_002_10_pisca_so_durante_a_invulnerabilidade() -> void:
	assert_int(count_blinks(0.5)).is_equal(0)
	ship.take_damage(1.0)
	assert_int(count_blinks(ship.hull.invulnerability_s)).is_greater_equal(2)
	assert_bool(ship.hull.is_invulnerable()).is_false()
	assert_float(view.self_modulate.a).is_equal(1.0)
	assert_int(count_blinks(0.5)).is_equal(0)


func test_rn_002_12_ponto_coincide_com_a_hitbox() -> void:
	ship.position += Vector2(80, -40)
	assert_that(view.hitbox_dot.global_position).is_equal(ship.position)
	for point in view.hitbox_dot.polygon:
		assert_float(point.length()).is_equal_approx(ship.hitbox_radius, 0.001)
	assert_dot_visible()


func test_rn_002_14_nave_destruida_nao_aparece() -> void:
	ship.take_damage(ship.hull.current)
	assert_bool(view.is_visible_in_tree()).is_false()
	assert_bool(view.hitbox_dot.is_visible_in_tree()).is_false()
