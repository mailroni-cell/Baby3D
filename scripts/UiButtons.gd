# TipTop - UiButtons.gd - signed: Claude Sonnet 5.5 2026-11-29
extends RefCounted

const LIFE := preload("res://scripts/Life.gd")

const TOP := 130.0

static func make(kind: String, px: float, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load("res://assets/ui/btn_%s.png" % kind)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = Vector2(px, px)
	b.size = Vector2(px, px)
	b.pivot_offset = Vector2(px, px) / 2.0
	b.z_index = 100
	b.button_down.connect(func():
		b.create_tween().tween_property(b, "scale", Vector2(0.88, 0.88), 0.08))
	b.button_up.connect(func():
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	if cb.is_valid():
		b.pressed.connect(cb)
	LIFE.glint(b, 0.5, 0.0)
	return b

static func _place(b: TextureButton, right_off: float) -> void:
	b.anchor_left = 1.0
	b.anchor_right = 1.0
	b.offset_left = -right_off - 96.0
	b.offset_right = -right_off
	b.offset_top = 14.0
	b.offset_bottom = 110.0

static func nav(parent: Control, back_cb: Callable, home_cb: Callable) -> void:
	var h := make("home", 96.0, home_cb)
	parent.add_child(h)
	_place(h, 14.0)
	var bk := make("back", 96.0, back_cb)
	parent.add_child(bk)
	_place(bk, 122.0)

static func home(parent: Control, cb: Callable) -> void:
	nav(parent, cb, cb)
