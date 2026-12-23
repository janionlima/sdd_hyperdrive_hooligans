extends GdUnitTestSuite

const NO_IDS := {}


func fields(problems: Array) -> Array:
	return problems.map(func(problem: Array) -> String: return problem[0])


@warning_ignore("unused_parameter")
func test_rn_002_26_cada_palavra_chave_aceita_e_recusa(schema: Dictionary, good: Variant, bad: Variant, field: String, test_parameters := [
	[{"type": "string"}, "a", 1.0, "$"],
	[{"type": "number"}, 1.5, true, "$"],
	[{"type": "integer"}, 2.0, 2.5, "$"],
	[{"type": "boolean"}, false, 0.0, "$"],
	[{"type": "array", "items": {"type": "number"}}, [1.0], ["a"], "$[0]"],
	[{"type": "array", "items": {"type": "number"}, "minItems": 1.0}, [1.0], [], "$"],
	[{"enum": ["a", "b"]}, "b", "c", "$"],
	[{"type": "string", "pattern": "^[a-z]+$"}, "abc", "a1", "$"],
	[{"type": "string", "minLength": 1.0}, "a", "", "$"],
	[{"type": "number", "minimum": 0.0}, 0.0, -0.1, "$"],
	[{"type": "number", "exclusiveMinimum": 0.0}, 0.1, 0.0, "$"],
	[{"type": "object", "additionalProperties": false, "properties": {"a": {"type": "number"}}, "required": ["a"]}, {"a": 1.0}, {}, "$.a"],
	[{"type": "object", "additionalProperties": false, "properties": {"a": {"type": "number"}}}, {}, {"b": 1.0}, "$.b"],
	[{"type": "string", "x-referencia": "weapons"}, "laser", "nada", "$"],
]) -> void:
	var ids := {"weapons": {"laser": true}}
	assert_array(SchemaValidator.validate(good, schema, ids)).is_empty()
	assert_array(fields(SchemaValidator.validate(bad, schema, ids))).contains_exactly([field])


func test_rn_002_26_palavra_chave_desconhecida_e_problema() -> void:
	var schema := {
		"x-pasta": "ships", "type": "object", "additionalProperties": false, "required": ["id"],
		"properties": {"id": {"type": "string", "maxLength": 3.0}},
	}
	assert_array(fields(SchemaValidator.check_schema(schema))).contains_exactly(["$.properties.id.maxLength"])


func test_rn_002_26_schemas_do_repositorio_usam_so_o_que_o_jogo_entende() -> void:
	var files := DirAccess.get_files_at("res://data/schemas")
	assert_array(files).contains(["ship.json", "weapon.json", "projectile.json"])
	for file in files:
		var reader := StrictJson.new()
		assert_bool(reader.parse(FileAccess.get_file_as_string("res://data/schemas/" + file))).is_true()
		assert_array(SchemaValidator.check_schema(reader.value)).override_failure_message(file).is_empty()
