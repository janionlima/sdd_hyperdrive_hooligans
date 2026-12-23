class_name SchemaValidator
extends RefCounted
## O subconjunto de JSON Schema que os schemas do projeto usam (RN-002-26).
## Contrato: specs/002-nave-pool-projeteis/contracts/validacao.md
##
## Os problemas são pares [campo, motivo]. Palavra-chave desconhecida é problema: ignorá-la faria o jogo
## aceitar o que tools/validar_dados.py recusa.

const TYPES: Array[String] = ["object", "array", "string", "number", "integer", "boolean"]
const KEYWORDS: Array[String] = [
	"type", "enum", "pattern", "minLength", "minimum", "exclusiveMinimum",
	"properties", "required", "additionalProperties", "items", "minItems",
	"x-pasta", "x-referencia", "$schema", "title", "description",
]


## Confere um schema inteiro e as convenções do projeto.
static func check_schema(schema: Dictionary) -> Array[Array]:
	var problems: Array[Array] = []
	var folder: Variant = schema.get("x-pasta")
	if not folder is String or folder == "schemas" or not _matches("^[a-z0-9_]+$", folder):
		problems.append(["$.x-pasta", "deve ser o nome de uma pasta de tipo em data/"])
	if not _is(schema.get("type"), "object"):
		problems.append(["$.type", "a raiz deve ser um objeto"])
	var required: Variant = schema.get("required")
	var properties: Variant = schema.get("properties")
	if not (required is Array and "id" in required and properties is Dictionary and "id" in properties):
		problems.append(["$.required", "'id' deve ser declarado e obrigatório"])
	_check_node(schema, "$", problems)
	return problems


## Confere um valor contra um schema já conferido. [param ids] traz os identificadores de cada pasta.
static func validate(value: Variant, schema: Dictionary, ids: Dictionary, field := "$") -> Array[Array]:
	var problems: Array[Array] = []
	if schema.has("type") and not _has_type(value, schema["type"]):
		problems.append([field, "%s não é do tipo %s" % [_text(value), schema["type"]]])
	if schema.has("enum") and not schema["enum"].any(func(option: Variant) -> bool: return _same(option, value)):
		problems.append([field, "%s não é um dos valores permitidos: %s" % [_text(value), _text(schema["enum"])]])
	if value is String:
		_validate_string(value, schema, ids, field, problems)
	elif value is float:
		if schema.has("minimum") and value < schema["minimum"]:
			problems.append([field, "%s é menor que o mínimo, %s" % [_text(value), _text(schema["minimum"])]])
		if schema.has("exclusiveMinimum") and value <= schema["exclusiveMinimum"]:
			problems.append([field, "%s deve ser maior que %s" % [_text(value), _text(schema["exclusiveMinimum"])]])
	elif value is Array:
		if value.size() < schema.get("minItems", 0):
			problems.append([field, "tem %d item(ns); o mínimo é %s" % [value.size(), _text(schema["minItems"])]])
		if schema.has("items"):
			for i in value.size():
				problems.append_array(validate(value[i], schema["items"], ids, "%s[%d]" % [field, i]))
	elif value is Dictionary:
		_validate_object(value, schema, ids, field, problems)
	return problems


static func _validate_string(value: String, schema: Dictionary, ids: Dictionary, field: String, problems: Array[Array]) -> void:
	if schema.has("pattern") and not _matches(schema["pattern"], value):
		problems.append([field, "%s não segue o padrão %s" % [_text(value), schema["pattern"]]])
	if value.length() < schema.get("minLength", 0):
		problems.append([field, "%s tem menos de %s caractere(s)" % [_text(value), _text(schema["minLength"])]])
	if schema.has("x-referencia") and not ids.get(schema["x-referencia"], {}).has(value):
		problems.append([field, "não existe item %s em data/%s/" % [_text(value), schema["x-referencia"]]])


static func _validate_object(value: Dictionary, schema: Dictionary, ids: Dictionary, field: String, problems: Array[Array]) -> void:
	var declared: Dictionary = schema.get("properties", {})
	for name: String in schema.get("required", []):
		if not value.has(name):
			problems.append(["%s.%s" % [field, name], "campo obrigatório ausente"])
	for name: String in value:
		var path := "%s.%s" % [field, name]
		if declared.has(name):
			problems.append_array(validate(value[name], declared[name], ids, path))
		elif schema.has("additionalProperties"):
			problems.append([path, "campo não declarado no schema"])


## Confere um schema ou subschema; cada um descreve um valor do dado.
static func _check_node(node: Variant, field: String, problems: Array[Array]) -> void:
	if not node is Dictionary:
		problems.append([field, "deve ser um objeto que descreve o valor"])
		return
	var broken := false
	for keyword: String in node:
		var reason := "palavra-chave que o jogo não entende"
		if keyword in KEYWORDS:
			reason = _keyword_error(keyword, node[keyword])
		if reason != "":
			problems.append(["%s.%s" % [field, keyword], reason])
			broken = true
	if broken:
		return
	if not (node.has("type") or node.has("enum")):
		problems.append([field, "aceita qualquer valor; declare o tipo"])
	if _is(node.get("type"), "object") and not node.has("additionalProperties"):
		problems.append([field, "todo objeto deve declarar \"additionalProperties\": false"])
	if _is(node.get("type"), "array") and not node.has("items"):
		problems.append([field, "toda lista deve declarar 'items'"])
	for name: String in node.get("properties", {}):
		_check_node(node["properties"][name], "%s.properties.%s" % [field, name], problems)
	if node.has("items"):
		_check_node(node["items"], "%s.items" % field, problems)


static func _keyword_error(keyword: String, content: Variant) -> String:
	match keyword:
		"type":
			return "" if content is String and content in TYPES else "deve ser um destes tipos: %s" % ", ".join(TYPES)
		"enum":
			return "" if content is Array and not content.is_empty() else "deve ser uma lista com valores"
		"required":
			var names: bool = content is Array and content.all(func(name: Variant) -> bool: return name is String)
			return "" if names else "deve ser uma lista de nomes"
		"properties":
			return "" if content is Dictionary else "deve ser um objeto"
		"additionalProperties":
			return "" if content is bool and not content else "deve ser false"
		"minimum", "exclusiveMinimum":
			return "" if content is float else "deve ser um número"
		"minLength", "minItems":
			return "" if _has_type(content, "integer") and content >= 0 else "deve ser um inteiro não negativo"
		"pattern":
			var valid: bool = content is String and RegEx.create_from_string(content, false).is_valid()
			return "" if valid else "deve ser uma expressão regular"
	return ""


static func _has_type(value: Variant, type: String) -> bool:
	match type:
		"object":
			return value is Dictionary
		"array":
			return value is Array
		"string":
			return value is String
		"number":
			return value is float
		"integer":
			return value is float and value == floorf(value)
		"boolean":
			return value is bool
	return false


## Comparar tipos diferentes com == é erro no GDScript.
static func _same(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b


static func _is(value: Variant, text: String) -> bool:
	return value is String and value == text


static func _matches(pattern: String, value: String) -> bool:
	return RegEx.create_from_string(pattern).search(value) != null


static func _text(value: Variant) -> String:
	if value is float and value == floorf(value) and absf(value) < 1e15:
		return str(int(value))
	return JSON.stringify(value)
