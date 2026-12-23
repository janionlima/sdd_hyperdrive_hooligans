class_name DataErrorScreen
extends CanvasLayer
## Mostra por que a partida não pôde começar (RN-002-26).

const MARGIN := 60
const FONT_SIZE := 28

var _label := Label.new()


func _init(problems: Array[DataProblem]) -> void:
	var lines := problems.map(func(problem: DataProblem) -> String: return "• %s" % problem)
	_label.text = "A partida não pode começar: há problemas nos dados do jogo.\n\n" + "\n".join(lines)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", Palette.ERROR_TEXT)
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MARGIN)
	add_child(_label)


func text() -> String:
	return _label.text
