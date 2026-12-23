class_name SeededRng
extends RefCounted
## Gerador aleatório do domínio: a seed define toda a sequência (RN-001-14, RN-001-15, RN-001-23).

var _rng := RandomNumberGenerator.new()


func _init(seed_value: int) -> void:
	_rng.seed = seed_value


## Sorteia um inteiro entre [param from] e [param to], incluindo os dois.
func next_int(from: int, to: int) -> int:
	return _rng.randi_range(from, to)
