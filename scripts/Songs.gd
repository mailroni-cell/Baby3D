# TipTop - Songs.gd - signed: Claude Sonnet 5.5 2026-11-30
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")
const I18N := preload("res://scripts/I18N.gd")
const FANCY := preload("res://scripts/Fancy.gd")
const TV := preload("res://scripts/TvPlayer.gd")

signal back_pressed

const TVC := ["#F4A640", "#E5586B", "#4FA8E8", "#5CBF6A", "#9B72E0"]
const BGC := ["#CDEBFF", "#FFCFCF", "#FFF2A8", "#CFF5C0", "#E4D7FF"]
var _field: Control
var _tiles: Array = []
var _vo: Node
var _songs: Array = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	BG.build(self, false, 3, 8)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_field = Control.new()
	center.add_child(_field)
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	UI.nav(self, func(): back_pressed.emit(), func(): back_pressed.emit())
	_load()
	for i in _songs.size():
		_tiles.append(_tile(i))
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_layout()
	_layout.call_deferred()

func _load() -> void:
	var p := "res://assets/songs/songs.json"
	if FileAccess.file_exists(p):
		var data = JSON.parse_string(FileAccess.get_file_as_string(p))
		if data is Array:
			_songs = data
	if _songs.is_empty():
		for i in 6:
			_songs.append({"yt": "", "he": "", "ru": ""})

func _frac(c: Control, l: float, t: float, r: float, b: float) -> void:
	c.anchor_left = l
	c.anchor_top = t
	c.anchor_right = r
	c.anchor_bottom = b
	c.offset_left = 0
	c.offset_top = 0
	c.offset_right = 0
	c.offset_bottom = 0

func _box(col: Color, rad: int, bw: int, bcol: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(rad)
	sb.border_color = bcol
	sb.set_border_width_all(bw)
	return sb

func _tile(i: int) -> Control:
	var s: Dictionary = _songs[i]
	var tile := Panel.new()
	tile.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var body := Panel.new()
	var sb := _box(Color(TVC[i % TVC.size()]), 40, 7, Color("#FFF6DA"))
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = 14
	body.add_theme_stylebox_override("panel", sb)
	_frac(body, 0.0, 0.17, 1.0, 0.93)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(body)
	var feet := Control.new()
	_frac(feet, 0.0, 0.0, 1.0, 1.0)
	feet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(feet)
	for fx in [0.14, 0.72]:
		var f := Panel.new()
		f.add_theme_stylebox_override("panel", _box(Color("#6B3F1D"), 10, 0, Color.WHITE))
		_frac(f, fx, 0.91, fx + 0.14, 0.99)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		feet.add_child(f)
	var ant := Control.new()
	_frac(ant, 0.0, 0.0, 1.0, 0.2)
	ant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(ant)
	var l1 := Line2D.new()
	var l2 := Line2D.new()
	for l in [l1, l2]:
		l.width = 6.0
		l.default_color = Color("#B9BEC8")
		l.begin_cap_mode = Line2D.LINE_CAP_ROUND
		l.end_cap_mode = Line2D.LINE_CAP_ROUND
		ant.add_child(l)
	var screen := Panel.new()
	screen.add_theme_stylebox_override("panel", _box(Color(BGC[i % BGC.size()]), 26, 6, Color("#4A2A10")))
	_frac(screen, 0.07, 0.24, 0.76, 0.72)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(screen)
	var tri := Polygon2D.new()
	tri.color = Color("#E5383B")
	screen.add_child(tri)
	var shine := Polygon2D.new()
	shine.color = Color(1, 1, 1, 0.35)
	screen.add_child(shine)
	screen.resized.connect(func():
		var w := screen.size.x
		var h := screen.size.y
		var c := Vector2(w, h) / 2.0
		var r: float = minf(w, h) * 0.28
		tri.polygon = PackedVector2Array([c + Vector2(-r * 0.7, -r), c + Vector2(-r * 0.7, r), c + Vector2(r * 1.05, 0)])
		shine.polygon = PackedVector2Array([Vector2(w * 0.1, h * 0.12), Vector2(w * 0.38, h * 0.12), Vector2(w * 0.1, h * 0.42)])
		screen.pivot_offset = c)
	tile.resized.connect(func():
		var w := tile.size.x
		var h := tile.size.y
		l1.points = PackedVector2Array([Vector2(w * 0.5, h * 0.2), Vector2(w * 0.3, h * 0.04)])
		l2.points = PackedVector2Array([Vector2(w * 0.5, h * 0.2), Vector2(w * 0.7, h * 0.04)]))
	var kcols := ["#FF6FA5", "#5AD1FF", "#8DE06A"]
	for k in 3:
		var kn := Panel.new()
		kn.add_theme_stylebox_override("panel", _box(Color(kcols[k]), 40, 3, Color.WHITE))
		_frac(kn, 0.81, 0.27 + k * 0.14, 0.93, 0.27 + k * 0.14 + 0.1)
		kn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(kn)
	tile.set_meta("img", screen)
	var title: String = str(s.get("ru" if I18N.is_ru() else "he", ""))
	if title != "":
		var nl := FANCY.make(title, 30 if title.length() <= 14 else 21, tile)
		_frac(nl, 0.04, 0.74, 0.96, 0.91)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.gui_input.connect(_on_input.bind(tile, i))
	_field.add_child(tile)
	return tile

func _on_input(ev: InputEvent, tile: Control, i: int) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	SETTINGS.bump("taps")
	var sc: Control = tile.get_meta("img")
	var tw := create_tween()
	tw.tween_property(sc, "scale", Vector2(1.1, 1.1), 0.12)
	tw.tween_property(sc, "scale", Vector2.ONE, 0.18)
	FX.burst(self, tile.global_position + tile.size / 2.0, Color("#FFD21F"), 10)
	var yt: String = str(_songs[i].get("yt", ""))
	if yt == "":
		_vo.say("songs_soon", "")
		return
	_play(yt)

func _play(yt: String) -> void:
	MusicBus.stop()
	var tv := Control.new()
	tv.set_script(TV)
	tv.yt = yt
	tv.closed.connect(func(): MusicBus.start())
	add_child(tv)

func _layout() -> void:
	var vp := get_viewport_rect().size
	var gap := 36.0
	var n: int = _tiles.size()
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 80.0) / c - gap, (vp.y - 240.0) / r - gap)
		if cand > best_s:
			best_s = cand
			best_c = c
	var s: float = clampf(best_s, 110.0, 300.0)
	var rows := int(ceil(float(n) / best_c))
	_field.custom_minimum_size = Vector2(best_c * s + (best_c - 1) * gap, rows * s + (rows - 1) * gap)
	var width := _field.custom_minimum_size.x
	for k in n:
		var t: Control = _tiles[k]
		var row := k / best_c
		var in_row: int = mini(best_c, n - row * best_c)
		var rw := in_row * s + (in_row - 1) * gap
		t.size = Vector2(s, s)
		t.position = Vector2((width - rw) / 2.0 + (k % best_c) * (s + gap), row * (s + gap))
		t.pivot_offset = Vector2(s, s) / 2.0
