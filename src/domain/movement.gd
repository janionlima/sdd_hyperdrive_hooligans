class_name Movement
extends RefCounted
## Movimento da nave: 8 direções, velocidade única e limites da área (RN-002-01 a RN-002-04).


## A direção mais próxima, entre as 8, ou zero dentro da zona neutra.
static func to_direction(raw: Vector2, dead_zone: float) -> Vector2i:
	if raw.length() <= dead_zone:
		return Vector2i.ZERO
	var snapped_angle := snappedf(raw.angle(), PI / 4.0)
	return Vector2i(Vector2.from_angle(snapped_angle).round())


## Une as direções de vários comandos: as opostas se anulam, e as iguais não se somam.
static func combine(directions: Array[Vector2i]) -> Vector2i:
	var sum := Vector2i.ZERO
	for direction in directions:
		sum += direction
	return sum.sign()


## Deslocamento em [param delta] segundos, do mesmo tamanho em todas as direções.
static func displacement(direction: Vector2i, speed: float, delta: float) -> Vector2:
	return Vector2(direction).normalized() * speed * delta


## A posição mais próxima em que um desenho de tamanho [param size], centrado nela, cabe em [param area].
static func keep_inside(position: Vector2, size: Vector2, area: Rect2) -> Vector2:
	return position.clamp(area.position + size / 2.0, area.end - size / 2.0)
