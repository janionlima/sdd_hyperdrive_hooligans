class_name Background
extends Node2D
## Fundo provisório que corre para a esquerda (RN-002-31).
##
## São duas cópias lado a lado: depois de andar a largura de uma, volta ao início sem emenda.

## Só visual, até a spec 006 trazer a rolagem definida pela fase.
const SPEED := 120.0
const STARS := 70
const HILLS := 6
const PATTERN_SEED := 2

var _area := Run.play_area()


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	position.x = -fposmod(SPEED * delta - position.x, _area.size.x)


## O que o fundo cobre agora.
func covered() -> Rect2:
	return Rect2(position, _area.size * Vector2(2, 1))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, covered().size), Palette.SKY)
	for copy in 2:
		_draw_copy(Vector2(_area.size.x * copy, 0))


## Tudo cabe na largura de uma cópia, para nada ser cortado na emenda.
func _draw_copy(offset: Vector2) -> void:
	var rng := SeededRng.new(PATTERN_SEED)
	var width := int(_area.size.x)
	var height := int(_area.size.y)
	for i in STARS:
		var radius := rng.next_int(2, 4)
		var at := Vector2(rng.next_int(radius, width - radius), rng.next_int(radius, height * 3 / 4))
		draw_circle(offset + at, radius, Palette.STAR)
	var step := _area.size.x / HILLS
	for i in HILLS:
		var peak := _area.size.y - rng.next_int(90, 220)
		var left := offset + Vector2(step * i, _area.size.y)
		draw_colored_polygon(
			PackedVector2Array([left, Vector2(left.x + step / 2.0, peak), left + Vector2(step, 0)]), Palette.HILL
		)
