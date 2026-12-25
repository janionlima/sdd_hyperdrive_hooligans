class_name ProjectileSystem
extends Node
## Projéteis em listas compactas, sem um nó para cada um (D1 em research.md da spec 002).
##
## Não supõe quem atirou. O índice de um projétil só vale até o próximo passo.

## Emitido uma vez por passo da partida, quando as posições já são as finais.
signal updated

var _xs := PackedFloat32Array()
var _ys := PackedFloat32Array()
var _velocities_x := PackedFloat32Array()
var _velocities_y := PackedFloat32Array()
var _radii := PackedFloat32Array()
var _damages := PackedFloat32Array()
var _types := PackedStringArray()


## Dispara um projétil. [param delay] é há quantos segundos ele deveria ter saído: nasce já avançado.
func spawn(
	position: Vector2, velocity: Vector2, radius: float, damage: float, type: String, delay := 0.0
) -> void:
	_xs.append(position.x + velocity.x * delay)
	_ys.append(position.y + velocity.y * delay)
	_velocities_x.append(velocity.x)
	_velocities_y.append(velocity.y)
	_radii.append(radius)
	_damages.append(damage)
	_types.append(type)


## Move todos em linha reta (RN-002-19).
func advance(delta: float) -> void:
	for i in active_count():
		_xs[i] += _velocities_x[i] * delta
		_ys[i] += _velocities_y[i] * delta


## Avisa que o passo terminou.
func publish() -> void:
	updated.emit()


func active_count() -> int:
	return _xs.size()


func position_of(index: int) -> Vector2:
	return Vector2(_xs[index], _ys[index])


func radius_of(index: int) -> float:
	return _radii[index]


func damage_of(index: int) -> float:
	return _damages[index]


func type_of(index: int) -> String:
	return _types[index]
