class_name FloatingText
extends Label
## World-space floating damage, heal, EXP, and gold popup.

var _life: float = 0.0
var _duration: float = 0.9
var _velocity: Vector2 = Vector2(0.0, -58.0)


func setup(text_value: String, color: Color, scale_mult: float = 1.0) -> void:
	text = text_value
	modulate = color
	add_theme_font_size_override("font_size", int(round(20.0 * scale_mult)))
	add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.95))
	add_theme_constant_override("outline_size", 4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velocity = Vector2(randf_range(-16.0, 16.0), -64.0)


func _process(delta: float) -> void:
	_life += delta
	position += _velocity * delta
	_velocity.y *= 0.94
	var alpha: float = clampf(1.0 - (_life / _duration), 0.0, 1.0)
	modulate.a = alpha
	if _life >= _duration:
		queue_free()
