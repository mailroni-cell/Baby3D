# TipTop - ParentGate.gd - signed: Claude Sonnet 5.5 2026-11-29
extends Control

signal closed
signal passed

const MUSICLIST := preload("res://scripts/MusicList.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const I18N := preload("res://scripts/I18N.gd")

var gate_only := false
var _box: VBoxContainer
var _answer := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 200
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	_box.custom_minimum_size = Vector2(minf(560.0, get_viewport_rect().size.x - 80.0), 0)
	pc.add_child(_box)
	_show_question()

func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()

func _label(t: String, sz := 34) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", Color("#333333"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_size_override("font_size", 32)
	b.custom_minimum_size = Vector2(0, 76)
	b.pressed.connect(cb)
	return b

func _show_question() -> void:
	_clear()
	var a := randi_range(6, 9)
	var b := randi_range(4, 9)
	_answer = a + b
	_box.add_child(_label(I18N.t("s_gate_q"), 42))
	_box.add_child(_label("%d + %d = ?" % [a, b], 42))
	var opts: Array = [_answer, _answer + randi_range(1, 3), _answer - randi_range(1, 3)]
	opts.shuffle()
	for o in opts:
		_box.add_child(_btn(str(o), _on_answer.bind(int(o))))

func _on_answer(v: int) -> void:
	if v != _answer:
		closed.emit()
	elif gate_only:
		passed.emit()
	else:
		_show_settings()

func _slider(v: float, cb: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = v
	s.custom_minimum_size = Vector2(0, 52)
	s.value_changed.connect(cb)
	return s

func _check(t: String, on: bool, cb: Callable) -> CheckButton:
	var c := CheckButton.new()
	c.text = t
	c.button_pressed = on
	c.add_theme_font_size_override("font_size", 30)
	c.custom_minimum_size = Vector2(0, 60)
	c.toggled.connect(cb)
	return c

func _opt(items: Array, sel: int, cb: Callable) -> OptionButton:
	var ob := OptionButton.new()
	ob.add_theme_font_size_override("font_size", 28)
	ob.custom_minimum_size = Vector2(0, 62)
	for i in items.size():
		ob.add_item(str(items[i]), i)
	ob.select(sel)
	ob.item_selected.connect(cb)
	return ob

func _theme() -> Theme:
	var th := Theme.new()
	var dark := Color("#2B2B3A")
	for cls in ["Button", "OptionButton", "CheckButton", "Label"]:
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			th.set_color(c, cls, dark)
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color("#DDEBFF")
	bsb.set_corner_radius_all(22)
	bsb.set_content_margin_all(12)
	th.set_stylebox("normal", "Button", bsb)
	th.set_stylebox("normal", "OptionButton", bsb)
	var hsb := bsb.duplicate()
	hsb.bg_color = Color("#C3DBFF")
	for cls in ["Button", "OptionButton"]:
		th.set_stylebox("hover", cls, hsb)
		th.set_stylebox("pressed", cls, hsb)
		th.set_stylebox("focus", cls, hsb)
	var tr := StyleBoxFlat.new()
	tr.bg_color = Color("#C9D6E8")
	tr.set_corner_radius_all(8)
	tr.content_margin_top = 8
	tr.content_margin_bottom = 8
	var fl := tr.duplicate()
	fl.bg_color = Color("#4FA3FF")
	th.set_stylebox("slider", "HSlider", tr)
	th.set_stylebox("grabber_area", "HSlider", fl)
	th.set_stylebox("grabber_area_highlight", "HSlider", fl)
	var im := Image.create(44, 44, false, Image.FORMAT_RGBA8)
	for x in 44:
		for y in 44:
			var d := Vector2(x - 21.5, y - 21.5).length()
			if d < 21.0:
				im.set_pixel(x, y, Color("#2F7BE0") if d > 15.0 else Color("#FFFFFF"))
	var tx := ImageTexture.create_from_image(im)
	th.set_icon("grabber", "HSlider", tx)
	th.set_icon("grabber_highlight", "HSlider", tx)
	return th

var _tab := 0
var _reset_arm := false

func _tabs() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var names := [I18N.t("s_general"), I18N.t("s_game"), I18N.t("s_stats")]
	for i in 3:
		var b := Button.new()
		b.text = names[i]
		b.add_theme_font_size_override("font_size", 28)
		b.custom_minimum_size = Vector2(0, 62)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#FFB347") if i == _tab else Color("#DDEBFF")
		sb.set_corner_radius_all(22)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("pressed", sb)
		b.pressed.connect(func():
			_tab = i
			_reset_arm = false
			_show_settings())
		row.add_child(b)
	_box.add_child(row)

func _row2(inner: Control, title: String, w: Control) -> void:
	inner.add_child(_label(title, 28))
	inner.add_child(w)

func _show_settings() -> void:
	_clear()
	_box.theme = _theme()
	_box.add_child(_label(I18N.t("s_title"), 42))
	_tabs()
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, minf(560.0, get_viewport_rect().size.y - 330.0))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 12)
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(inner)
	_box.add_child(sc)
	if _tab == 0:
		_tab_general(inner)
	elif _tab == 1:
		_tab_game(inner)
	else:
		_tab_stats(inner)
	_box.add_child(_btn(I18N.t("s_close"), func(): closed.emit()))

