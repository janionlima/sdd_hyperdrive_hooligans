class_name DebugHullLabel
extends Label
## Mostra o casco informado pelo comando de depuração (RN-002-27).

const FONT_SIZE := 32
const MARGIN := Vector2(40, 30)


func _init(command: DebugDamage) -> void:
	position = MARGIN
	add_theme_font_size_override("font_size", FONT_SIZE)
	add_theme_color_override("font_color", Palette.DEBUG_TEXT)
	command.hull_reported.connect(_on_hull_reported)


func _on_hull_reported(current: float, maximum: float) -> void:
	text = "Casco: %d / %d (depuração)" % [roundi(current), roundi(maximum)]
