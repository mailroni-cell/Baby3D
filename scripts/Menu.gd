# TipTop - Menu.gd - signed: Claude Sonnet 5.5 2026-11-28
extends Control

const SHOWCASE := preload("res://scripts/ArtShowcase.gd")
const AUDIO := preload("res://scripts/AudioManager.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const GATE := preload("res://scripts/ParentGate.gd")
const ITEMS := [
	{"key": "animals", "dir": "res://assets/art", "mode": "images", "icon": "res://assets/art/lion.png", "col": "#FFE0C2"},
	{"key": "shapes", "dir": "res://assets/shapes", "mode": "images", "icon": "res://assets/shapes/star.png", "col": "#D6EEFF"},
	{"key": "colors", "dir": "", "mode": "colors", "icon": "", "col": "#E6D9FF"},
]

var _row: HBoxContainer
var _menu_root: Control
var _tiles: Array = []
var _hold: Timer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_root = Control.new()
	_menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_menu_root)
	var bg := ColorRect.new()
	bg.color = Color("#FFF8E7")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_root.add_child(center)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 36)
	center.add_child(_row)
	for it in ITEMS:
		_tiles.append(_make_tile(it))
	_add_gear()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _add_gear() -> void:
	var g := Button.new()
	g.text = "⚙"
	g.add_theme_font_size_override("font_size", 40)
	g.anchor_left = 1.0
	g.anchor_right = 1.0
	g.offset_left = -96.0
	g.offset_right = -16.0
	g.offset_top = 16.0
	g.offset_bottom = 96.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#E6E0D0")
	sb.set_corner_radius_all(40)
	for s in ["normal", "hover", "pressed"]:
		g.add_theme_stylebox_override(s, sb)
	g.add_theme_color_override("font_color", Color("#8A8372"))
	_hold = Timer.new()
	_hold.one_shot = true
	_hold.wait_time = 1.5
	_hold.timeout.connect(_open_gate)
	add_child(_hold)
	g.button_down.connect(_hold.start)
	g.button_up.connect(_hold.stop)
	_menu_root.add_child(g)

func _open_gate() -> void:
	var gate: Control = Control.new()
	gate.set_script(GATE)
	gate.closed.connect(func(): gate.queue_free())
	add_child(gate)

func _make_tile(it: Dictionary) -> Control:
	var tile := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(it["col"])
	sb.set_corner_radius_all(56)
	sb.shadow_color = Color(0, 0, 0, 0.18)
	sb.shadow_size = 14
	tile.add_theme_stylebox_override("panel", sb)
	if it["icon"] != "":
		var tr := TextureRect.new()
		tr.texture = load(it["icon"])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 20
		tr.offset_top = 20
		tr.offset_right = -20
		tr.offset_bottom = -20
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(tr)
	else:
		var cols := ["#F0383C", "#2F7DE1", "#FFD21F", "#3DBE4F"]
		for i in range(4):
			var d := Panel.new()
			var s2 := StyleBoxFlat.new()
			s2.bg_color = Color(cols[i])
			s2.set_corner_radius_all(300)
			d.add_theme_stylebox_override("panel", s2)
			d.anchor_left = 0.12 + 0.4 * (i % 2)
			d.anchor_top = 0.12 + 0.4 * (i / 2)
			d.anchor_right = d.anchor_left + 0.36
			d.anchor_bottom = d.anchor_top + 0.36
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tile.add_child(d)
	tile.gui_input.connect(_on_input.bind(tile, it))
	_row.add_child(tile)
	return tile

func _layout() -> void:
	var vp := get_viewport_rect().size
	var s: float = max(min((vp.x - 80.0) / 3.0 - 36.0, vp.y - 120.0), 120.0)
	for t in _tiles:
		t.custom_minimum_size = Vector2(s, s)
		t.pivot_offset = Vector2(s, s) / 2.0

func _on_input(ev: InputEvent, tile: Control, it: Dictionary) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var tw := create_tween()
		tw.tween_property(tile, "scale", Vector2(1.12, 1.12), 0.1)
		tw.tween_property(tile, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): _open(it))

func _open(it: Dictionary) -> void:
	var sc: Control = Control.new()
	sc.set_script(SHOWCASE)
	sc.art_dir = it["dir"]
	sc.mode = it["mode"]
	sc.level = SETTINGS.get_level()
	var am := Node.new()
	am.name = "AudioManager"
	am.set_script(AUDIO)
	sc.add_child(am)
	sc.back_pressed.connect(func():
		sc.queue_free()
		_menu_root.visible = true)
	_menu_root.visible = false
	add_child(sc)
