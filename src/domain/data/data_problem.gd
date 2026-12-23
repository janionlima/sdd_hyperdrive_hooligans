class_name DataProblem
extends RefCounted
## Um problema nos dados do jogo, no mesmo formato de tools/validar_dados.py (RN-002-26).

var file: String
var field: String
var reason: String


func _init(p_file: String, p_field: String, p_reason: String) -> void:
	file = p_file
	field = p_field
	reason = p_reason


func _to_string() -> String:
	return ": ".join([file, field, reason].filter(func(part: String) -> bool: return part != ""))
