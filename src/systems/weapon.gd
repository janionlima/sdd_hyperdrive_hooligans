class_name Weapon
extends RefCounted
## Arma que dispara sozinha para a direita (RN-002-15 a RN-002-18). Nesta spec, sempre no nível 1.

var data: Dictionary

var _projectile_data: Dictionary
var _level: Dictionary
var _timer: FireTimer
var _heights: PackedFloat64Array


func _init(p_data: Dictionary, projectile_data: Dictionary) -> void:
	data = p_data
	_projectile_data = projectile_data
	_level = data["niveis"][0]
	_timer = FireTimer.new(_level["cadencia_s"])
	_heights = ShotPattern.heights(int(_level["projeteis"]), data["espacamento"])


## Faz os disparos devidos em [param delta] segundos, a partir de [param muzzle].
func advance(delta: float, muzzle: Vector2, projectiles: ProjectileSystem) -> void:
	var velocity := Vector2.RIGHT * float(_projectile_data["velocidade"])
	for delay in _timer.advance(delta):
		for height in _heights:
			projectiles.spawn(
				muzzle + Vector2(0, height), velocity, _projectile_data["raio"], _level["dano"],
				_projectile_data["id"], delay
			)
