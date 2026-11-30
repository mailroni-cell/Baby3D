# TipTop - Learn.gd - signed: Claude Sonnet 5.5 30/11/2026
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")
const FANCY := preload("res://scripts/Fancy.gd")
const I18N := preload("res://scripts/I18N.gd")

signal back_pressed

var forced := ""
var _two := false
var _en := false

const HE := ["א", "ב", "ג", "ד", "ה", "ו", "ז", "ח", "ט", "י", "כ", "ל", "מ", "נ", "ס", "ע", "פ", "צ", "ק", "ר", "ש", "ת"]
const RU := ["А", "Б", "В", "Г", "Д", "Е", "Ж", "З", "И", "К", "Л", "М", "Н", "О", "П", "Р", "С", "Т", "У", "Ф", "Х", "Ц", "Ч", "Ш", "Э", "Ю", "Я"]
const HE_PIC := {0: "art/lion", 1: "balloons/balloon_red", 2: "food/veg/carrot", 3: "objects/fish", 4: "objects/helicopter", 6: "family/grandpa", 7: "art/cat", 8: "objects/tractor", 9: "objects/moon", 10: "objects/ball", 11: "shapes/heart", 12: "objects/car", 13: "mat/feather", 14: "art/horse", 15: "objects/tree", 16: "objects/flower", 17: "objects/turtle", 18: "mat/ice", 19: "objects/train", 20: "ui/sun", 21: "food/fruit/apple"}
const RU_PIC := {0: "food/fruit/watermelon", 1: "objects/butterfly", 2: "objects/bicycle", 3: "objects/mushroom", 4: "objects/dolphin", 5: "objects/tree", 7: "art/rabbit", 9: "art/cat", 10: "art/frog", 11: "objects/ball", 13: "objects/octopus", 14: "objects/bee", 15: "objects/fish", 16: "art/elephant", 17: "objects/tractor", 18: "art/duck", 20: "food/meal/bread", 21: "objects/flower", 22: "objects/kettle", 23: "balloons/balloon_pink", 26: "food/fruit/apple"}
const EN := ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"]
const EN_PIC := {0: "food/fruit/apple", 1: "objects/ball", 2: "art/cat", 3: "art/dog", 4: "art/elephant", 5: "objects/fish", 6: "art/goat", 7: "art/horse", 8: "mat/ice", 9: "objects/jellyfish", 10: "objects/kettle", 11: "art/lion", 12: "objects/moon", 14: "objects/octopus", 15: "art/pig", 17: "art/rabbit", 18: "ui/sun", 19: "objects/tractor", 22: "food/fruit/watermelon"}
const COLS := ["#FF6B6B", "#4FA3FF", "#34C759", "#FF9F43", "#B07CFF", "#FF6EA8", "#2EC4B6"]

var _ru := false
var _layer: Control
var _vo: Node
var _mode := "gallery"
var _gen := 0
var _locked := false
var _ans := -1

func _letters() -> Array:
	if _en:
		return EN
	return RU if _ru else HE

func _pics() -> Dictionary:
	if _en:
		return EN_PIC
	return RU_PIC if _ru else HE_PIC

func _lang() -> String:
	if _en:
		return "en"
	return "ru" if _ru else "he"

func _ready() -> void:
	_ru = I18N.is_ru()
	_en = forced == "en"
	_two = _ru or _en
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	BG.build(self, false, 3, 8)
	_layer = Control.new()
	_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer)
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	UI.nav(self, _on_back, func(): back_pressed.emit())
	_gallery()

func _on_back() -> void:
	_gen += 1
	_vo.stop_all()
	if _mode == "gallery":
		back_pressed.emit()
	else:
		_gallery()

func _clear() -> void:
	for c in _layer.get_children():
		_layer.remove_child(c)
		c.queue_free()
	_locked = false

func _tex(p: String) -> Texture2D:
	return load("res://assets/%s.png" % p)

func _puffy(col: Color, rad := 40, depth := 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(rad)
	sb.border_width_bottom = depth
	sb.border_color = col.darkened(0.3)
	sb.shadow_color = Color(0, 0, 0, 0.22)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0, 6)
	return sb

func _modes_bar() -> void:
	var age := SETTINGS.age_months()
	var names: Array = [["gallery", "lr_m1"]]
	if age >= 48:
		names.append(["first", "lr_m2"])
	if age >= 60:
		names.append(["pic", "lr_m3"])
	if names.size() == 1:
		return
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hb.offset_top = UI.TOP - 6.0
	hb.offset_left = 120.0
	hb.offset_right = -120.0
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	for m in names:
		var b := Button.new()
		b.text = I18N.t(m[1])
		b.custom_minimum_size = Vector2(0, 60)
		b.add_theme_font_size_override("font_size", 26)
		var on: bool = _mode == m[0]
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, _puffy(Color("#34C759") if on else Color("#FFFFFF"), 26, 6))
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(c, Color("#FFFFFF") if on else Color("#2B2B3A"))
		var key: String = m[0]
		b.pressed.connect(func(): _go(key))
		hb.add_child(b)
	_layer.add_child(hb)