func _tab_general(inner: VBoxContainer) -> void:
	_row2(inner, I18N.t("s_lang"), _opt([I18N.t("lang_he"), I18N.t("lang_ru")], 1 if I18N.is_ru() else 0, func(ix: int):
		SETTINGS.set_v("ui", "lang", "ru" if ix == 1 else "he")
		closed.emit()))
	_row2(inner, I18N.t("s_master"), _slider(SETTINGS.volume(), func(v: float):
		SETTINGS.set_v("audio", "volume", v)
		SETTINGS.apply_audio()))
	_row2(inner, I18N.t("s_music_vol"), _slider(SETTINGS.music_vol(), func(v: float): SETTINGS.set_v("audio", "music_vol", v)))
	_row2(inner, I18N.t("s_voice_vol"), _slider(SETTINGS.voice_vol(), func(v: float): SETTINGS.set_v("audio", "voice_vol", v)))
	inner.add_child(_check(I18N.t("s_music"), SETTINGS.music_on(), func(on: bool):
		SETTINGS.set_v("audio", "music", on)
		if on:
			MusicBus.start()
		else:
			MusicBus.stop()))
	var names: Array = [I18N.t("s_random")]
	var cur_t := str(SETTINGS.get_v("audio", "track", "random"))
	var sel_i := 0
	for k in MUSICLIST.TRACKS.size():
		names.append(MUSICLIST.TRACKS[k][1])
		if MUSICLIST.TRACKS[k][0] == cur_t:
			sel_i = k + 1
	_row2(inner, I18N.t("s_music_pick"), _opt(names, sel_i, func(ix: int):
		SETTINGS.set_v("audio", "track", "random" if ix == 0 else MUSICLIST.TRACKS[ix - 1][0])
		MusicBus.restart()))
	inner.add_child(_check(I18N.t("s_voice"), SETTINGS.voice_on(), func(on: bool): SETTINGS.set_v("audio", "voice", on)))
	inner.add_child(_btn(I18N.t("s_exit"), func(): get_tree().quit()))

func _tab_game(inner: VBoxContainer) -> void:
	var ages: Array = []
	var ai := 0
	for m in range(6, 73, 6):
		ages.append("%d %s" % [m, I18N.t("s_months")])
		if m <= SETTINGS.age_months():
			ai = ages.size() - 1
	_row2(inner, I18N.t("s_age"), _opt(ages, ai, func(ix: int): SETTINGS.set_v("child", "months", 6 + ix * 6)))
	var lims := [0, 5, 10, 15, 20, 30, 45, 60]
	var li := maxi(0, lims.find(SETTINGS.limit_min()))
	var ln: Array = []
	for v in lims:
		ln.append(I18N.t("s_off") if v == 0 else "%d %s" % [v, I18N.t("s_min")])
	_row2(inner, I18N.t("s_timer"), _opt(ln, li, func(ix: int): SETTINGS.set_v("child", "limit", lims[ix])))
	var lv: Array = []
	for i in 4:
		lv.append(I18N.t("lvl%d" % i))
	_row2(inner, I18N.t("s_level_t"), _opt(lv, SETTINGS.get_level(), func(ix: int): SETTINGS.set_level(ix)))
	inner.add_child(_label(I18N.t("s_tip"), 26))

