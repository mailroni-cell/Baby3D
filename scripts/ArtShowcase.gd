# TipTop - ArtShowcase.gd - signed: Claude Sonnet 5.5 2026-11-28
extends Control

signal back_pressed

const PALETTE := ["#FFD6E0", "#D6EEFF", "#FFF1B8", "#D8F5C9", "#E6D9FF", "#FFE0C2"]
const COLORS := {
	"red": "#F0383C", "blue": "#2F7DE1", "yellow": "#FFD21F", "green": "#3DBE4F",
	"orange": "#FF8A1F", "purple": "#9B5DE5", "pink": "#FF6FB5", "brown": "#8B5A2B",
}

const OPTIONS := [0, 2, 4, 6]
const HEB := {
	"red": "אדום", "blue": "כחול", "yellow": "צהוב", "green": "ירוק", "orange": "כתום",
	"purple": "סגול", "pink": "ורוד", "brown": "חום",
	"circle": "עיגול", "square": "ריבוע", "triangle": "משולש", "star": "כוכב", "heart": "לב",
	"cat": "חתול", "cow": "פרה", "pig": "חזיר", "dog": "כלב", "horse": "סוס", "duck": "ברווז",
	"sheep": "כבשה", "frog": "צפרדע", "chick": "אפרוח", "lion": "אריה", "elephant": "פיל", "rabbit": "ארנב",
}

var art_dir := "res://assets/art"
var mode := "images"
var level := 0
var _grid: GridContainer
var _prompt_holder: CenterContainer
var _tiles: Array = []
var _names: Array = []
var _target := ""
var _locked := false
var _audio: Node
var _word: Label
var _voice := ""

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
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	center.add_child(box)
	_prompt_holder = CenterContainer.new()
	box.add_child(_prompt_holder)
	_word = Label.new()
	_word.add_theme_font_size_override("font_size", 64)
	_word.add_theme_color_override("font_color", Color("#5B4A3A"))
	_word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_word.custom_minimum_size = Vector2(0, 80)
	box.add_child(_word)
	for lang in ["he", "iw"]:
		var vs: PackedStringArray = DisplayServer.tts_get_voices_for_language(lang)
		if vs.size() > 0:
			_voice = vs[0]
			break
	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 24)
	_grid.add_theme_constant_override("v_separation", 24)
	box.add_child(_grid)
	if mode == "colors":
		_names = COLORS.keys()
	else:
		var dir := DirAccess.open(art_dir)
		if dir:
			for f in dir.get_files():
				if f.ends_with(".png"):
					_names.append(f.get_basename())
		_names.sort()
	_add_back_button()
	get_viewport().size_changed.connect(_layout)
	_build_round()

func _build_round() -> void:
	for t in _tiles:
		_grid.remove_child(t)
		t.queue_free()
	_tiles.clear()
	for c in _prompt_holder.get_children():
		_prompt_holder.remove_child(c)
		c.queue_free()
	_locked = false
	var shown: Array = _names.duplicate()
	if level > 0:
		shown.shuffle()
		shown = shown.slice(0, mini(OPTIONS[level], shown.size()))
		_target = shown[randi() % shown.size()]
		_prompt_holder.add_child(_make_prompt(_target))
		_speak(_target)
	var i := 0
	for n in shown:
		if mode == "colors":
			_tiles.append(_make_color_tile(n, Color(COLORS[n])))
		else:
			_tiles.append(_make_tile(n, Color(PALETTE[i % PALETTE.size()])))
		i += 1
	_layout()

func _make_prompt(n: String) -> Control:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FFFFFF")
	sb.set_corner_radius_all(40)
	sb.shadow_color = Color(0, 0, 0, 0.15)
	sb.shadow_size = 8
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(120, 120)
	if mode == "colors":
		var ball := Panel.new()
		var sb2 := StyleBoxFlat.new()
		sb2.bg_color = Color(COLORS[n])
		sb2.set_corner_radius_all(400)
		ball.add_theme_stylebox_override("panel", sb2)
		ball.set_anchors_preset(Control.PRESET_FULL_RECT)
		ball.offset_left = 16
		ball.offset_top = 16
		ball.offset_right = -16
		ball.offset_bottom = -16
		ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(ball)
	else:
		var tr := TextureRect.new()
		tr.texture = load("%s/%s.png" % [art_dir, n])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 10
		tr.offset_top = 10
		tr.offset_right = -10
		tr.offset_bottom = -10
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(tr)
	p.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_speak(_target))
	return p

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
	var reserve := 200.0 if level == 0 else 340.0
	var n: int = max(_tiles.size(), 1)
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 60.0) / c - 24.0, (vp.y - reserve) / r - 24.0)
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
		if level == 0:
			_bounce(tile)
			_speak(n)
		else:
			_answer(tile, n)

func _answer(tile: Control, n: String) -> void:
	if _locked:
		return
	if n == _target:
		_locked = true
		_bounce(tile)
		_speak(n)
		await get_tree().create_timer(1.6).timeout
		if is_inside_tree():
			_build_round()
	else:
		_shake(tile)

func _speak(n: String) -> void:
	var w: String = HEB.get(n, "")
	_word.text = w
	if _audio and mode != "colors" and not art_dir.contains("shapes"):
		_audio.play_sound(n)
	elif _voice != "" and w != "":
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(w, _voice, 100, 1.0, 0.85, 0, true)

func _shake(tile: Control) -> void:
	var tw := create_tween()
	tw.tween_property(tile, "rotation", 0.08, 0.06)
	tw.tween_property(tile, "rotation", -0.08, 0.06)
	tw.tween_property(tile, "rotation", 0.0, 0.06)

func _bounce(tile: Control) -> void:
	tile.z_index = 10
	var tw := create_tween()
	tw.tween_property(tile, "scale", Vector2(1.18, 1.18), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(tile, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): tile.z_index = 0)
