class_name ShipView
extends Node2D
## Desenho provisório da nave, com o tamanho definido no seu dado. Deve ser filho dela.

const OUTLINE := 4.0
const DOT_POINTS := 24
## Em segundos: metade do período escura, metade normal.
const BLINK_PERIOD := 0.2
const BLINK_ALPHA := 0.25

## Contornos em fração do tamanho, com o centro na origem e a frente para a direita.
const HULL: Array[Vector2] = [
	Vector2(0.5, 0.0), Vector2(0.1, -0.22), Vector2(-0.3, -0.5), Vector2(-0.22, -0.18),
	Vector2(-0.5, -0.18), Vector2(-0.5, 0.18), Vector2(-0.22, 0.18), Vector2(-0.3, 0.5), Vector2(0.1, 0.22),
]
const WINDOW: Array[Vector2] = [
	Vector2(0.32, 0.0), Vector2(0.12, -0.12), Vector2(0.0, 0.0), Vector2(0.12, 0.12),
]

## Mostra a hitbox. É um nó à parte porque não pisca (RN-002-12).
var hitbox_dot := Polygon2D.new()

var _size: Vector2
var _blinking := false
var _blink_time := 0.0


func _init(size: Vector2, hitbox_radius: float) -> void:
	_size = size
	hitbox_dot.color = Palette.HITBOX
	hitbox_dot.polygon = PackedVector2Array(range(DOT_POINTS).map(
		func(i: int) -> Vector2: return Vector2.from_angle(TAU * i / DOT_POINTS) * hitbox_radius
	))
	add_child(hitbox_dot)
	Events.ship_invulnerability_started.connect(_set_blinking.bind(true))
	Events.ship_invulnerability_ended.connect(_set_blinking.bind(false))
	Events.ship_destroyed.connect(hide)


func _process(delta: float) -> void:
	advance(delta)


## Pisca só a nave: [member self_modulate] não afeta o ponto (RN-002-10).
func advance(delta: float) -> void:
	if not _blinking:
		return
	_blink_time += delta
	self_modulate.a = BLINK_ALPHA if fmod(_blink_time, BLINK_PERIOD) < BLINK_PERIOD / 2.0 else 1.0


func _set_blinking(blinking: bool) -> void:
	_blinking = blinking
	_blink_time = 0.0
	self_modulate.a = BLINK_ALPHA if blinking else 1.0


func _draw() -> void:
	# O contorno fica para dentro, para o desenho não passar do tamanho da nave.
	draw_colored_polygon(_scaled(HULL, _size), Palette.SHIP_OUTLINE)
	draw_colored_polygon(_scaled(HULL, _size - Vector2.ONE * OUTLINE * 2.0), Palette.SHIP)
	draw_colored_polygon(_scaled(WINDOW, _size), Palette.COCKPIT)


func _scaled(points: Array[Vector2], size: Vector2) -> PackedVector2Array:
	return PackedVector2Array(points.map(func(point: Vector2) -> Vector2: return point * size))
