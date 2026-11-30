# TipTop - NamePrompt.gd - signed: Claude Sonnet 5.5 30/11/2026
extends Control

signal done

const SETTINGS := preload("res://scripts/Settings.gd")
const I18N := preload("res://scripts/I18N.gd")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 220
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.1, 0.25, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var pc := PanelContainer.new()
	pc.layout_direction = Control.LAYOUT_DIRECTION_LTR if I18N.is_ru() else Control.LAYOUT_DIRECTION_RTL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FFF6E3")
	sb.set_corner_radius_all(44)
	sb.set_content_margin_all(36)
	sb.border_width_bottom = 8
	sb.border_color = Color("#F2C26B")
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 24
	pc.add_theme_stylebox_override("panel", sb)
	center.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 20)
	vb.custom_minimum_size = Vector2(minf(620.0, get_viewport_rect().size.x - 80.0), 0)
	pc.add_child(vb)
	var t := Label.new()
	t.text = I18N.t("n_title")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 52)
	t.add_theme_color_override("font_color", Color("#2B2B3A"))
	vb.add_child(t)
	var le := LineEdit.new()
	le.max_length = 14
	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
	le.add_theme_font_size_override("font_size", 44)
	le.add_theme_color_override("font_color", Color("#2B2B3A"))
	le.custom_minimum_size = Vector2(0, 90)
	var lsb := StyleBoxFlat.new()
	lsb.bg_color = Color("#FFFFFF")
	lsb.set_corner_radius_all(28)
	lsb.border_width_bottom = 6
	lsb.border_color = Color("#C9D6E8")
	le.add_theme_stylebox_override("normal", lsb)
	le.add_theme_stylebox_override("focus", lsb)
	vb.add_child(le)
	vb.add_child(_btn(I18N.t("n_ok"), Color("#34C759"), func():
		SETTINGS.set_child_name(le.text)
		_finish()))
	vb.add_child(_btn(I18N.t("n_skip"), Color("#B7BFCC"), _finish))

func _btn(t: String, col: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 84)
	b.add_theme_font_size_override("font_size", 38)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color("#FFFFFF"))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.set_corner_radius_all(30)
		sb.border_width_bottom = 7
		sb.border_color = col.darkened(0.28)
		sb.set_content_margin_all(10)
		b.add_theme_stylebox_override(st, sb)
	b.pressed.connect(cb)
	return b

func _finish() -> void:
	SETTINGS.set_name_asked()
	done.emit()
	queue_free()
