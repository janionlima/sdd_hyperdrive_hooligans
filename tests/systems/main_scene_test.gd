extends GdUnitTestSuite


func test_rn_001_01_cena_principal_carrega_e_entra_na_arvore() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene", "")
	assert_str(path).is_not_empty()
	if path.is_empty():
		return
	var packed: PackedScene = load(path)
	assert_object(packed).is_not_null()
	if packed == null:
		return
	var scene: Node = auto_free(packed.instantiate())
	add_child(scene)
	assert_bool(scene.is_inside_tree()).is_true()
