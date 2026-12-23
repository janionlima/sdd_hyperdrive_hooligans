extends GdUnitTestSuite


func test_rn_002_26_aceita_json_valido() -> void:
	var reader := StrictJson.new()
	var text := ' {"a": [1, -0.5, 2e3, true, false, null], "b": {"c": "x\\n\\"\\u00e7\\ud83d\\ude80"}, "d": [], "e": {}} \n'
	assert_bool(reader.parse(text)).is_true()
	assert_str(reader.error).is_empty()
	assert_that(reader.value).is_equal({
		"a": [1.0, -0.5, 2000.0, true, false, null], "b": {"c": "x\n\"ç🚀"}, "d": [], "e": {},
	})


@warning_ignore("unused_parameter")
func test_rn_002_26_recusa_com_linha_e_coluna(text: String, line: int, column: int, test_parameters := [
	['{"a": 1,}', 1, 9],
	["[1, 2,]", 1, 7],
	['{"a": 01}', 1, 8],
	['{"a": 1.}', 1, 8],
	['{"a": .5}', 1, 7],
	['{"a": +1}', 1, 7],
	['{\n  "a": NaN}', 2, 8],
	['{"a": "x\ny"}', 1, 9],
	['{"a": "\\x"}', 1, 8],
	['{"a": 1} x', 1, 10],
	['{a: 1}', 1, 2],
	['{"a": "x', 1, 9],
	["", 1, 1],
]) -> void:
	var reader := StrictJson.new()
	assert_bool(reader.parse(text)).is_false()
	assert_str(reader.error).is_equal("JSON malformado na linha %d, coluna %d" % [line, column])


func test_rn_002_26_recusa_chave_repetida() -> void:
	var reader := StrictJson.new()
	assert_bool(reader.parse('{"a": 1, "a": 2}')).is_false()
	assert_str(reader.error).is_equal("chave repetida no mesmo objeto: 'a'")


func test_rn_002_26_recusa_numero_infinito() -> void:
	var reader := StrictJson.new()
	assert_bool(reader.parse("[1e999]")).is_false()
	assert_str(reader.error).contains("1e999")


func test_rn_002_26_recusa_aninhamento_excessivo() -> void:
	var reader := StrictJson.new()
	assert_bool(reader.parse("[".repeat(5000))).is_false()
	assert_str(reader.error).contains("aninhamento")
