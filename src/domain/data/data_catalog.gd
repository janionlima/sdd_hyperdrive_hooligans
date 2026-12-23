class_name DataCatalog
extends RefCounted
## Os dados do jogo, conferidos com as mesmas regras de tools/validar_dados.py (RN-002-26).
##
## Recebe textos, e não arquivos: quem lê o disco é [DataFiles].

const SCHEMAS := "data/schemas/"

## Todos os problemas, em ordem estável. Com algum, os dados não devem ser usados.
var problems: Array[DataProblem] = []

var _items := {}  # pasta -> id -> conteúdo
var _schemas := {}  # pasta -> schema, ou null se ele tem problema


## [param files] associa cada caminho, como [code]data/ships/nave.json[/code], ao seu texto.
## Com [param folders], só os schemas dessas pastas são conferidos.
func _init(files: Dictionary, folders: Array[String] = [], found_before: Array[DataProblem] = []) -> void:
	problems.append_array(found_before)
	var paths := files.keys()
	paths.sort()
	_read_schemas(files, paths, folders)
	_read_items(files, paths)
	problems.sort_custom(func(a: DataProblem, b: DataProblem) -> bool: return str(a) < str(b))


## Conteúdo do item, ou um dicionário vazio se ele não existe.
func find(folder: String, id: String) -> Dictionary:
	return _items.get(folder, {}).get(id, {})


func _read_schemas(files: Dictionary, paths: Array, folders: Array[String]) -> void:
	var read := {}  # arquivo -> schema
	var owners := {}  # pasta -> arquivos
	for path: String in paths:
		if not path.begins_with(SCHEMAS):
			continue
		var schema: Variant = _parse(path, files[path])
		if schema == null:
			continue
		if not schema is Dictionary:
			_add(path, "", "o schema deve ser um objeto")
			continue
		var folder: Variant = schema.get("x-pasta")
		if not folders.is_empty() and folder is String and folder not in folders:
			continue
		read[path] = schema
		if folder is String:
			owners.get_or_add(folder, []).append(path)

	for path: String in read:
		for problem in SchemaValidator.check_schema(read[path]):
			_add(path, problem[0], problem[1])
		_check_references(path, read[path], "$", owners)
	for folder: String in owners:
		if owners[folder].size() > 1:
			for path: String in owners[folder]:
				_add(path, "$.x-pasta", "a pasta '%s' tem mais de um schema" % folder)
	for folder: String in owners:
		var broken := problems.any(func(p: DataProblem) -> bool: return p.file in owners[folder])
		_schemas[folder] = null if broken else read[owners[folder][0]]


func _check_references(path: String, node: Variant, field: String, owners: Dictionary) -> void:
	if not node is Dictionary:
		return
	if node.has("x-referencia") and not (node["x-referencia"] is String and owners.has(node["x-referencia"])):
		_add(path, field + ".x-referencia", "aponta para uma pasta sem schema: %s" % node["x-referencia"])
	if node.get("properties") is Dictionary:
		for name: String in node["properties"]:
			_check_references(path, node["properties"][name], "%s.properties.%s" % [field, name], owners)
	_check_references(path, node.get("items"), field + ".items", owners)


func _read_items(files: Dictionary, paths: Array) -> void:
	var read: Array[Dictionary] = []
	var owners := {}  # pasta -> id -> arquivos
	for path: String in paths:
		if path.begins_with(SCHEMAS):
			continue
		var parts := path.split("/")
		if parts.size() < 3:
			_add(path, "", "está fora das pastas de tipo de data/")
			continue
		var folder := parts[1]
		var content: Variant = _parse(path, files[path])
		if content == null:
			continue
		if not _schemas.has(folder):
			_add(path, "", "o tipo '%s' não tem schema" % folder)
			continue
		if not content is Dictionary:
			_add(path, "", "deve conter um único item, em um objeto")
			continue
		read.append({"path": path, "folder": folder, "content": content})
		if content.get("id") is String:
			var id: String = content["id"]
			owners.get_or_add(folder, {}).get_or_add(id, []).append(path)
			_items.get_or_add(folder, {})[id] = content
			if id != path.get_file().get_basename():
				_add(path, "$.id", "'%s' é diferente do nome do arquivo" % id)

	for folder: String in owners:
		for id: String in owners[folder]:
			if owners[folder][id].size() > 1:
				for path: String in owners[folder][id]:
					_add(path, "$.id", "identificador repetido: '%s'" % id)
	for item in read:
		# Com o schema quebrado, o problema já foi relatado nele.
		if _schemas[item["folder"]] != null:
			for problem in SchemaValidator.validate(item["content"], _schemas[item["folder"]], owners):
				_add(item["path"], problem[0], problem[1])


## Devolve null e registra o problema se o texto não é JSON.
func _parse(path: String, text: String) -> Variant:
	var reader := StrictJson.new()
	if not reader.parse(text):
		_add(path, "", reader.error)
		return null
	if reader.value == null:
		_add(path, "", "deve conter um objeto")
	return reader.value


func _add(file: String, field: String, reason: String) -> void:
	problems.append(DataProblem.new(file, field, reason))
