class_name StrictJson
extends RefCounted
## Leitor de JSON estrito (RN-002-26). O [JSON] do Godot aceita chave repetida, vírgula sobrando,
## [code]01[/code], [code]1.[/code] e [code]1e999[/code], que tools/validar_dados.py recusa.

const MAX_DEPTH := 100
const BLANKS := " \t\r\n"
const LITERALS := {"true": true, "false": false, "null": null}
const ESCAPES := {
	"\"": "\"", "\\": "\\", "/": "/", "b": "\b", "f": "\f", "n": "\n", "r": "\r", "t": "\t",
}

static var _number := RegEx.create_from_string("\\G-?(0|[1-9][0-9]*)(\\.[0-9]+)?([eE][+-]?[0-9]+)?")
static var _hex := RegEx.create_from_string("\\G[0-9a-fA-F]{4}")

## Conteúdo lido, se [method parse] devolveu [code]true[/code].
var value: Variant
## Motivo da recusa, em português; vazio em caso de sucesso.
var error := ""

var _text := ""
var _at := 0


func parse(text: String) -> bool:
	_text = text
	_at = 0
	value = null
	error = ""
	var parsed: Variant = _read_value(0)
	_skip_blanks()
	if error == "" and _at < _text.length():
		_fail_here()
	if error != "":
		return false
	value = parsed
	return true


func _read_value(depth: int) -> Variant:
	_skip_blanks()
	if depth > MAX_DEPTH:
		_fail("JSON com aninhamento excessivo")
		return null
	match _peek():
		"{":
			return _read_object(depth)
		"[":
			return _read_array(depth)
		"\"":
			return _read_string()
	for literal: String in LITERALS:
		if _text.substr(_at, literal.length()) == literal:
			_at += literal.length()
			return LITERALS[literal]
	return _read_number()


func _read_object(depth: int) -> Dictionary:
	var object := {}
	_at += 1
	_skip_blanks()
	if _accept("}"):
		return object
	while error == "":
		_skip_blanks()
		if _peek() != "\"":
			_fail_here()
			break
		var key := _read_string()
		_skip_blanks()
		if error == "" and not _accept(":"):
			_fail_here()
		if error != "":
			break
		var item: Variant = _read_value(depth + 1)
		if error == "" and object.has(key):
			_fail("chave repetida no mesmo objeto: '%s'" % key)
		object[key] = item
		_skip_blanks()
		if error != "" or _accept("}"):
			break
		if not _accept(","):
			_fail_here()
	return object


func _read_array(depth: int) -> Array:
	var array := []
	_at += 1
	_skip_blanks()
	if _accept("]"):
		return array
	while error == "":
		array.append(_read_value(depth + 1))
		_skip_blanks()
		if error != "" or _accept("]"):
			break
		if not _accept(","):
			_fail_here()
	return array


func _read_string() -> String:
	var parts := PackedStringArray()
	_at += 1
	while true:
		var character := _peek()
		if character == "" or character.unicode_at(0) < 0x20:
			_fail_here()
			break
		if character == "\"":
			_at += 1
			break
		if character == "\\":
			var escaped := _read_escape()
			if error != "":
				break
			parts.append(escaped)
		else:
			parts.append(character)
			_at += 1
	return "".join(parts)


func _read_escape() -> String:
	var kind := _text.substr(_at + 1, 1)
	if ESCAPES.has(kind):
		_at += 2
		return ESCAPES[kind]
	var code := _hex_at(_at)
	var size := 6
	if code >= 0xD800 and code < 0xDC00:  # par de códigos: um caractere acima de U+FFFF
		var low := _hex_at(_at + 6)
		code = 0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00) if low >= 0xDC00 and low < 0xE000 else -1
		size = 12
	if code <= 0 or (code >= 0xDC00 and code < 0xE000):
		_fail_here()
		return ""
	_at += size
	return char(code)


## Código de um [code]\uXXXX[/code] na posição, ou -1.
func _hex_at(position: int) -> int:
	if _text.substr(position, 2) != "\\u":
		return -1
	var found := _hex.search(_text, position + 2)
	return found.get_string().hex_to_int() if found else -1


func _read_number() -> float:
	var found := _number.search(_text, _at)
	if found == null:
		_fail_here()
		return 0.0
	var number := found.get_string().to_float()
	if not is_finite(number):
		_fail("número grande demais: %s" % found.get_string())
	_at = found.get_end()
	return number


func _peek() -> String:
	return _text.substr(_at, 1)


func _accept(character: String) -> bool:
	if _peek() != character:
		return false
	_at += 1
	return true


func _skip_blanks() -> void:
	while _at < _text.length() and BLANKS.contains(_text[_at]):
		_at += 1


func _fail_here() -> void:
	var before := _text.substr(0, _at)
	var line := before.count("\n") + 1
	var column := _at - before.rfind("\n")
	_fail("JSON malformado na linha %d, coluna %d" % [line, column])


## Só o primeiro erro é guardado: os seguintes são consequência dele.
func _fail(reason: String) -> void:
	if error == "":
		error = reason
