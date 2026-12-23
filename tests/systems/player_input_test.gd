extends GdUnitTestSuite

const DIRECTIONS := {"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN}
const KEYS := {
	"left": [KEY_LEFT, KEY_A], "right": [KEY_RIGHT, KEY_D], "up": [KEY_UP, KEY_W], "down": [KEY_DOWN, KEY_S],
}
const BUTTONS := {
	"left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT,
	"up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN,
}

var input: PlayerInput


func before_test() -> void:
	input = PlayerInput.new()


func after_test() -> void:
	for keys: Array in KEYS.values():
		for code: Key in keys:
			key(code, false)
	for index: JoyButton in BUTTONS.values():
		button(index, false)
	stick(Vector2.ZERO)


func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	send(event)


func button(index: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = pressed
	send(event)


func stick(value: Vector2) -> void:
	for axis: JoyAxis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var event := InputEventJoypadMotion.new()
		event.axis = axis
		event.axis_value = value.x if axis == JOY_AXIS_LEFT_X else value.y
		send(event)


func test_rn_002_01_teclas_movem_e_soltar_para() -> void:
	for name: String in KEYS:
		for code: Key in KEYS[name]:
			key(code, true)
			assert_that(input.direction()).is_equal(DIRECTIONS[name])
			key(code, false)
			assert_that(input.direction()).is_equal(Vector2i.ZERO)


func test_rn_002_01_direcional_move_e_soltar_para() -> void:
	for name: String in BUTTONS:
		button(BUTTONS[name], true)
		assert_that(input.direction()).is_equal(DIRECTIONS[name])
		button(BUTTONS[name], false)
		assert_that(input.direction()).is_equal(Vector2i.ZERO)


func test_rn_002_01_diagonais_no_teclado_e_no_controle() -> void:
	for x in [-1, 1]:
		for y in [-1, 1]:
			var expected := Vector2i(x, y)
			var codes := [KEY_LEFT if x < 0 else KEY_RIGHT, KEY_UP if y < 0 else KEY_DOWN]
			for code: Key in codes:
				key(code, true)
			assert_that(input.direction()).is_equal(expected)
			for code: Key in codes:
				key(code, false)
			stick(Vector2(expected) * 0.7)
			assert_that(input.direction()).is_equal(expected)
			stick(Vector2.ZERO)


func test_rn_002_01_zona_neutra_do_analogico() -> void:
	stick(Vector2(0.1, 0.0))
	assert_that(input.direction()).is_equal(Vector2i.ZERO)


func test_rn_002_03_opostos_se_anulam() -> void:
	key(KEY_LEFT, true)
	key(KEY_RIGHT, true)
	assert_that(input.direction()).is_equal(Vector2i.ZERO)


func test_rn_002_03_tecla_e_analogico_a_meio_curso_se_anulam() -> void:
	key(KEY_LEFT, true)
	stick(Vector2(0.5, 0.0))
	assert_that(input.direction()).is_equal(Vector2i.ZERO)


func test_rn_002_03_teclado_e_controle_formam_uma_direcao() -> void:
	key(KEY_RIGHT, true)
	stick(Vector2(1.0, 0.0))
	assert_that(input.direction()).is_equal(Vector2i.RIGHT)
	stick(Vector2(0.0, -1.0))
	assert_that(input.direction()).is_equal(Vector2i(1, -1))


func test_rn_002_01_desconexao_para_o_controle_e_mantem_o_teclado() -> void:
	stick(Vector2(0.0, 1.0))
	button(JOY_BUTTON_DPAD_DOWN, true)
	key(KEY_RIGHT, true)
	Input.joy_connection_changed.emit(0, false)
	assert_that(input.direction()).is_equal(Vector2i.RIGHT)
	key(KEY_RIGHT, false)
	assert_that(input.direction()).is_equal(Vector2i.ZERO)
	stick(Vector2(-1.0, 0.0))  # reconectado
	assert_that(input.direction()).is_equal(Vector2i.LEFT)
