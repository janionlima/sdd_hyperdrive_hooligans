class_name DataFiles
extends RefCounted
## Lê do disco os dados do jogo e os entrega ao [DataCatalog] (RN-002-26).


## Lê os schemas e os itens das [param folders] de [code]data/[/code], a partir de [param root].
static func load_catalog(root: String, folders: Array[String]) -> DataCatalog:
	var texts := {}
	var problems: Array[DataProblem] = []
	for folder: String in ["schemas"] + folders:
		_read_folder(root, "data/" + folder, texts, problems)
	return DataCatalog.new(texts, folders, problems)


static func _read_folder(root: String, folder: String, texts: Dictionary, problems: Array[DataProblem]) -> void:
	var absolute := root.path_join(folder)
	if not DirAccess.dir_exists_absolute(absolute):
		return
	for subfolder in DirAccess.get_directories_at(absolute):
		_read_folder(root, folder.path_join(subfolder), texts, problems)
	for name in DirAccess.get_files_at(absolute):
		if name.get_extension().to_lower() != "json":
			continue
		var path := folder.path_join(name)
		var file := FileAccess.open(root.path_join(path), FileAccess.READ)
		if file == null:
			problems.append(DataProblem.new(path, "", "o arquivo não pôde ser lido"))
			continue
		var bytes := file.get_buffer(file.get_length())
		var text := bytes.get_string_from_utf8()
		if text.to_utf8_buffer() == bytes:
			texts[path] = text
		else:
			problems.append(DataProblem.new(path, "", "o arquivo não está em UTF-8"))
