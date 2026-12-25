class_name FireTimer
extends RefCounted
## Cadência de uma arma, sem depender do tamanho do passo (RN-002-15, RN-002-16).

## Em segundos: parcelas de 1/60 não somam exatamente o intervalo.
const TOLERANCE := 0.000001

var _interval: float
var _until_next := 0.0


func _init(interval: float) -> void:
	_interval = interval


## Avança o tempo e devolve há quantos segundos cada disparo do passo deveria ter ocorrido.
func advance(delta: float) -> PackedFloat64Array:
	var delays := PackedFloat64Array()
	_until_next -= delta
	while _until_next <= TOLERANCE:
		delays.append(maxf(-_until_next, 0.0))
		_until_next += _interval
	return delays
