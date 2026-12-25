class_name Hull
extends RefCounted
## Casco da nave: dano e invulnerabilidade (RN-002-06 a RN-002-09).

enum Result { IGNORED, HURT, FATAL }

## Em segundos: 60 parcelas de 1/60 não somam exatamente 1.
const TOLERANCE := 0.000001

var current: float
var maximum: float
var invulnerability_s: float

var _invulnerable_for := 0.0


func _init(p_maximum: float, p_invulnerability_s: float) -> void:
	maximum = p_maximum
	current = maximum
	invulnerability_s = p_invulnerability_s


func take_damage(amount: float) -> Result:
	if amount <= 0.0 or is_invulnerable() or is_destroyed():
		return Result.IGNORED
	current = maxf(current - amount, 0.0)
	if is_destroyed():
		return Result.FATAL
	_invulnerable_for = invulnerability_s
	return Result.HURT


## Avança o tempo e devolve se a invulnerabilidade terminou agora.
func advance(delta: float) -> bool:
	if not is_invulnerable():
		return false
	_invulnerable_for -= delta
	if _invulnerable_for <= TOLERANCE:
		_invulnerable_for = 0.0
	return not is_invulnerable()


func is_invulnerable() -> bool:
	return _invulnerable_for > 0.0


func is_destroyed() -> bool:
	return current <= 0.0
