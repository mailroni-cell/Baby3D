# TipTop - Challenge.gd - signed: Claude Sonnet 5.5 30/11/2026
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")
const FANCY := preload("res://scripts/Fancy.gd")
const I18N := preload("res://scripts/I18N.gd")

signal back_pressed

var _layer: Control
var _vo: Node
var _gen := 0
var _locked := false
var _max := 10
var _kinds: Array = ["add"]
var _tmax := 5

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
	_max = 10 if m < 54 else (20 if m < 66 else 30)
	_kinds = ["add", "seq", "more"]
	if m >= 54:
		_kinds.append("sub")
	if m >= 66:
		_kinds.append("mul")
		_kinds.append("mul")
	_tmax = 5 if m < 72 else 10
	UI.nav(self, func():
		_gen += 1
		_vo.stop_all()
		back_pressed.emit(), func(): back_pressed.emit())
	_round()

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

func _build_q() -> Dictionary:
	var k: String = _kinds[randi() % _kinds.size()]
	var q := ""
	var ans := 0
	if k == "add":
		var a := randi() % (_max / 2) + 1
		var b := randi() % (_max / 2) + 1
		q = "%d + %d = ?" % [a, b]
		ans = a + b
	elif k == "sub":
		var a2 := randi() % (_max - 1) + 2
		var b2 := randi() % (a2 - 1) + 1
		q = "%d − %d = ?" % [a2, b2]
		ans = a2 - b2
	elif k == "mul":
		var a4 := randi() % _tmax + 1
		var b4 := randi() % _tmax + 1
		q = "%d × %d = ?" % [a4, b4]
		ans = a4 * b4
	elif k == "seq":
		var st := randi() % (_max - 4) + 1
		var step := 1 if _max <= 10 else (randi() % 3 + 1)
		q = "%d, %d, %d, ?" % [st, st + step, st + 2 * step]
		ans = st + 3 * step
	else:
		var a3 := randi() % _max + 1
		var b3 := randi() % _max + 1
		while b3 == a3:
			b3 = randi() % _max + 1
		q = "%d  ?  %d" % [a3, b3]
		ans = maxi(a3, b3)
	return {"q": q, "a": ans, "k": k}

func _round() -> void:
	for c in _layer.get_children():
		_layer.remove_child(c)
		c.queue_free()
	_locked = false
	_gen += 1
	var g := _gen
	var vp := get_viewport_rect().size
	var d := _build_q()
	var ans: int = d["a"]
	var hint := I18N.t("ch_" + d["k"])
	var hl := FANCY.make(hint, 38, _layer, [Color("#FFFFFF")])
	hl.size = Vector2(vp.x - 240.0, 60.0)
	hl.position = Vector2(120.0, UI.TOP - 6.0)
	hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var qs := int(minf(vp.y * 0.2, 130.0))
	var ql := FANCY.make(d["q"], qs, _layer, [Color("#7A4DFF")])
	ql.size = Vector2(vp.x - 100.0, qs * 1.4)
	ql.position = Vector2(50.0, UI.TOP + 80.0)
	ql.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var opts: Array = [ans]
	var span := 3 if _max <= 10 else 5
	if d["k"] == "mul":
		span = 8
	var tries := 0
	while opts.size() < 3 and tries < 60:
		tries += 1
		var o := ans + randi() % (2 * span + 1) - span
		if o >= 0 and not opts.has(o):
			opts.append(o)
	while opts.size() < 3:
		opts.append(ans + opts.size() + 5)
	opts.shuffle()
	var bw := minf((vp.x - 100.0) / 3.0 - 16.0, 280.0)
	var bh := minf(vp.y * 0.24, 170.0)
	var cols := ["#4FA3FF", "#FF9F43", "#34C759"]
	for k in 3:
		var t := Panel.new()
		t.add_theme_stylebox_override("panel", _puffy(Color(cols[k])))
		t.size = Vector2(bw, bh)
		t.position = Vector2((vp.x - (3 * bw + 32.0)) / 2.0 + k * (bw + 16.0), vp.y - bh - 40.0)
		t.pivot_offset = t.size / 2.0
		var f := FANCY.make(str(opts[k]), int(bh * 0.6), t, [Color("#FFFFFF")])
		f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var v: int = opts[k]
		t.gui_input.connect(func(ev: InputEvent): _answer(ev, t, v == ans, ans, g))
		_layer.add_child(t)

func _answer(ev: InputEvent, t: Control, ok: bool, ans: int, g: int) -> void:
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
		if ans >= 1 and ans <= 10:
			await get_tree().create_timer(maxf(l, 0.8) + 0.2).timeout
			if is_inside_tree() and g == _gen:
				_vo.say("num_%d" % ans, "")
		await get_tree().create_timer(1.4).timeout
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
