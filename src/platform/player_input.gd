class_name PlayerInput
extends RefCounted
## Lê teclado, direcional e analógico como uma única direção (RN-002-01, RN-002-03).
##
## Cada grupo de ações é convertido antes de combinar: em uma ação só, a tecla venceria o analógico a meio
## curso em vez de se anularem.

const GROUPS: Array[String] = ["key", "dpad", "stick"]
const GAMEPAD_GROUPS: Array[String] = ["dpad", "stick"]
const SIDES: Array[String] = ["left", "right", "up", "down"]


func _init() -> void:
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func direction() -> Vector2i:
	var directions: Array[Vector2i] = []
	for group in GROUPS:
		var raw := Vector2(
			Input.get_action_raw_strength(group + "_right") - Input.get_action_raw_strength(group + "_left"),
			Input.get_action_raw_strength(group + "_down") - Input.get_action_raw_strength(group + "_up"),
		)
		directions.append(Movement.to_direction(raw, InputMap.action_get_deadzone(group + "_left")))
	return Movement.combine(directions)


## Sem isto, um controle desconectado em movimento poderia deixar a nave andando.
func _on_joy_connection_changed(_device: int, connected: bool) -> void:
	if connected:
		return
	for group in GAMEPAD_GROUPS:
		for side in SIDES:
			Input.action_release("%s_%s" % [group, side])
