# TipTop - ArtShowcase.gd - signed: Claude 2026-11-28
extends Control

signal back_pressed

const PALETTE := ["#FFD6E0", "#D6EEFF", "#FFF1B8", "#D8F5C9", "#E6D9FF", "#FFE0C2"]
const COLORS := {
	"red": "#F0383C", "blue": "#2F7DE1", "yellow": "#FFD21F", "green": "#3DBE4F",
	"orange": "#FF8A1F", "purple": "#9B5DE5", "pink": "#FF6FB5", "brown": "#8B5A2B",
}

var art_dir := "res://assets/art"
var mode := "images"
var _grid: GridContainer
var _tiles: Array = []
var _audio: Node

func _ready() -> void:
	_audio = get_node_or_null("AudioManager")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#FFF8E7")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 24)
	_grid.add_theme_constant_override("v_separation", 24)
	center.add_child(_grid)
	var i := 0
	if mode == "colors":
		for n in COLORS.keys():
			_tiles.append(_make_color_tile(n, Color(COLORS[n])))
	else:
		var names: Array = []
		var dir := DirAccess.open(art_dir)
		if dir:
			for f in dir.get_files():
				if f.ends_with(".png"):
					names.append(f.get_basename())
		names.sort()
		for n in names:
			_tiles.append(_make_tile(n, Color(PALETTE[i % PALETTE.size()])))
			i += 1
	_add_back_button()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _add_back_button() -> void:
	var b := Button.new()
	b.text = "‹"
	b.add_theme_font_size_override("font_size", 56)
	b.custom_minimum_size = Vector2(84, 84)
	b.position = Vector2(16, 16)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FF8FB1")
	sb.set_corner_radius_all(42)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", sb)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.pressed.connect(func(): back_pressed.emit())
	add_child(b)

func _base_tile(col: Color) -> Panel:
	var tile := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(44)
	sb.shadow_color = Color(0, 0, 0, 0.15)
	sb.shadow_size = 10
	tile.add_theme_stylebox_override("panel", sb)
	_grid.add_child(tile)
	return tile

func _make_tile(n: String, col: Color) -> Control:
	var tile := _base_tile(col)
	var tr := TextureRect.new()
	tr.texture = load("%s/%s.png" % [art_dir, n])
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 14
	tr.offset_top = 14
	tr.offset_right = -14
	tr.offset_bottom = -14
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(tr)
	tile.gui_input.connect(_on_tile_input.bind(tile, n))
	return tile

func _make_color_tile(n: String, col: Color) -> Control:
	var tile := _base_tile(Color("#FFFFFF"))
	var ball := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(400)
	sb.shadow_color = col.darkened(0.3)
	sb.shadow_size = 6
	ball.add_theme_stylebox_override("panel", sb)
	ball.set_anchors_preset(Control.PRESET_FULL_RECT)
	ball.offset_left = 22
	ball.offset_top = 22
	ball.offset_right = -22
	ball.offset_bottom = -22
	ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(ball)
	var shine := Panel.new()
	var sb2 := StyleBoxFlat.new()
	sb2.bg_color = Color(1, 1, 1, 0.45)
	sb2.set_corner_radius_all(200)
	shine.add_theme_stylebox_override("panel", sb2)
	shine.anchor_left = 0.2
	shine.anchor_top = 0.16
	shine.anchor_right = 0.42
	shine.anchor_bottom = 0.3
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ball.add_child(shine)
	tile.gui_input.connect(_on_tile_input.bind(tile, n))
	return tile

func _layout() -> void:
	var vp := get_viewport_rect().size
	var n: int = max(_tiles.size(), 1)
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 60.0) / c - 24.0, (vp.y - 200.0) / r - 24.0)
		if cand > best_s:
			best_s = cand
			best_c = c
	_grid.columns = best_c
	var s: float = max(best_s, 120.0)
	for t in _tiles:
		t.custom_minimum_size = Vector2(s, s)
		t.pivot_offset = Vector2(s, s) / 2.0

func _on_tile_input(ev: InputEvent, tile: Control, n: String) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_bounce(tile)
		if _audio:
			_audio.play_sound(n)

func _bounce(tile: Control) -> void:
	tile.z_index = 10
	var tw := create_tween()
	tw.tween_property(tile, "scale", Vector2(1.18, 1.18), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(tile, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): tile.z_index = 0)
