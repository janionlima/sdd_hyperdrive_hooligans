class_name Ship
extends Node2D
## A nave do jogador, criada a partir do seu dado. A posição é o centro do desenho e da hitbox.

var speed: float
var size: Vector2
var hitbox_radius: float
var hull: Hull


func _init(data: Dictionary) -> void:
	speed = data["velocidade"]
	size = Vector2(data["tamanho"]["largura"], data["tamanho"]["altura"])
	hitbox_radius = data["hitbox_raio"]
	hull = Hull.new(data["casco_max"], data["invulnerabilidade_s"])


## Move a nave sem que o desenho saia de [param area] (RN-002-02, RN-002-04).
func move(direction: Vector2i, delta: float, area: Rect2) -> void:
	position = Movement.keep_inside(position + Movement.displacement(direction, speed, delta), size, area)


## Aplica o dano pelas regras do casco e anuncia o resultado (RN-002-10, RN-002-13).
func take_damage(amount: float) -> void:
	match hull.take_damage(amount):
		Hull.Result.HURT:
			Events.ship_invulnerability_started.emit()
		Hull.Result.FATAL:
			Events.ship_destroyed.emit()


## Avança a contagem da invulnerabilidade.
func advance(delta: float) -> void:
	if hull.advance(delta):
		Events.ship_invulnerability_ended.emit()


## De onde saem os disparos (RN-002-15).
func front() -> Vector2:
	return position + Vector2(size.x / 2.0, 0)
