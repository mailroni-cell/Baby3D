# TipTop - Instruments.gd - signed: Claude Sonnet 5.5 2026-11-29 v2
extends Control

const SETTINGS := preload("res://scripts/Settings.gd")
const UI := preload("res://scripts/UiButtons.gd")

signal back_pressed

const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const BG := preload("res://scripts/Bg.gd")
const SCALE := [0, 2, 4, 5, 7, 9, 11, 12]
const KEYS := ["drum", "piano", "guitar", "trumpet", "xylophone", "violin", "tambourine", "maracas", "flute", "saxophone", "clarinet", "harp", "cello", "trombone", "accordion", "triangle"]
const MELODY := [2, 1, 0, 1, 2, 2, 2, 1, 1, 1, 2, 3, 3, 2, 1, 0, 1, 2, 2, 2, 2, 1, 1, 2, 1, 0]
const PHRASE := 3
const PALETTE := ["#FFC48F", "#A8DBFF", "#FFE57A", "#B4F09C", "#CDB6FF", "#FFB8CE"]

var _field: Control
var _tiles: Array = []
var _players: Array = []
var _next := 0
var _pos := 0
var _last_tap := 0
var _cache := {}
var _vo: Node
var _gen := 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	BG.build(self, false, 3, 6)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_field = Control.new()
	center.add_child(_field)
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	var i := 0
	for k in KEYS:
		_tiles.append(_make_tile(k, Color(PALETTE[i % PALETTE.size()]), i))
		i += 1
	_add_back_button()
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_layout()
	_layout.call_deferred()

func _make_tile(key: String, col: Color, idx: int) -> Control:
	var tile := Panel.new()
	var sb := StyleBoxFlat.new()
	col.a = 0.92
	sb.bg_color = col
	sb.border_color = Color(1, 1, 1, 0.95)
	sb.set_border_width_all(6)
	sb.set_corner_radius_all(44)
	sb.shadow_color = Color(0, 0, 0, 0.15)
	sb.shadow_size = 10
	tile.add_theme_stylebox_override("panel", sb)
	var tr := TextureRect.new()
	tr.texture = load("res://assets/instruments/%s.png" % key)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 14
	tr.offset_top = 14
	tr.offset_right = -14
	tr.offset_bottom = -14
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(tr)
	tile.set_meta("img", tr)
	tile.gui_input.connect(_on_input.bind(tile, key))
	_field.add_child(tile)
	var tw := create_tween().set_loops()
	var ph := 1.2 + idx * 0.17
	tw.tween_property(tr, "rotation", 0.03, ph).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(tr, "rotation", -0.03, ph).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tile

func _layout() -> void:
	var vp := get_viewport_rect().size
	var gap := 24.0
	var n := _tiles.size()
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 80.0) / c - gap, (vp.y - 150.0) / r - gap)
		if cand > best_s:
			best_s = cand
			best_c = c
	var s: float = clampf(best_s, 110.0, 600.0)
	var rows := int(ceil(float(n) / best_c))
	_field.custom_minimum_size = Vector2(best_c * s + (best_c - 1) * gap, rows * s + (rows - 1) * gap)
	var width := _field.custom_minimum_size.x
	for i in n:
		var t: Control = _tiles[i]
		var row := i / best_c
		var in_row: int = mini(best_c, n - row * best_c)
		var rw := in_row * s + (in_row - 1) * gap
		t.size = Vector2(s, s)
		t.position = Vector2((width - rw) / 2.0 + (i % best_c) * (s + gap), row * (s + gap))
		t.pivot_offset = Vector2(s, s) / 2.0
		var img: Control = t.get_meta("img")
		img.pivot_offset = Vector2(s - 28.0, s - 28.0) / 2.0

func _on_input(ev: InputEvent, tile: Control, key: String) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_play_phrase(tile, key)

func _play_phrase(tile: Control, key: String) -> void:
	SETTINGS.bump("plays")
	_gen += 1
	var g := _gen
	var now := Time.get_ticks_msec()
	if now - _last_tap > 8000:
		_pos = 0
	_last_tap = now
	var start := _pos
	var cnt := 6 if key == "xylophone" else PHRASE
	var gap := 0.3 if key == "xylophone" else 0.38
	_pos += cnt
	for t in _tiles:
		_reset_tile(t)
	tile.z_index = 5
	var vl: float = _vo.say("inst_" + key, "")
	_wiggle(tile)
	await get_tree().create_timer(maxf(vl, 0.4)).timeout
	if g != _gen or not is_inside_tree():
		_reset_tile(tile)
		return
	for j in cnt:
		if key == "xylophone":
			_play_note(key, 0, SCALE[(start + j) % SCALE.size()])
		else:
			var note: int = MELODY[(start + j) % MELODY.size()]
			_play_note(key, note, 0)
		_pulse(tile)
		await get_tree().create_timer(gap).timeout
		if g != _gen or not is_inside_tree():
			break
	_reset_tile(tile)

func _reset_tile(tile: Control) -> void:
	if not is_instance_valid(tile):
		return
	if tile.has_meta("tw"):
		var old: Tween = tile.get_meta("tw")
		if old and old.is_valid():
			old.kill()
	tile.scale = Vector2.ONE
	tile.z_index = 0

func _wiggle(tile: Control) -> void:
	var tw := create_tween()
	tile.set_meta("tw", tw)
	tw.tween_property(tile, "scale", Vector2(1.18, 1.18), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(tile, "scale", Vector2.ONE, 0.2)

func _play_note(key: String, note: int, semi: int) -> void:
	var path := "res://assets/instruments/snd/%s_%d.mp3" % [key, note]
	if not _cache.has(path):
		_cache[path] = load(path)
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _cache[path]
	p.pitch_scale = pow(2.0, semi / 12.0)
	p.play()
	MusicBus.duck(minf(_cache[path].get_length(), 3.0))

func _pulse(tile: Control) -> void:
	var cols := ["#FF3CAC", "#FFE000", "#18D32B", "#1565FF", "#FF7A00"]
	FX.burst(self, tile.global_position + tile.size / 2.0, Color(cols.pick_random()), 6)
	if tile.has_meta("tw"):
		var old: Tween = tile.get_meta("tw")
		if old and old.is_valid():
			old.kill()
	var tw := create_tween()
	tile.set_meta("tw", tw)
	tw.tween_property(tile, "scale", Vector2(1.14, 0.9), 0.07)
	tw.tween_property(tile, "scale", Vector2(0.95, 1.08), 0.09)
	tw.tween_property(tile, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _add_back_button() -> void:
	UI.home(self, func(): back_pressed.emit())
# signed: Claude Sonnet 5.5 30/11/2026
