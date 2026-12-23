extends GdUnitTestSuite

const SHIP := "data/ships/nave_inicial.json"
const FILES: Array[String] = [
	"data/schemas/ship.json", "data/schemas/weapon.json", "data/schemas/projectile.json",
	"data/projectiles/pulso_laser.json", "data/weapons/laser_pulsante.json", SHIP,
]


## Cópia dos dados do repositório, com o texto da nave alterado.
func start_with(ship_text: String) -> Main:
	var root := create_temp_dir("main_%d" % Time.get_ticks_usec())
	for path in FILES:
		var text := ship_text if path == SHIP else FileAccess.get_file_as_string("res://" + path)
		DirAccess.make_dir_recursive_absolute(root.path_join(path).get_base_dir())
		var file := FileAccess.open(root.path_join(path), FileAccess.WRITE)
		file.store_string(text)
		file.close()
	return start(root)


func start(root: String) -> Main:
	var main: Main = load("res://src/presentation/main.tscn").instantiate()
	main.data_root = root
	add_child(auto_free(main))
	return main


func ship_text() -> String:
	return FileAccess.get_file_as_string("res://" + SHIP)


func test_rn_002_26_dado_invalido_impede_a_partida() -> void:
	var cases := {
		"campo desconhecido": [ship_text().replace('"velocidade"', '"velocidad"'), "$.velocidad: "],
		"valor inválido": [ship_text().replace('"casco_max": 100', '"casco_max": 0'), "$.casco_max: "],
		"JSON malformado": [ship_text().replace("}", ""), "JSON malformado"],
		"referência inexistente": [ship_text().replace("laser_pulsante", "nada"), '"nada"'],
	}
	for name: String in cases:
		assert_str(cases[name][0]).is_not_equal(ship_text())
		var main := start_with(cases[name][0])
		assert_object(main.run).override_failure_message(name).is_null()
		assert_str(main.error_screen.text()).contains(SHIP).contains(cases[name][1])


func test_rn_002_26_sem_a_nave_inicial_nao_ha_partida() -> void:
	var main := start(create_temp_dir("main_sem_dados"))
	assert_object(main.run).is_null()
	assert_str(main.error_screen.text()).contains(SHIP).contains("não existe")


func test_rn_002_26_dados_validos_comecam_a_partida() -> void:
	var main := start("res://")
	assert_object(main.error_screen).is_null()
	assert_object(main.run).is_not_null()
	var ship: Dictionary = JSON.parse_string(ship_text())
	assert_float(main.run.ship.speed).is_equal(ship["velocidade"])
	assert_str(main.run.weapon_data["id"]).is_equal(ship["arma_inicial"])


func test_rn_002_01_tecla_move_a_nave_da_partida() -> void:
	var main := start("res://")
	var start_x := main.run.ship.position.x
	var event := InputEventKey.new()
	event.physical_keycode = KEY_D
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	main.run.advance(0.1)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	assert_float(main.run.ship.position.x).is_greater(start_x)
