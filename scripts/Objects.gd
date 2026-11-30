# TipTop - Objects.gd - signed: Claude Sonnet 5.5 2026-11-30 v4
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")

signal back_pressed

const CATS_OBJ := [
	{"key": "veh", "col": "#9ADCFF", "items": ["car", "bicycle", "motorcycle", "ship", "train", "airplane", "helicopter", "bus", "firetruck", "police", "ambulance", "tractor"]},
	{"key": "nat", "col": "#B4F09C", "items": ["flower", "bee", "butterfly", "ladybug", "snail", "tree", "mushroom", "rainbow", "sunflower", "rain", "moon", "thunder"]},
	{"key": "home", "col": "#FFE57A", "items": ["clock", "phone", "bell", "duck", "ball", "kettle", "door", "tap", "bulb", "washer", "toothbrush", "teddy", "vacuum", "hairdryer", "shower"]},
	{"key": "sea", "col": "#BFD9FF", "items": ["fish", "whale", "dolphin", "octopus", "crab", "turtle", "seahorse", "starfish", "seagull", "wave", "jellyfish", "shark"]},
]
const CATS_FOOD := [
	{"key": "fruit", "dir": "fruit", "col": "#FFC9D6", "items": ["apple", "banana", "orange", "strawberry", "grapes", "watermelon", "pear", "pineapple", "lemon"]},
	{"key": "veg", "dir": "veg", "col": "#C6F0A8", "items": ["carrot", "tomato", "cucumber", "potato", "onion", "corn", "pepper", "broccoli", "eggplant"]},
	{"key": "meal", "dir": "meal", "col": "#FFE9A8", "items": ["bread", "cheese", "egg", "milk", "pizza", "icecream", "cookie", "cupcake", "honey"]},
]
const CATS_MAT := [
	{"key": "wet", "dir": "mat", "col": "#9ADCFF", "items": ["water", "drop", "mud", "bubbles", "sponge", "puddle", "soap", "ice"]},
	{"key": "dry", "dir": "mat", "col": "#FFE0A0", "items": ["sand", "stone", "wood", "leaves", "paper", "beads"]},
	{"key": "soft", "dir": "mat", "col": "#FFC9E0", "items": ["wool", "cotton", "feather", "pillow", "fur", "blanket"]},
]
const CATS_FAM := [
	{"key": "family", "col": "#FFC9D6", "items": ["dad", "mom", "grandpa", "grandma", "brother", "sister", "baby"]},
]
const PALETTE := ["#FFC48F", "#A8DBFF", "#FFE57A", "#B4F09C", "#CDB6FF", "#FFB8CE"]
const ANIM := {
	"car": "ride", "bus": "ride", "firetruck": "ride", "police": "ride", "motorcycle": "ride", "train": "ride", "bicycle": "ride", "ship": "sail",
	"airplane": "fly", "helicopter": "fly", "butterfly": "fly", "bee": "fly", "seagull": "fly",
	"clock": "shake", "phone": "shake", "bell": "shake", "kettle": "shake", "door": "knock",
	"fish": "swim", "whale": "swim", "dolphin": "jump", "turtle": "swim", "octopus": "swim", "crab": "knock", "seahorse": "swim", "starfish": "spin",
	"flower": "sway", "sunflower": "sway", "tree": "sway", "rainbow": "grow", "mushroom": "grow", "snail": "ride", "ladybug": "fly",
	"bulb": "glow", "tap": "drip", "duck": "jump", "ball": "jump",
	"ambulance": "ride", "moon": "glow", "thunder": "glow", "washer": "shake", "toothbrush": "shake", "teddy": "jump", "jellyfish": "swim", "shark": "swim", "water": "drip", "drop": "drip", "paper": "sway", "beads": "knock", "fur": "sway", "blanket": "grow", "puddle": "drip", "soap": "jump", "ice": "shake", "vacuum": "ride", "hairdryer": "shake", "shower": "drip", "mud": "sway", "bubbles": "jump", "sponge": "grow", "sand": "sway", "stone": "shake", "wood": "knock", "leaves": "sway", "wool": "sway", "cotton": "grow", "feather": "sway", "pillow": "jump", "tractor": "ride", "rain": "drip", "wave": "swim",
	"banana": "sway", "carrot": "jump", "apple": "jump", "grapes": "sway", "pizza": "spin", "icecream": "sway", "cookie": "spin",
}
var catalog := "objects"

var _field: Control
var _tiles: Array = []
var _state := "cats"
var _cat := 0
var _vo: Node
var _sfx: AudioStreamPlayer
var _gen := 0
var _cache := {}
var _busy := false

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
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	UI.nav(self, _on_back, func(): back_pressed.emit())
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_show_cats()
	_layout.call_deferred()

func _on_back() -> void:
	if _state == "grid" and catalog != "fam":
		_gen += 1
		_sfx.stop()
		_show_cats()
	else:
		back_pressed.emit()