func _go(m: String) -> void:
	_gen += 1
	_vo.stop_all()
	if m == "gallery":
		_gallery()
	elif m == "first":
		_first()
	else:
		_pick()

func _gallery() -> void:
	_mode = "gallery"
	_clear()
	_modes_bar()
	var vp := get_viewport_rect().size
	var L := _letters()
	var n := L.size()
	var gap := 18.0
	var top := UI.TOP + (60.0 if SETTINGS.age_months() >= 48 else 0.0)
	var bestc := 1
	var bests := 0.0
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 60.0) / c - gap, (vp.y - top - 30.0) / r - gap)
		if cand > bests:
			bests = cand
			bestc = c
	var s: float = clampf(bests, 70.0, 300.0)
	var rows := int(ceil(float(n) / bestc))
	var x0 := (vp.x - (bestc * s + (bestc - 1) * gap)) / 2.0
	var y0 := top + (vp.y - top - (rows * s + (rows - 1) * gap)) / 2.0
	for i in n:
		var t := Panel.new()
		t.add_theme_stylebox_override("panel", _puffy(Color(COLS[i % COLS.size()]), int(s * 0.28), int(maxf(6.0, s * 0.06))))
		t.size = Vector2(s, s)
		var cc: int = (i % bestc) if _two else (bestc - 1 - i % bestc)
		t.position = Vector2(x0 + cc * (s + gap), y0 + (i / bestc) * (s + gap))
		t.pivot_offset = Vector2(s, s) / 2.0
		var txt: String = L[i] if not _two else L[i] + L[i].to_lower()
		var f := FANCY.make(txt, int(s * (0.5 if not _two else 0.4)), t, [Color("#FFFFFF")])
		f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.gui_input.connect(_on_tile.bind(t, i))
		_layer.add_child(t)

func _on_tile(ev: InputEvent, t: Control, i: int) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		SETTINGS.bump("taps")
		var tw := create_tween()
		tw.tween_property(t, "scale", Vector2(1.15, 1.15), 0.1)
		tw.tween_property(t, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		_card(i)

func _card(i: int) -> void:
	_gen += 1
	var g := _gen
	var vp := get_viewport_rect().size
	var ov := Control.new()
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.z_index = 50
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(dim)
	var pw := minf(vp.x - 80.0, 720.0)
	var ph := minf(vp.y - 120.0, 560.0)
	var pn := Panel.new()
	pn.add_theme_stylebox_override("panel", _puffy(Color("#FFF6E3"), 56, 12))
	pn.size = Vector2(pw, ph)
	pn.position = (vp - pn.size) / 2.0
	pn.pivot_offset = pn.size / 2.0
	ov.add_child(pn)
	var has := _pics().has(i)
	var L := _letters()
	var ls := ph * (0.5 if has else 0.7)
	var lt: String = L[i] if not _two else L[i] + L[i].to_lower()
	var f := FANCY.make(lt, int(ls), pn, [Color(COLS[i % COLS.size()])])
	f.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE if false else Control.PRESET_FULL_RECT)
	if has:
		f.anchor_right = 0.5
		var tr := TextureRect.new()
		tr.texture = _tex(_pics()[i])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.anchor_left = 0.5
		tr.anchor_right = 1.0
		tr.anchor_bottom = 1.0
		tr.offset_top = 30.0
		tr.offset_bottom = -30.0
		tr.offset_left = 10.0
		tr.offset_right = -30.0
		pn.add_child(tr)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pn.scale = Vector2(0.6, 0.6)
	pn.create_tween().tween_property(pn, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ov.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			_gen += 1
			_vo.stop_all()
			ov.queue_free())
	_layer.add_child(ov)
	FX.burst(self, vp / 2.0, Color(COLS[i % COLS.size()]), 14)
	var l: float = _vo.say("lt_%s_%d" % [_lang(), i], "")
	if has:
		await get_tree().create_timer(maxf(l, 0.7) + 0.3).timeout
		if is_inside_tree() and g == _gen:
			_vo.say("lw_%s_%d" % [_lang(), i], "")

func _with_pics() -> Array:
	var a: Array = _pics().keys()
	a.shuffle()
	return a