func _cell(t: String, w: float, bold := false, col := Color("#2B2B3A")) -> Label:
	var l := Label.new()
	l.text = t
	l.custom_minimum_size = Vector2(w, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 26 if bold else 24)
	l.add_theme_color_override("font_color", col)
	return l

func _bar_row(parent: Control, lbl: String, v: int, mx: int, extra: String, bg: Color) -> void:
	var pn := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(8)
	pn.add_theme_stylebox_override("panel", sb)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	pn.add_child(hb)
	hb.add_child(_cell(lbl, 96))
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(0, 30)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fr := ColorRect.new()
	fr.color = Color("#4FA3FF")
	fr.anchor_bottom = 1.0
	fr.anchor_right = clampf(float(v) / float(maxi(mx, 1)), 0.0, 1.0)
	bar.add_child(fr)
	hb.add_child(bar)
	hb.add_child(_cell(str(v), 56, true))
	if extra != "":
		hb.add_child(_cell(extra, 80))
	parent.add_child(pn)

func _tab_stats(inner: VBoxContainer) -> void:
	var gr := GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 10)
	gr.add_theme_constant_override("v_separation", 10)
	gr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tiles := [
		[I18N.t("s_today"), "%d %s" % [SETTINGS.day_minutes(0), I18N.t("s_min")], "#FFE9A8"],
		[I18N.t("s_week"), str(SETTINGS.week_total()), "#C6F0A8"],
		[I18N.t("s_taps"), str(SETTINGS.stat("taps")), "#FFC9D6"],
		[I18N.t("s_pops"), str(SETTINGS.stat("pops")), "#BFD9FF"],
		[I18N.t("s_correct"), str(SETTINGS.stat("correct")), "#E4D7FF"],
		[I18N.t("s_plays"), str(SETTINGS.stat("plays")), "#FFD9B0"],
	]
	for t in tiles:
		var pn := PanelContainer.new()
		pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(t[2])
		sb.set_corner_radius_all(20)
		sb.set_content_margin_all(10)
		pn.add_theme_stylebox_override("panel", sb)
		var vb := VBoxContainer.new()
		vb.add_child(_cell(t[1], 0, true))
		vb.add_child(_cell(t[0], 0))
		pn.add_child(vb)
		gr.add_child(pn)
	inner.add_child(gr)
	inner.add_child(_label(I18N.t("s_days"), 30))
	var mx := 1
	for d in 7:
		mx = maxi(mx, SETTINGS.day_count(d))
	for d in 7:
		_bar_row(inner, SETTINGS.day_label(d), SETTINGS.day_count(d), mx, "%d %s" % [SETTINGS.day_minutes(d), I18N.t("s_min")], Color("#F2F7FF") if d % 2 == 0 else Color("#FFFFFF"))
	inner.add_child(_label(I18N.t("s_hours"), 30))
	var hm := 1
	for h in 24:
		hm = maxi(hm, SETTINGS.hour_count(h))
	var hg := GridContainer.new()
	hg.columns = 1
	hg.add_theme_constant_override("v_separation", 2)
	for h in range(6, 23):
		_bar_row(hg, "%02d:00" % h, SETTINGS.hour_count(h), hm, "", Color("#F2F7FF") if h % 2 == 0 else Color("#FFFFFF"))
	inner.add_child(hg)
	inner.add_child(_label(I18N.t("s_by_age"), 30))
	var bn := ["6-12", "12-24", "24-36", "36+"]
	var hd := HBoxContainer.new()
	hd.add_child(_cell(I18N.t("s_months"), 90, true))
	hd.add_child(_cell(I18N.t("s_taps"), 90, true))
	hd.add_child(_cell(I18N.t("s_correct"), 110, true))
	inner.add_child(hd)
	for i in 4:
		var b := "a%d" % i
		var r := HBoxContainer.new()
		r.add_child(_cell(bn[i], 90))
		r.add_child(_cell(str(SETTINGS.bucket_stat(b, "taps")), 90))
		r.add_child(_cell(str(SETTINGS.bucket_stat(b, "correct")), 110))
		inner.add_child(r)
	inner.add_child(_btn(I18N.t("s_confirm") if _reset_arm else I18N.t("s_reset"), func():
		if _reset_arm:
			SETTINGS.reset_stats()
			_reset_arm = false
		else:
			_reset_arm = true
		_show_settings()))
