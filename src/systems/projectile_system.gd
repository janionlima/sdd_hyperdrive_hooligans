class_name ProjectileSystem
extends Node
## Pool de projéteis em listas compactas, sem um nó para cada um (D1 em research.md da spec 002).
##
## Os ativos ocupam o início das listas; o restante está livre. Não supõe quem atirou.
## O índice de um projétil só vale até o próximo passo: ao liberar um, o último toma o seu lugar.

## Emitido uma vez por passo da partida, quando as posições já são as finais.
signal updated

const INITIAL_CAPACITY := 256

var _active := 0
var _xs := PackedFloat32Array()
var _ys := PackedFloat32Array()
var _velocities_x := PackedFloat32Array()
var _velocities_y := PackedFloat32Array()
var _radii := PackedFloat32Array()
var _damages := PackedFloat32Array()
var _types := PackedStringArray()


func _init(initial_capacity := INITIAL_CAPACITY) -> void:
	_resize(maxi(initial_capacity, 1))


## Dispara um projétil. [param delay] é há quantos segundos ele deveria ter saído: nasce já avançado.
## Sem um livre, a capacidade dobra (RN-002-23).
func spawn(
	position: Vector2, velocity: Vector2, radius: float, damage: float, type: String, delay := 0.0
) -> void:
	if _active == capacity():
		_resize(capacity() * 2)
	# Todos os campos são sobrescritos: nada resta do uso anterior (RN-002-22).
	_xs[_active] = position.x + velocity.x * delay
	_ys[_active] = position.y + velocity.y * delay
	_velocities_x[_active] = velocity.x
	_velocities_y[_active] = velocity.y
	_radii[_active] = radius
	_damages[_active] = damage
	_types[_active] = type
	_active += 1


## Move todos em linha reta (RN-002-19) e libera os que saíram inteiros da área de jogo (RN-002-21).
func advance(delta: float) -> void:
	var area := Run.play_area()
	var i := 0
	while i < _active:
		var x := _xs[i] + _velocities_x[i] * delta
		var y := _ys[i] + _velocities_y[i] * delta
		# Distância até o ponto mais próximo da área; zero para quem tem o centro dentro dela.
		var dx := x - clampf(x, area.position.x, area.end.x)
		var dy := y - clampf(y, area.position.y, area.end.y)
		if dx * dx + dy * dy >= _radii[i] * _radii[i]:
			_release(i)  # O último veio para cá e ainda não andou: repete o mesmo índice.
			continue
		_xs[i] = x
		_ys[i] = y
		i += 1


## Avisa que o passo terminou.
func publish() -> void:
	updated.emit()


func active_count() -> int:
	return _active


## Quantos projéteis existem, ativos ou livres. Nunca diminui.
func capacity() -> int:
	return _xs.size()


func position_of(index: int) -> Vector2:
	return Vector2(_xs[index], _ys[index])


func radius_of(index: int) -> float:
	return _radii[index]


func damage_of(index: int) -> float:
	return _damages[index]


func type_of(index: int) -> String:
	return _types[index]


func _release(index: int) -> void:
	_active -= 1
	_xs[index] = _xs[_active]
	_ys[index] = _ys[_active]
	_velocities_x[index] = _velocities_x[_active]
	_velocities_y[index] = _velocities_y[_active]
	_radii[index] = _radii[_active]
	_damages[index] = _damages[_active]
	_types[index] = _types[_active]


func _resize(size: int) -> void:
	_xs.resize(size)
	_ys.resize(size)
	_velocities_x.resize(size)
	_velocities_y.resize(size)
	_radii.resize(size)
	_damages.resize(size)
	_types.resize(size)
