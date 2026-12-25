class_name Ship
extends Node2D
## A nave do jogador, criada a partir do seu dado. A posição é o centro do desenho.

var speed: float
var size: Vector2


func _init(data: Dictionary) -> void:
	speed = data["velocidade"]
	size = Vector2(data["tamanho"]["largura"], data["tamanho"]["altura"])


## Move a nave sem que o desenho saia de [param area] (RN-002-02, RN-002-04).
func move(direction: Vector2i, delta: float, area: Rect2) -> void:
	position = Movement.keep_inside(position + Movement.displacement(direction, speed, delta), size, area)


## De onde saem os disparos (RN-002-15).
func front() -> Vector2:
	return position + Vector2(size.x / 2.0, 0)
