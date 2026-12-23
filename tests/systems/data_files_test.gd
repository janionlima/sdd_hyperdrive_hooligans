extends GdUnitTestSuite

const FOLDERS: Array[String] = ["ships", "weapons", "projectiles"]


func write(root: String, path: String, bytes: PackedByteArray) -> void:
	DirAccess.make_dir_recursive_absolute(root.path_join(path).get_base_dir())
	var file := FileAccess.open(root.path_join(path), FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()


func schema(folder: String) -> PackedByteArray:
	return JSON.stringify({
		"x-pasta": folder, "type": "object", "additionalProperties": false,
		"required": ["id"], "properties": {"id": {"type": "string"}},
	}).to_utf8_buffer()


func test_rn_002_26_le_so_as_pastas_pedidas_com_subpastas() -> void:
	var root := create_temp_dir("dados_pastas")
	write(root, "data/schemas/ship.json", schema("ships"))
	write(root, "data/ships/sub/nave.json", '{"id": "nave"}'.to_utf8_buffer())
	write(root, "data/enemies/quebrado.json", "{".to_utf8_buffer())
	var catalog := DataFiles.load_catalog(root, ["ships"])
	assert_array(catalog.problems).is_empty()
	assert_dict(catalog.find("ships", "nave")).is_equal({"id": "nave"})


func test_rn_002_26_arquivo_que_nao_e_utf8_vira_problema() -> void:
	var root := create_temp_dir("dados_utf8")
	write(root, "data/schemas/ship.json", schema("ships"))
	write(root, "data/ships/nave.json", PackedByteArray([0x7b, 0xff, 0x7d]))
	var problems := DataFiles.load_catalog(root, ["ships"]).problems
	assert_array(problems).has_size(1)
	assert_str(problems[0].file).is_equal("data/ships/nave.json")
	assert_str(problems[0].reason).contains("UTF-8")


func test_rn_002_26_dados_do_repositorio_carregam_sem_problemas() -> void:
	var catalog := DataFiles.load_catalog("res://", FOLDERS)
	assert_array(catalog.problems).is_empty()
	var ship := catalog.find("ships", "nave_inicial")
	assert_dict(ship).is_not_empty()
	var weapon := catalog.find("weapons", ship["arma_inicial"])
	assert_dict(catalog.find("projectiles", weapon["projetil"])).is_not_empty()
