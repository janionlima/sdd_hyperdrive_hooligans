class_name DebugDamage
extends Node
## Comando de depuração (tecla K) que causa dano à nave pelas regras normais (RN-002-27, RN-002-28).

## O casco depois de cada acionamento, mesmo quando o dano foi ignorado.
signal hull_reported(current: float, maximum: float)

## Só ferramenta de teste: não é balanceamento.
const AMOUNT := 10.0

var enabled: bool

var _ship: Ship


func _init(ship: Ship, p_enabled := OS.is_debug_build()) -> void:
	_ship = ship
	enabled = p_enabled


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or not event.is_action_pressed("debug_damage"):
		return
	_ship.take_damage(AMOUNT)
	print("depuração: casco %s de %s" % [_ship.hull.current, _ship.hull.maximum])
	hull_reported.emit(_ship.hull.current, _ship.hull.maximum)
