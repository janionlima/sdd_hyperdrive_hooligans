class_name ShipView
extends Node2D
## Desenho provisório da nave, com o tamanho definido no seu dado. Deve ser filho dela.

const OUTLINE := 4.0

## Contornos em fração do tamanho, com o centro na origem e a frente para a direita.
const HULL: Array[Vector2] = [
	Vector2(0.5, 0.0), Vector2(0.1, -0.22), Vector2(-0.3, -0.5), Vector2(-0.22, -0.18),
	Vector2(-0.5, -0.18), Vector2(-0.5, 0.18), Vector2(-0.22, 0.18), Vector2(-0.3, 0.5), Vector2(0.1, 0.22),
]
const WINDOW: Array[Vector2] = [
	Vector2(0.32, 0.0), Vector2(0.12, -0.12), Vector2(0.0, 0.0), Vector2(0.12, 0.12),
]

var _size: Vector2


func _init(size: Vector2) -> void:
	_size = size


func _draw() -> void:
	# O contorno fica para dentro, para o desenho não passar do tamanho da nave.
	draw_colored_polygon(_scaled(HULL, _size), Palette.SHIP_OUTLINE)
	draw_colored_polygon(_scaled(HULL, _size - Vector2.ONE * OUTLINE * 2.0), Palette.SHIP)
	draw_colored_polygon(_scaled(WINDOW, _size), Palette.COCKPIT)


func _scaled(points: Array[Vector2], size: Vector2) -> PackedVector2Array:
	return PackedVector2Array(points.map(func(point: Vector2) -> Vector2: return point * size))
