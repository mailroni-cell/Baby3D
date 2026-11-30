# TipTop - Clock.gd - signed: Claude Sonnet 5.5 30/11/2026
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")
const FANCY := preload("res://scripts/Fancy.gd")
const I18N := preload("res://scripts/I18N.gd")
const FACE := preload("res://scripts/ClockFace.gd")

signal back_pressed

var _layer: Control
var _vo: Node
var _gen := 0
var _locked := false
var _level := 1

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	BG.build(self, false, 3, 8)
	_layer = Control.new()
	_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer)
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	var m := SETTINGS.age_months()
	_level = 1 if m < 66 else (2 if m < 72 else 3)
	UI.nav(self, func():
		_gen += 1
		_vo.stop_all()
		back_pressed.emit(), func(): back_pressed.emit())
	_round()

func _fmt(h: int, m: int) -> String:
	return "%d:%02d" % [h, m]

func _pick_time() -> Vector2i:
	var h := randi() % 12 + 1
	var m := 0
	if _level == 2:
		m = [0, 30][randi() % 2]
	elif _level == 3:
		m = [0, 15, 30, 45, 5, 10, 20, 25, 35, 40, 50, 55][randi() % 12]
	return Vector2i(h, m)

func _puffy(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(36)
	sb.border_width_bottom = 10
	sb.border_color = col.darkened(0.3)
	sb.shadow_color = Color(0, 0, 0, 0.22)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0, 6)
	return sb

func _round() -> void:
	for c in _layer.get_children():
		_layer.remove_child(c)
		c.queue_free()
	_locked = false
	_gen += 1
	var g := _gen
	var vp := get_viewport_rect().size
	var tm := _pick_time()
	var fs := minf(vp.y * 0.5, vp.x * 0.4)
	var face := Control.new()
	face.set_script(FACE)
	face.hour = tm.x
	face.minute = tm.y
	face.size = Vector2(fs, fs)
	face.position = Vector2((vp.x - fs) / 2.0, UI.TOP + 10.0)
	_layer.add_child(face)
	var opts: Array = [_fmt(tm.x, tm.y)]
	while opts.size() < 3:
		var o := _pick_time()
		var s := _fmt(o.x, o.y)
		if _level == 1 and randi() % 2 == 0:
			s = _fmt(tm.x % 12 + 1, tm.y)
		if not opts.has(s):
			opts.append(s)
	opts.shuffle()
	var bw := minf((vp.x - 100.0) / 3.0 - 16.0, 300.0)
	var bh := minf(vp.y * 0.18, 130.0)
	var cols := ["#4FA3FF", "#FF9F43", "#B07CFF"]
	for k in 3:
		var t := Panel.new()
		t.add_theme_stylebox_override("panel", _puffy(Color(cols[k])))
		t.size = Vector2(bw, bh)
		t.position = Vector2((vp.x - (3 * bw + 32.0)) / 2.0 + k * (bw + 16.0), vp.y - bh - 36.0)
		t.pivot_offset = t.size / 2.0
		var f := FANCY.make(opts[k], int(bh * 0.55), t, [Color("#FFFFFF")])
		f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ok: bool = opts[k] == opts[opts.find(_fmt(tm.x, tm.y))]
		t.gui_input.connect(func(ev: InputEvent): _answer(ev, t, ok, g))
		_layer.add_child(t)

func _answer(ev: InputEvent, t: Control, ok: bool, g: int) -> void:
	if _locked or g != _gen:
		return
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	if ok:
		_locked = true
		SETTINGS.bump("correct")
		if OS.has_feature("android"):
			Input.vibrate_handheld(60)
		var tw := create_tween()
		tw.tween_property(t, "rotation", 0.12, 0.1)
		tw.tween_property(t, "rotation", -0.12, 0.1)
		tw.tween_property(t, "rotation", 0.0, 0.1)
		for ci in ["#FF6B9D", "#FFD21F", "#4FC3F7", "#7CE08A"]:
			FX.burst(self, t.global_position + t.size / 2.0 + Vector2(randf_range(-40, 40), randf_range(-40, 40)), Color(ci), 10)
		var l: float = _vo.say("gm_good", "")
		await get_tree().create_timer(maxf(l, 0.8) + 0.9).timeout
		if is_inside_tree() and g == _gen:
			_round()
	else:
		if OS.has_feature("android"):
			Input.vibrate_handheld(220)
		var x := t.position.x
		var tw2 := create_tween()
		for d in [14.0, -14.0, 10.0, -10.0, 0.0]:
			tw2.tween_property(t, "position:x", x + d, 0.05)
		_vo.say("gm_try", "")
