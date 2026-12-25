extends GdUnitTestSuite


func count_shots(timer: FireTimer, seconds: float, fps: int) -> int:
	var shots := 0
	var steps := floori(seconds * fps + 0.0001)
	for i in steps:
		shots += timer.advance(1.0 / fps).size()
	return shots + timer.advance(maxf(seconds - float(steps) / fps, 0.0)).size()


func test_rn_002_15_primeiro_disparo_e_imediato() -> void:
	assert_array(Array(FireTimer.new(0.25).advance(0.0))).is_equal([0.0])


@warning_ignore("unused_parameter")
func test_rn_002_16_cadencia_nao_depende_da_taxa(fps: int, test_parameters := [[30], [60], [120]]) -> void:
	assert_int(count_shots(FireTimer.new(0.25), 10.1, fps)).is_equal(41)


func test_rn_002_16_intervalo_menor_que_um_quadro() -> void:
	assert_int(count_shots(FireTimer.new(0.01), 1.005, 60)).is_equal(101)


## Parcelas que não somam exatamente o intervalo não podem adiar o disparo.
func test_rn_002_16_dispara_no_passo_em_que_o_intervalo_se_completa() -> void:
	var timer := FireTimer.new(1.0)
	timer.advance(0.0)
	for i in 59:
		assert_int(timer.advance(1.0 / 60.0).size()).is_equal(0)
	assert_int(timer.advance(1.0 / 60.0).size()).is_equal(1)


func test_rn_002_16_informa_o_atraso_de_cada_disparo() -> void:
	var delays := FireTimer.new(0.1).advance(0.25)
	assert_int(delays.size()).is_equal(3)
	for i in 3:
		assert_float(delays[i]).is_equal_approx(0.25 - 0.1 * i, 0.000001)
