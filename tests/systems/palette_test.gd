extends GdUnitTestSuite

const PRESENTATION := "res://src/presentation"


func test_rn_002_30_familia_reservada() -> void:
	for color: Color in [Color("ff00ff"), Color("ff2fd0"), Color("ff7a00"), Color("ff9a1f")]:
		assert_bool(Palette.is_reserved(color)).override_failure_message(str(color)).is_true()
	for color: Color in [Color.CYAN, Color.WHITE, Color.YELLOW, Color("402030"), Color("3a2a1a")]:
		assert_bool(Palette.is_reserved(color)).override_failure_message(str(color)).is_false()


func test_rn_002_30_nenhuma_cor_da_paleta_e_reservada() -> void:
	var constants: Dictionary = (Palette as Script).get_script_constant_map()
	var colors := constants.keys().filter(func(name: String) -> bool: return constants[name] is Color)
	assert_array(colors).contains(["SHIP", "HITBOX", "PLAYER_SHOT", "SKY"])
	for name: String in colors:
		assert_bool(Palette.is_reserved(constants[name])).override_failure_message(name).is_false()


func test_rn_002_30_cores_so_vem_da_paleta() -> void:
	var literal := RegEx.create_from_string("\\bColor[(.]|modulate = [^P]")
	for file in DirAccess.get_files_at(PRESENTATION):
		if file.get_extension() == "gd" and file != "palette.gd":
			var source := FileAccess.get_file_as_string(PRESENTATION.path_join(file))
			assert_object(literal.search(source)).override_failure_message(file).is_null()
