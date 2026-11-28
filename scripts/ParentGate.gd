# TipTop - ParentGate.gd - signed: Claude Sonnet 5.5 2026-11-28
extends Control

signal closed

const SETTINGS := preload("res://scripts/Settings.gd")
const LEVEL_NAMES := ["גילוי חופשי", "מצא אותו: 2 אפשרויות", "מצא אותו: 4 אפשרויות", "מצא אותו: 6 אפשרויות"]

var _box: VBoxContainer
var _answer := 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FFFFFF")
	sb.set_corner_radius_all(36)
	sb.set_content_margin_all(32)
	pc.add_theme_stylebox_override("panel", sb)
	center.add_child(pc)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 16)
	_box.custom_minimum_size = Vector2(460, 0)
	pc.add_child(_box)
	_show_question()

func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()

func _label(t: String) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 38)
	l.add_theme_color_override("font_color", Color("#333333"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", 36)
	b.custom_minimum_size = Vector2(0, 84)
	b.pressed.connect(cb)
	return b

func _show_question() -> void:
	_clear()
	var a := randi_range(6, 9)
	var b := randi_range(4, 9)
	_answer = a + b
	_box.add_child(_label("שער הורים"))
	_box.add_child(_label("%d + %d = ?" % [a, b]))
	var opts: Array = [_answer, _answer + randi_range(1, 3), _answer - randi_range(1, 3)]
	opts.shuffle()
	for o in opts:
		_box.add_child(_btn(str(o), _on_answer.bind(int(o))))

func _on_answer(v: int) -> void:
	if v == _answer:
		_show_settings()
	else:
		closed.emit()

func _show_settings() -> void:
	_clear()
	_box.add_child(_label("רמת משחק"))
	var cur: int = SETTINGS.get_level()
	for i in range(LEVEL_NAMES.size()):
		var t: String = LEVEL_NAMES[i]
		if i == cur:
			t = "✓ " + t
		_box.add_child(_btn(t, _on_level.bind(i)))
	_box.add_child(_btn("סגור", func(): closed.emit()))

func _on_level(i: int) -> void:
	SETTINGS.set_level(i)
	_show_settings()