func _cats() -> Array:
	if catalog == "food":
		return CATS_FOOD
	if catalog == "mat":
		return CATS_MAT
	if catalog == "fam":
		return CATS_FAM
	return CATS_OBJ

func _pic(key: String) -> String:
	if catalog == "food":
		for c in CATS_FOOD:
			if key in c["items"]:
				return "res://assets/food/%s/%s.png" % [c["dir"], key]
	if catalog == "mat":
		return "res://assets/mat/%s.png" % key
	if catalog == "fam":
		return "res://assets/family/%s.png" % key
	return "res://assets/objects/%s.png" % key

func _vkey(key: String) -> String:
	return ("food_" if catalog == "food" else ("mat_" if catalog == "mat" else ("fam_" if catalog == "fam" else "obj_"))) + key

func _clear() -> void:
	for t in _tiles:
		_field.remove_child(t)
		t.queue_free()
	_tiles.clear()

func _show_cats() -> void:
	if catalog == "fam":
		_show_items(0)
		return
	_state = "cats"
	_busy = false
	_clear()
	var i := 0
	for c in _cats():
		_tiles.append(_cat_tile(c, i))
		i += 1
	_layout()

func _show_items(ci: int) -> void:
	_state = "grid"
	_cat = ci
	_clear()
	var i := 0
	for k in _cats()[ci]["items"]:
		_tiles.append(_item_tile(k, Color(PALETTE[i % PALETTE.size()]), i))
		i += 1
	_layout()
	for t in _tiles:
		t.scale = Vector2.ZERO
	for j in _tiles.size():
		var tw := create_tween()
		tw.tween_interval(0.05 * j)
		tw.tween_property(_tiles[j], "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _base_tile(col: Color, rad: int) -> Panel:
	var tile := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(rad)
	sb.shadow_color = Color(0, 0, 0, 0.15)
	sb.shadow_size = 10
	tile.add_theme_stylebox_override("panel", sb)
	_field.add_child(tile)
	return tile

func _img(path: String, pad: float) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = pad
	tr.offset_top = pad
	tr.offset_right = -pad
	tr.offset_bottom = -pad
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

func _cat_tile(c: Dictionary, idx: int) -> Control:
	var tile := _base_tile(Color(c["col"]), 56)
	var items: Array = c["items"]
	for j in 4:
		var tr := _img(_pic(items[j]), 0.0)
		tr.set_anchors_preset(Control.PRESET_TOP_LEFT)
		tr.anchor_left = 0.08 + 0.43 * (j % 2)
		tr.anchor_top = 0.08 + 0.43 * (j / 2)
		tr.anchor_right = tr.anchor_left + 0.41
		tr.anchor_bottom = tr.anchor_top + 0.41
		tr.offset_left = 0
		tr.offset_top = 0
		tr.offset_right = 0
		tr.offset_bottom = 0
		tile.add_child(tr)
		var tw := tr.create_tween().set_loops()
		tw.tween_interval(0.2 * j + 0.15 * idx)
		tw.tween_property(tr, "scale", Vector2(1.06, 1.06), 1.0).set_trans(Tween.TRANS_SINE)
		tw.tween_property(tr, "scale", Vector2.ONE, 1.0).set_trans(Tween.TRANS_SINE)
		tr.resized.connect(func(): tr.pivot_offset = tr.size / 2.0)
	tile.gui_input.connect(_on_cat_input.bind(tile, idx, c))
	return tile

func _item_tile(key: String, col: Color, idx: int) -> Control:
	var tile := _base_tile(col, 44)
	var tr := _img(_pic(key), 14.0)
	tile.add_child(tr)
	tile.set_meta("img", tr)
	tile.set_meta("key", key)
	tr.resized.connect(func(): tr.pivot_offset = tr.size / 2.0)
	var tw := tr.create_tween().set_loops()
	var ph := 1.3 + idx * 0.19
	tw.tween_property(tr, "rotation", 0.025, ph).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(tr, "rotation", -0.025, ph).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tile.gui_input.connect(_on_item_input.bind(tile, key))
	return tile

func _layout() -> void:
	var vp := get_viewport_rect().size
	var gap := 24.0
	var n := _tiles.size()
	if n == 0:
		return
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

func _stream(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	if not _cache.has(path):
		var st: AudioStream = load(path)
		if st is AudioStreamMP3:
			st.loop = false
		_cache[path] = st
	return _cache[path]

func _on_cat_input(ev: InputEvent, tile: Control, idx: int, c: Dictionary) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or _busy:
		return
	_busy = true
	_vo.say("cat_" + c["key"], "")
	var tw := create_tween()
	tw.tween_property(tile, "scale", Vector2(1.15, 1.15), 0.12)
	tw.tween_property(tile, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	FX.burst(self, tile.global_position + tile.size / 2.0, Color(c["col"]).darkened(0.1), 10)
	await get_tree().create_timer(0.9).timeout
	if is_inside_tree():
		_show_items(idx)
		_busy = false

func _on_item_input(ev: InputEvent, tile: Control, key: String) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_tap(tile, key)

func _tap(tile: Control, key: String) -> void:
	SETTINGS.bump("taps")
	_gen += 1
	var g := _gen
	_animate(tile, key)
	FX.burst(self, tile.global_position + tile.size / 2.0, Color(PALETTE.pick_random()), 8)
	var delay := 0.0
	var st: AudioStream = null
	if catalog != "food" and catalog != "fam":
		st = _stream("res://assets/%s/snd/%s.mp3" % ["mat" if catalog == "mat" else "objects", key])
	if st != null:
		_sfx.stream = st
		_sfx.play()
		MusicBus.duck(minf(st.get_length(), 3.3))
		delay = minf(st.get_length(), 3.3)
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
		if g != _gen or not is_inside_tree():
			return
		_sfx.stop()
	_vo.say(_vkey(key), "")

func _animate(tile: Control, key: String) -> void:
	var img: Control = tile.get_meta("img")
	if tile.has_meta("tw"):
		var old: Tween = tile.get_meta("tw")
		if old and old.is_valid():
			old.kill()
	img.position = Vector2(14, 14)
	img.scale = Vector2.ONE
	tile.rotation = 0.0
	tile.z_index = 5
	var s: float = tile.size.x
	var base := Vector2(14, 14)
	var kind: String = ANIM.get(key, "bounce")
	var tw := create_tween()
	tile.set_meta("tw", tw)
	match kind:
		"ride":
			tw.tween_property(img, "position", base + Vector2(s * 0.16, 0), 0.35).set_trans(Tween.TRANS_SINE)
			tw.tween_property(img, "position", base + Vector2(-s * 0.16, 0), 0.7).set_trans(Tween.TRANS_SINE)
			tw.tween_property(img, "position", base, 0.35).set_trans(Tween.TRANS_SINE)
		"sail":
			tw.tween_property(img, "position", base + Vector2(s * 0.12, -s * 0.04), 0.5).set_trans(Tween.TRANS_SINE)
			tw.tween_property(img, "position", base + Vector2(-s * 0.12, s * 0.04), 1.0).set_trans(Tween.TRANS_SINE)
			tw.tween_property(img, "position", base, 0.5).set_trans(Tween.TRANS_SINE)
		"fly":
			tw.tween_property(img, "position", base + Vector2(s * 0.1, -s * 0.14), 0.4).set_trans(Tween.TRANS_SINE)
			tw.tween_property(img, "position", base + Vector2(-s * 0.1, -s * 0.2), 0.6).set_trans(Tween.TRANS_SINE)
			tw.tween_property(img, "position", base, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		"shake":
			for i in 6:
				tw.tween_property(tile, "rotation", 0.1 if i % 2 == 0 else -0.1, 0.07)
			tw.tween_property(tile, "rotation", 0.0, 0.1)
		"knock":
			for i in 4:
				tw.tween_property(img, "position", base + Vector2(8, 0), 0.05)
				tw.tween_property(img, "position", base - Vector2(8, 0), 0.05)
			tw.tween_property(img, "position", base, 0.08)
		"swim":
			tw.tween_property(img, "position", base + Vector2(s * 0.12, -s * 0.06), 0.45).set_trans(Tween.TRANS_SINE)
			tw.parallel().tween_property(tile, "rotation", 0.08, 0.45)
			tw.tween_property(img, "position", base + Vector2(-s * 0.12, s * 0.05), 0.9).set_trans(Tween.TRANS_SINE)
			tw.parallel().tween_property(tile, "rotation", -0.08, 0.9)
			tw.tween_property(img, "position", base, 0.45).set_trans(Tween.TRANS_SINE)
			tw.parallel().tween_property(tile, "rotation", 0.0, 0.45)
		"jump":
			for i in 2:
				tw.tween_property(img, "position", base + Vector2(0, -s * 0.2), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(img, "position", base, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		"spin":
			tw.tween_property(tile, "rotation", TAU, 0.9).set_trans(Tween.TRANS_SINE)
		"sway":
			for i in 3:
				tw.tween_property(tile, "rotation", 0.14, 0.2)
				tw.tween_property(tile, "rotation", -0.14, 0.4)
			tw.tween_property(tile, "rotation", 0.0, 0.2)
		"grow":
			tw.tween_property(img, "scale", Vector2(1.25, 1.25), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(img, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		"glow":
			for i in 3:
				tw.tween_property(img, "modulate", Color(1.5, 1.4, 0.9), 0.15)
				tw.tween_property(img, "modulate", Color.WHITE, 0.2)
		"drip":
			tw.tween_property(img, "scale", Vector2(1.1, 0.9), 0.1)
			tw.tween_property(img, "scale", Vector2(0.95, 1.1), 0.12)
			tw.tween_property(img, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_:
			tw.tween_property(img, "scale", Vector2(1.2, 1.2), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(img, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		if is_instance_valid(tile):
			tile.z_index = 0
			tile.rotation = 0.0)
# signed: Claude Sonnet 5.5 30/11/2026
# signed: Claude Sonnet 5.5 30/11/2026
