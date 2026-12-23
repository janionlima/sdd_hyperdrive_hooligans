extends GdUnitTestSuite
## O lado da ferramenta está em tools/tests/test_paridade.py.

const FIXTURE := "res://tests/fixtures/paridade_validacao.json"


func load_fixture() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))


func test_rn_002_26_problemas_iguais_aos_da_ferramenta() -> void:
	var fixture := load_fixture()
	assert_array(fixture["casos"]).is_not_empty()
	for case: Dictionary in fixture["casos"]:
		var files: Dictionary = fixture["base"].merged(case["arquivos"], true)
		var found := {}
		for problem in DataCatalog.new(files).problems:
			found["%s|%s" % [problem.file, problem.field]] = true
		var expected := {}
		for problem: Array in case["problemas"]:
			expected["%s|%s" % problem] = true
		assert_array(found.keys()).override_failure_message(
			"%s: esperado %s, encontrado %s" % [case["nome"], expected.keys(), found.keys()]
		).contains_exactly_in_any_order(expected.keys())


func test_rn_002_26_encontra_por_tipo_e_id() -> void:
	var catalog := DataCatalog.new(load_fixture()["base"])
	assert_array(catalog.problems).is_empty()
	assert_str(catalog.find("ships", "nave")["arma"]).is_equal("laser")
	assert_dict(catalog.find("ships", "nada")).is_empty()
	assert_dict(catalog.find("nada", "nave")).is_empty()


func test_rn_002_26_so_confere_os_schemas_das_pastas_pedidas() -> void:
	var files: Dictionary = load_fixture()["base"]
	files["data/schemas/boss.json"] = '{"x-pasta": "bosses", "allOf": []}'
	assert_array(DataCatalog.new(files, ["ships", "weapons"]).problems).is_empty()
	assert_array(DataCatalog.new(files).problems).is_not_empty()


func test_rn_002_26_problema_traz_arquivo_campo_e_motivo() -> void:
	var files: Dictionary = load_fixture()["base"]
	files["data/ships/nave.json"] = '{"id": "nave", "vida": -1, "arma": "laser"}'
	var problems := DataCatalog.new(files).problems
	assert_array(problems).has_size(1)
	assert_str(str(problems[0])).starts_with("data/ships/nave.json: $.vida: -1 ")
