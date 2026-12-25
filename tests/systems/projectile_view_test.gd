extends GdUnitTestSuite

## Números por instância no buffer de um MultiMesh 2D: duas linhas de (x, y, vazio, origem).
const STRIDE := 8

var system: ProjectileSystem
var view: ProjectileView


func before_test() -> void:
	system = auto_free(ProjectileSystem.new())
	view = auto_free(ProjectileView.new(system))
	add_child(view)


func test_rn_002_29_tiros_semitransparentes() -> void:
	assert_float(view.modulate.a).is_between(0.3, 0.8)


func test_rn_002_30_cor_fora_da_familia_reservada() -> void:
	assert_bool(Palette.is_reserved(view.modulate)).is_false()


func test_rn_002_29_desenha_o_que_esta_no_sistema() -> void:
	assert_int(view.multimesh.visible_instance_count).is_equal(0)
	for i in 5:
		system.spawn(Vector2(100 * i, 50 + i), Vector2(600, 0), 4.0 + i, 1.0, "teste")
		system.advance(0.1)
		system.publish()
		assert_drawn_as_system()


func assert_drawn_as_system() -> void:
	assert_int(view.multimesh.visible_instance_count).is_equal(system.active_count())
	var buffer := view.multimesh.buffer
	for i in system.active_count():
		var at := i * STRIDE
		assert_float(buffer[at]).is_equal(system.radius_of(i))
		assert_float(buffer[at + 5]).is_equal(system.radius_of(i))
		assert_that(Vector2(buffer[at + 3], buffer[at + 7])).is_equal(system.position_of(i))


## O círculo da malha tem raio 1; a escala de cada instância é o raio do projétil.
func test_rn_002_29_malha_e_um_circulo_de_raio_1() -> void:
	var bounds := view.multimesh.mesh.get_aabb()
	assert_vector(bounds.position).is_equal_approx(Vector3(-1, -1, 0), Vector3.ONE * 0.001)
	assert_vector(bounds.size).is_equal_approx(Vector3(2, 2, 0), Vector3.ONE * 0.001)
