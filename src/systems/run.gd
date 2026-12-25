class_name Run
extends Node2D
## Uma partida. [method advance] é o único ponto que move o tempo do jogo.

## Onde a nave começa, em fração da área de jogo.
const START := Vector2(0.2, 0.5)

var ship: Ship
var weapon: Weapon
var projectiles := ProjectileSystem.new()

var _read_direction: Callable


## [param read_direction] devolve a direção comandada, como [method PlayerInput.direction].
func _init(
	ship_data: Dictionary, weapon_data: Dictionary, projectile_data: Dictionary, read_direction: Callable
) -> void:
	weapon = Weapon.new(weapon_data, projectile_data)
	_read_direction = read_direction
	ship = Ship.new(ship_data)
	ship.position = play_area().size * START
	add_child(ship)
	add_child(projectiles)


## A resolução lógica do jogo, igual em qualquer tela (RN-002-05).
static func play_area() -> Rect2:
	return Rect2(
		0, 0,
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height"),
	)


func _physics_process(delta: float) -> void:
	advance(delta)


## A ordem é fixa: o projétil recém-disparado já nasce no lugar certo e não avança de novo.
## Destruída a nave, só os projéteis seguem (RN-002-14).
func advance(delta: float) -> void:
	var in_action := not ship.hull.is_destroyed()
	if in_action:
		ship.move(_read_direction.call(), delta, play_area())
		ship.advance(delta)
	projectiles.advance(delta)
	if in_action:
		weapon.advance(delta, ship.front(), projectiles)
	projectiles.publish()
