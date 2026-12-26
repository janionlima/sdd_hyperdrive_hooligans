extends GdUnitTestSuite

const SHIP := {
	"id": "teste", "velocidade": 400.0, "tamanho": {"largura": 100.0, "altura": 60.0},
	"casco_max": 100.0, "invulnerabilidade_s": 1.0, "hitbox_raio": 5.0,
}

var ship: Ship
var reports: Array[float] = []


func before_test() -> void:
	ship = auto_free(Ship.new(SHIP))
	reports = []


func create_command(enabled: bool) -> DebugDamage:
	var command: DebugDamage = auto_free(DebugDamage.new(ship, enabled))
	command.hull_reported.connect(func(current: float, _maximum: float) -> void: reports.append(current))
	add_child(command)
	return command


func press_debug_key() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_K
		event.pressed = pressed
		get_viewport().push_input(event)


func test_rn_002_27_segue_as_regras_de_dano_e_informa_o_casco() -> void:
	create_command(true)
	press_debug_key()
	var left := ship.hull.current
	assert_float(left).is_less(100.0)
	press_debug_key()
	assert_float(ship.hull.current).is_equal(left)
	assert_array(reports).is_equal([left, left])


func test_rn_002_28_desligado_nao_faz_nada() -> void:
	create_command(false)
	press_debug_key()
	assert_float(ship.hull.current).is_equal(100.0)
	assert_array(reports).is_empty()


func test_rn_002_28_por_padrao_so_na_versao_de_desenvolvimento() -> void:
	assert_bool(auto_free(DebugDamage.new(ship)).enabled).is_equal(OS.is_debug_build())


func test_rn_002_27_casco_aparece_na_tela() -> void:
	var main: Main = load("res://src/presentation/main.tscn").instantiate()
	add_child(auto_free(main))
	assert_str(main.debug_hull_label.text).is_empty()
	press_debug_key()
	assert_str(main.debug_hull_label.text).contains(str(roundi(main.run.ship.hull.current)))
