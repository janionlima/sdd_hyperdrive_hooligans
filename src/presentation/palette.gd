class_name Palette
extends RefCounted
## Todas as cores do jogo. Nenhuma pode ser da família dos projéteis inimigos (RN-002-30).

const SHIP := Color("3fb8e8")
const SHIP_OUTLINE := Color("10243f")
const COCKPIT := Color("d8f6ff")
const HITBOX := Color("f4ff7a")
const PLAYER_SHOT := Color("7df0ff99")
const SKY := Color("1b2740")
const STAR := Color("51638a")
const HILL := Color("26375a")
const ERROR_TEXT := Color("f2f4f8")
const DEBUG_TEXT := Color("f2f4f8")


## Magenta e laranja brilhantes são só dos projéteis inimigos.
static func is_reserved(color: Color) -> bool:
	var hue := color.h * 360.0
	var family := (hue >= 285.0 and hue <= 345.0) or (hue >= 15.0 and hue <= 45.0)
	return family and color.s >= 0.5 and color.v >= 0.6
