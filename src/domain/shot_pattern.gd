class_name ShotPattern
extends RefCounted
## Distribuição dos projéteis de um disparo (RN-002-18).


## Alturas em relação ao centro da nave, com [param spacing] entre vizinhos.
static func heights(count: int, spacing: float) -> PackedFloat64Array:
	var result := PackedFloat64Array()
	for i in count:
		result.append((i - (count - 1) / 2.0) * spacing)
	return result
