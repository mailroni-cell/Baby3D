# TipTop - ArtShowcase.gd - signed: Claude Sonnet 5.5 2026-11-29 v5
extends Control

const SETTINGS := preload("res://scripts/Settings.gd")
const UI := preload("res://scripts/UiButtons.gd")

signal back_pressed

const PALETTE := ["#FFB8CE", "#A8DBFF", "#FFE57A", "#B4F09C", "#CDB6FF", "#FFC48F"]
const COLORS := {
	"red": "#FF1F3D", "blue": "#1565FF", "yellow": "#FFE000", "green": "#18D32B",
	"orange": "#FF7A00", "purple": "#A020F0", "pink": "#FF3CAC", "brown": "#8B4A1E",
	"black": "#17171C", "white": "#FFFFFF", "turquoise": "#00D9C8", "gray": "#8E94A0", "lightblue": "#5CC8FF",
	"lime": "#A6FF00", "maroon": "#6B0F1A",
}

const OPTIONS := [0, 2, 4, 6]
const FX := preload("res://scripts/Fx.gd")
const BG := preload("res://scripts/Bg.gd")
const LIFE := preload("res://scripts/Life.gd")
const VOICE := preload("res://scripts/Voice.gd")
const ANIMALS := ["cat", "cow", "pig", "dog", "horse", "duck", "sheep", "frog", "chick", "lion", "elephant", "rabbit", "rooster", "donkey", "goat"]
const HEB := {
	"red": "אדום", "blue": "כחול", "yellow": "צהוב", "green": "ירוק", "orange": "כתום",
	"purple": "סגול", "pink": "ורוד", "brown": "חום",
	"black": "שחור", "white": "לבן", "turquoise": "טורקיז", "gray": "אפור", "lightblue": "תכלת", "lime": "ליים", "maroon": "בורדו",
	"oval": "אליפסה", "rectangle": "מלבן", "diamond": "מעוין", "crescent": "סהר", "hexagon": "משושה",
	"circle": "עיגול", "square": "ריבוע", "triangle": "משולש", "star": "כוכב", "heart": "לב",
	"cat": "חתול", "cow": "פרה", "pig": "חזיר", "dog": "כלב", "horse": "סוס", "duck": "ברווז",
	"sheep": "כבשה", "frog": "צפרדע", "chick": "אפרוח", "lion": "אריה", "elephant": "פיל", "rabbit": "ארנב",
}

var art_dir := "res://assets/art"
var mode := "images"
var level := 0
var _grid: Control
var _prompt_holder: CenterContainer
var _tiles: Array = []
var _names: Array = []
var _target := ""
var _locked := false
var _audio: Node
var _vo: Node
var _gen := 0
var _over: Control
var _over_tile: Control

func _ready() -> void:
	_audio = get_node_or_null("AudioManager")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	BG.build(self, false, 3, 8)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(box)
	_prompt_holder = CenterContainer.new()
	box.add_child(_prompt_holder)
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	_grid = Control.new()
	box.add_child(_grid)
	if mode == "colors":
		_names = COLORS.keys()
	else:
		var dir := DirAccess.open(art_dir)
		if dir:
			for f in dir.get_files():
				var fn := f.trim_suffix(".import")
				if fn.ends_with(".png") and not _names.has(fn.get_basename()):
					_names.append(fn.get_basename())
		_names.sort()
	_add_back_button()
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_build_round()
	_layout.call_deferred()

func _build_round() -> void:
	for t in _tiles:
		_grid.remove_child(t)
		t.queue_free()
	_tiles.clear()
	for c in _prompt_holder.get_children():
		_prompt_holder.remove_child(c)
		c.queue_free()
	_locked = false
	_prompt_holder.visible = level > 0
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
	var tr := TextureRect.new()
	tr.texture = load(_img(n))
	LIFE.glint(tr, 0.5, 0.0)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	UI.home(self, func(): back_pressed.emit())

func _base_tile(col: Color) -> Panel:
	var tile := Panel.new()
	var sb := StyleBoxFlat.new()
	col.a = 0.92
	sb.bg_color = col
	sb.set_corner_radius_all(44)
	sb.border_color = Color(1, 1, 1, 0.95)
	sb.set_border_width_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.18)
	sb.shadow_size = 12
	tile.add_theme_stylebox_override("panel", sb)
	_grid.add_child(tile)
	return tile

func _make_tile(n: String, col: Color) -> Control:
	var tile := _base_tile(col)
	var tr := TextureRect.new()
	tr.texture = load("%s/%s.png" % [art_dir, n])
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 14
	tr.offset_top = 14
	tr.offset_right = -14
	tr.offset_bottom = -14
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(tr)
	tile.gui_input.connect(_on_tile_input.bind(tile, n))
	return tile

func _make_color_tile(n: String, _col: Color) -> Control:
	var tile := _base_tile(Color("#EDF1F7"))
	var tr := TextureRect.new()
	tr.texture = load(_img(n))
	LIFE.glint(tr, 0.5, 0.0)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 18
	tr.offset_top = 18
	tr.offset_right = -18
	tr.offset_bottom = -18
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(tr)
	tile.gui_input.connect(_on_tile_input.bind(tile, n))
	return tile

func _img(n: String) -> String:
	if mode == "colors":
		return "res://assets/balls/%s.png" % n
	return "%s/%s.png" % [art_dir, n]

