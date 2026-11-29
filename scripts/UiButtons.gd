# TipTop - UiButtons.gd - signed: Claude Sonnet 5.5 2026-11-28
extends RefCounted

static func make(kind: String, px: float, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load("res://assets/ui/btn_%s.png" % kind)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.custom_minimum_size = Vector2(px, px)
	b.size = Vector2(px, px)
	b.pivot_offset = Vector2(px, px) / 2.0
	b.z_index = 100
	b.button_down.connect(func():
		b.create_tween().tween_property(b, "scale", Vector2(0.9, 0.9), 0.08))
	b.button_up.connect(func():
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	if cb.is_valid():
		b.pressed.connect(cb)
	return b

static func home(parent: Control, cb: Callable) -> TextureButton:
	var b := make("home", 96.0, cb)
	b.position = Vector2(16, 16)
	parent.add_child(b)
	return b