func _first() -> void:
	_mode = "first"
	_clear()
	_modes_bar()
	_gen += 1
	var g := _gen
	var vp := get_viewport_rect().size
	var idx: int = _with_pics()[0]
	var L := _letters()
	var opts: Array = [idx]
	while opts.size() < 3:
		var r := randi() % L.size()
		if not opts.has(r):
			opts.append(r)
	opts.shuffle()
	var s := minf(minf(vp.x * 0.3, vp.y * 0.34), 320.0)
	var tr := TextureRect.new()
	tr.texture = _tex(_pics()[idx])
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size = Vector2(s, s)
	tr.position = Vector2((vp.x - s) / 2.0, UI.TOP + 60.0)
	_layer.add_child(tr)
	var os := minf((vp.x - 100.0) / 3.0 - 20.0, vp.y * 0.26)
	for k in 3:
		var t := Panel.new()
		t.add_theme_stylebox_override("panel", _puffy(Color(COLS[opts[k] % COLS.size()]), 36, 10))
		t.size = Vector2(os, os)
		t.position = Vector2((vp.x - (3 * os + 40.0)) / 2.0 + k * (os + 20.0), vp.y - os - 40.0)
		t.pivot_offset = t.size / 2.0
		var txt: String = L[opts[k]] if not _two else L[opts[k]] + L[opts[k]].to_lower()
		var f := FANCY.make(txt, int(os * 0.55), t, [Color("#FFFFFF")])
		f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var o: int = opts[k]
		t.gui_input.connect(func(ev: InputEvent): _answer(ev, t, o == idx, idx, g, "first"))
		_layer.add_child(t)
	_vo.say("lr_first", "")

func _pick() -> void:
	_mode = "pic"
	_clear()
	_modes_bar()
	_gen += 1
	var g := _gen
	var vp := get_viewport_rect().size
	var keys := _with_pics()
	var idx: int = keys[0]
	var opts: Array = [idx, keys[1], keys[2]]
	opts.shuffle()
	var L := _letters()
	var ls := minf(vp.y * 0.34, 300.0)
	var f := FANCY.make(L[idx] if not _two else L[idx] + L[idx].to_lower(), int(ls), _layer, [Color(COLS[idx % COLS.size()])])
	f.size = Vector2(ls * 1.6, ls * 1.1)
	f.position = Vector2((vp.x - f.size.x) / 2.0, UI.TOP + 40.0)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var os := minf((vp.x - 100.0) / 3.0 - 20.0, vp.y * 0.28)
	for k in 3:
		var t := Panel.new()
		t.add_theme_stylebox_override("panel", _puffy(Color("#FFFFFF"), 36, 10))
		t.size = Vector2(os, os)
		t.position = Vector2((vp.x - (3 * os + 40.0)) / 2.0 + k * (os + 20.0), vp.y - os - 40.0)
		t.pivot_offset = t.size / 2.0
		var tr := TextureRect.new()
		tr.texture = _tex(_pics()[opts[k]])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 14.0
		tr.offset_top = 14.0
		tr.offset_right = -14.0
		tr.offset_bottom = -14.0
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_child(tr)
		var o: int = opts[k]
		t.gui_input.connect(func(ev: InputEvent): _answer(ev, t, o == idx, idx, g, "pic"))
		_layer.add_child(t)
	_vo.say("lr_pic", "")
	get_tree().create_timer(1.6).timeout.connect(func():
		if is_inside_tree() and g == _gen:
			_vo.say("lt_%s_%d" % [_lang(), idx], ""))

func _answer(ev: InputEvent, t: Control, ok: bool, idx: int, g: int, mode: String) -> void:
	if _locked or g != _gen:
		return
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	if ok:
		_locked = true
		SETTINGS.bump("correct")
		if OS.has_feature("android"):
			Input.vibrate_handheld(60)
		t.pivot_offset = t.size / 2.0
		var tw := create_tween()
		tw.tween_property(t, "rotation", 0.15, 0.1)
		tw.tween_property(t, "rotation", -0.15, 0.1)
		tw.tween_property(t, "rotation", 0.0, 0.1)
		for ci in ["#FF6B9D", "#FFD21F", "#4FC3F7", "#7CE08A"]:
			FX.burst(self, t.global_position + t.size / 2.0 + Vector2(randf_range(-40, 40), randf_range(-40, 40)), Color(ci), 10)
		var l: float = _vo.say("gm_good", "")
		await get_tree().create_timer(maxf(l, 0.8) + 0.3).timeout
		if is_inside_tree() and g == _gen:
			_vo.say("lw_%s_%d" % [_lang(), idx], "")
			await get_tree().create_timer(1.8).timeout
		if is_inside_tree() and g == _gen:
			if mode == "first":
				_first()
			else:
				_pick()
	else:
		if OS.has_feature("android"):
			Input.vibrate_handheld(220)
		var x := t.position.x
		var tw2 := create_tween()
		for d in [14.0, -14.0, 10.0, -10.0, 0.0]:
			tw2.tween_property(t, "position:x", x + d, 0.05)
		t.modulate = Color(1, 0.6, 0.6)
		create_tween().tween_property(t, "modulate", Color.WHITE, 0.4)
		_vo.say("gm_try", "")