func _layout() -> void:
	var vp := get_viewport_rect().size
	var gap := 24.0
	var reserve := 150.0 if level == 0 else 330.0
	var n: int = max(_tiles.size(), 1)
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 80.0) / c - gap, (vp.y - reserve) / r - gap)
		if cand > best_s:
			best_s = cand
			best_c = c
	var s: float = clampf(best_s, 110.0, 600.0)
	var rows := int(ceil(float(n) / best_c))
	_grid.custom_minimum_size = Vector2(best_c * s + (best_c - 1) * gap, rows * s + (rows - 1) * gap)
	var width := _grid.custom_minimum_size.x
	for i in _tiles.size():
		var t: Control = _tiles[i]
		var row := i / best_c
		var in_row: int = mini(best_c, _tiles.size() - row * best_c)
		var rw := in_row * s + (in_row - 1) * gap
		var col := i % best_c
		t.size = Vector2(s, s)
		t.custom_minimum_size = Vector2(s, s)
		t.position = Vector2((width - rw) / 2.0 + col * (s + gap), row * (s + gap))
		t.pivot_offset = Vector2(s, s) / 2.0

func _on_tile_input(ev: InputEvent, tile: Control, n: String) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if level == 0:
			_reveal(tile, n)
			_speak(n)
		else:
			_answer(tile, n)

func _answer(tile: Control, n: String) -> void:
	if _locked:
		return
	if n == _target:
		SETTINGS.bump("correct")
		_locked = true
		_reveal(tile, n)
		_speak(n)
		await get_tree().create_timer(1.6).timeout
		if is_inside_tree():
			_build_round()
	else:
		_shake(tile)

func _speak(n: String) -> void:
	SETTINGS.bump("taps")
	_gen += 1
	var g := _gen
	_vo.stop_all()
	if _audio:
		_audio.stop_sound()
	var w: String = HEB.get(n, "")
	if n in ANIMALS:
		if _vo.can_say(n):
			var vl: float = _vo.say(n, w)
			get_tree().create_timer(maxf(vl, 0.4)).timeout.connect(func():
				if is_inside_tree() and _audio and g == _gen:
					_audio.play_sound(n))
		elif _audio:
			_audio.play_sound(n)
	else:
		_vo.say(n, w)

func _shake(tile: Control) -> void:
	var tw := create_tween()
	tw.tween_property(tile, "rotation", 0.08, 0.06)
	tw.tween_property(tile, "rotation", -0.08, 0.06)
	tw.tween_property(tile, "rotation", 0.0, 0.06)

func _bounce(tile: Control) -> void:
	tile.z_index = 10
	FX.burst(self, tile.global_position + tile.size / 2.0, Color(["#FF6FB5", "#FFD21F", "#3DBE4F", "#2F7DE1", "#FF8A1F"].pick_random()), 10)
	var tw := create_tween()
	match randi() % 3:
		0:
			tw.tween_property(tile, "scale", Vector2(1.25, 1.25), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(tile, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		1:
			tw.tween_property(tile, "scale", Vector2(1.2, 1.2), 0.1)
			tw.tween_property(tile, "rotation", TAU, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(tile, "scale", Vector2.ONE, 0.25)
		_:
			tw.tween_property(tile, "scale", Vector2(1.12, 1.12), 0.08)
			for a in [0.2, -0.2, 0.15, -0.15, 0.0]:
				tw.tween_property(tile, "rotation", a, 0.08)
			tw.tween_property(tile, "scale", Vector2.ONE, 0.15)
	tw.tween_callback(func():
		tile.z_index = 0
		tile.rotation = 0.0)

func _reveal(tile: Control, n: String) -> void:
	if mode == "colors" or art_dir.ends_with("shapes"):
		_popout(tile, n)
	else:
		_bounce(tile)

func _popout(tile: Control, n: String) -> void:
	if _over and is_instance_valid(_over):
		_over.queue_free()
		_over_tile.modulate.a = 1.0
	var vp := get_viewport_rect().size
	var ov := Control.new()
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.z_index = 50
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ov.add_child(dim)
	var tr := TextureRect.new()
	tr.texture = load(_img(n))
	LIFE.glint(tr, 0.5, 0.0)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s0 := tile.size
	var p0 := tile.global_position
	tr.size = s0
	tr.position = p0
	ov.add_child(tr)
	add_child(ov)
	_over = ov
	_over_tile = tile
	tile.modulate.a = 0.0
	var big := minf(vp.x, vp.y) * 0.72
	var target := (vp - Vector2(big, big)) / 2.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(tr, "size", Vector2(big, big), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(tr, "position", target, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(dim, "color:a", 0.5, 0.3)
	FX.burst(ov, vp / 2.0, Color(["#FF3CAC", "#FFE000", "#18D32B", "#1565FF", "#FF7A00"].pick_random()), 14)
	var done := func():
		if not is_instance_valid(ov) or ov.has_meta("c"):
			return
		ov.set_meta("c", true)
		var t2 := create_tween()
		t2.set_parallel(true)
		t2.tween_property(tr, "size", s0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t2.tween_property(tr, "position", p0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t2.tween_property(dim, "color:a", 0.0, 0.35)
		t2.chain().tween_callback(func():
			if is_instance_valid(tile):
				tile.modulate.a = 1.0
			if is_instance_valid(ov):
				ov.queue_free())
	ov.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			done.call())
	get_tree().create_timer(2.2).timeout.connect(func():
		if is_instance_valid(ov) and _over == ov:
			done.call())
# signed: Claude Sonnet 5.5 30/11/2026
