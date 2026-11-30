# TipTop - Rest.gd - signed: Claude Sonnet 5.5 2026-11-29
extends Control

signal resume

const FANCY := preload("res://scripts/Fancy.gd")
const LIFE := preload("res://scripts/Life.gd")
const I18N := preload("res://scripts/I18N.gd")
const GATE := preload("res://scripts/ParentGate.gd")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 190
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := TextureRect.new()
	bg.texture = load("res://assets/bg/bg_%02d.jpg" % (1 + randi() % 22))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.1, 0.3, 0.35)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var moon := TextureRect.new()
	moon.texture = load("res://assets/objects/moon.png")
	moon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	moon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	moon.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	moon.offset_left = -150.0
	moon.offset_right = 150.0
	moon.offset_top = -260.0
	moon.offset_bottom = 40.0
	moon.pivot_offset = Vector2(150, 150)
	moon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(moon)
	LIFE.alive(moon, 0.6, 0.05, 3.0)
	var t := FANCY.make(I18N.t("rest_title"), 80, self)
	t.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	t.offset_left = -400.0
	t.offset_right = 400.0
	t.offset_top = 50.0
	t.offset_bottom = 170.0
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var b := Button.new()
	b.text = I18N.t("rest_sub")
	b.add_theme_font_size_override("font_size", 30)
	b.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	b.offset_left = -240.0
	b.offset_right = 240.0
	b.offset_top = 200.0
	b.offset_bottom = 280.0
	b.pressed.connect(_ask)
	add_child(b)

func _ask() -> void:
	var g: Control = Control.new()
	g.set_script(GATE)
	g.gate_only = true
	g.passed.connect(func():
		g.queue_free()
		resume.emit())
	g.closed.connect(g.queue_free)
	add_child(g)
