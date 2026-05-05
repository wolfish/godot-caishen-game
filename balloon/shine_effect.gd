@tool
extends RichTextEffect
class_name ShineEffect

var bbcode: String = "shine"

func _process_custom_fx(charFx: CharFXTransform) -> bool:
	var phase: float = charFx.elapsed_time * 2.0 + charFx.relative_index * 0.4
	var t: float = (sin(phase) + 1.0) * 0.5
	var red: Color = Color(1.0, 0.1, 0.0, charFx.color.a)
	var yellow: Color = Color(1.0, 0.95, 0.0, charFx.color.a)

	charFx.color = red.lerp(yellow, t)
	return true
