# TipTop - Songs.gd - signed: Claude Sonnet 5.5 2026-11-30
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")
const I18N := preload("res://scripts/I18N.gd")
const FANCY := preload("res://scripts/Fancy.gd")

signal back_pressed

const COLORS := ["blue", "red", "yellow", "green", "purple"]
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

func _tile(i: int) -> Control:
	var s: Dictionary = _songs[i]
	var tile := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(BGC[i % BGC.size()])
	sb.set_corner_radius_all(60)
	sb.border_color = Color(1, 1, 1, 0.95)
	sb.set_border_width_all(8)
	sb.shadow_color = Color(0, 0, 0, 0.2)
	sb.shadow_size = 12
	tile.add_theme_stylebox_override("panel", sb)
	var tr := TextureRect.new()
	tr.texture = load("res://assets/songs/rec_%s.png" % COLORS[i % COLORS.size()])
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 14
	tr.offset_right = -14
	tr.offset_top = 14
	tr.offset_bottom = -14 if str(s.get("he", "")) == "" else -64
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.resized.connect(func(): tr.pivot_offset = tr.size / 2.0)
	tile.add_child(tr)
	tile.set_meta("img", tr)
	var title: String = str(s.get("ru" if I18N.is_ru() else "he", ""))
	if title != "":
		var nl := FANCY.make(title, 30, tile)
		nl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		nl.offset_top = -62.0
		nl.offset_bottom = -6.0
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.gui_input.connect(_on_input.bind(tile, i))
	_field.add_child(tile)
	return tile

func _on_input(ev: InputEvent, tile: Control, i: int) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	SETTINGS.bump("taps")
	var tr: Control = tile.get_meta("img")
	var tw := create_tween()
	tw.tween_property(tr, "rotation", tr.rotation + TAU, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	FX.burst(self, tile.global_position + tile.size / 2.0, Color("#FFD21F"), 10)
	var yt: String = str(_songs[i].get("yt", ""))
	if yt == "":
		_vo.say("songs_soon", "")
		return
	_play(yt)

func _play(yt: String) -> void:
	MusicBus.stop()
	var url := "https://www.youtube.com/embed/%s?autoplay=1&playsinline=1&rel=0" % yt
	if Engine.has_singleton("GodotWebView"):
		Engine.get_singleton("GodotWebView").call("open", url)
	else:
		OS.shell_open("https://www.youtube.com/watch?v=" + yt)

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
