# TipTop - Games.gd - signed: Claude Sonnet 5.5 2026-11-29
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")
const LIFE := preload("res://scripts/Life.gd")
const FANCY := preload("res://scripts/Fancy.gd")
const I18N := preload("res://scripts/I18N.gd")
const BALLOONS := preload("res://scripts/Balloons.gd")

signal back_pressed

const ANIMALS := ["cat", "cow", "pig", "dog", "horse", "duck", "sheep", "frog", "chick", "lion", "elephant", "rabbit", "rooster", "donkey", "goat"]

var _state := "hub"
var _layer: Control
var _vo: Node
var _gen := 0
var _locked := false
var _drag := false
var _off := Vector2.ZERO
var _target := ""
var _shadows: Dictionary = {}
var _slot := 200.0
var _home_pos := Vector2.ZERO
var _tnum := 1

func _ready() -> void:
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
	_show_hub()

func _on_back() -> void:
	_gen += 1
	_vo.stop_all()
	if _state == "hub":
		back_pressed.emit()
	else:
		_show_hub()

func _clear() -> void:
	for c in _layer.get_children():
		_layer.remove_child(c)
		c.queue_free()
	_locked = false
	_drag = false

const GAMES := [
	{"k": "shadow", "icon": "res://assets/ui/puzzle.png", "col": "#CDEBFF"},
	{"k": "number", "icon": "res://assets/ui/blocks.png", "col": "#FFE9A8"},
	{"k": "balloons", "icon": "res://assets/balloons/balloon_red.png", "col": "#D8EEFF"},
	{"k": "memory", "icon": "res://assets/ui/card_back.png", "col": "#E4D7FF"},
	{"k": "odd", "icon": "res://assets/ui/question.png", "col": "#FFE0EC"},
	{"k": "sort", "icon": "res://assets/ui/basket.png", "col": "#D6F5C2"},
]

func _card(icon: String, col: Color, pos: Vector2, size: Vector2, label: String, cb: Callable) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.bg_color.a = 0.92
	sb.set_corner_radius_all(48)
	sb.shadow_color = Color(0, 0, 0, 0.2)
	sb.shadow_size = 14
	sb.border_color = Color(1, 1, 1, 0.95)
	sb.set_border_width_all(8)
	p.add_theme_stylebox_override("panel", sb)
	p.position = pos
	p.size = size
	p.pivot_offset = size / 2.0
	var tr := TextureRect.new()
	tr.texture = load(icon)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 20
	tr.offset_top = 14
	tr.offset_right = -20
	tr.offset_bottom = -size.y * 0.3
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	LIFE.alive(tr, 0.4, 0.04, 2.0)
	var fl := FANCY.make(label, int(clampf(size.y * 0.13, 22.0, 46.0)), p)
	fl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	fl.offset_top = -size.y * 0.27
	fl.offset_bottom = -4.0
	p.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			var tw := create_tween()
			tw.tween_property(p, "scale", Vector2(1.1, 1.1), 0.1)
			tw.tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			cb.call())
	_layer.add_child(p)
	return p

func _show_hub() -> void:
	_state = "hub"
	_clear()
	var vp := get_viewport_rect().size
	var n := GAMES.size()
	var cols := 3 if vp.x >= vp.y else 2
	var rows := int(ceil(float(n) / cols))
	var gap := 28.0
	var top := UI.TOP
	var s := minf((vp.x - 60.0) / cols - gap, (vp.y - top - 40.0) / rows - gap)
	s = clampf(s, 140.0, 360.0)
	var total_w := cols * s + (cols - 1) * gap
	var total_h := rows * s + (rows - 1) * gap
	var x0 := (vp.x - total_w) / 2.0
	var y0 := top + (vp.y - top - total_h) / 2.0 - 10.0
	for i in n:
		var g: Dictionary = GAMES[i]
		var k: String = g["k"]
		var pos := Vector2(x0 + (i % cols) * (s + gap), y0 + (i / cols) * (s + gap))
		_card(g["icon"], Color(g["col"]), pos, Vector2(s, s), I18N.t("g_" + k if k != "balloons" else "balloons"), _launch_game.bind(k))

func _launch_game(k: String) -> void:
	if _state != "hub":
		return
	_vo.stop_all()
	var tl: float = _vo.say("gm_t_" + k, "")
	await get_tree().create_timer(clampf(tl, 0.8, 3.5) + 0.2).timeout
	if not is_inside_tree() or _state != "hub":
		return
	match k:
		"shadow": _start_shadow()
		"number": _start_number()
		"balloons": _start_balloons()
		"memory": _start_memory()
		"odd": _start_odd()
		"sort": _start_sort()

func _start_shadow() -> void:
	_state = "shadow"
	_next_shadow()

func _next_shadow() -> void:
	_clear()
	_gen += 1
	var vp := get_viewport_rect().size
	var pool: Array = ANIMALS.duplicate()
	pool.shuffle()
	var three: Array = pool.slice(0, 3)
	_target = three[randi() % 3]
	_slot = clampf(minf(vp.x / 3.6, vp.y * 0.32), 120.0, 340.0)
	var order: Array = three.duplicate()
	order.shuffle()
	_shadows.clear()
	var gap := _slot * 0.25
	var total := 3.0 * _slot + 2.0 * gap
	var sy := vp.y - _slot - vp.y * 0.1
	var plate := Panel.new()
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(1, 1, 1, 0.7)
	psb.set_corner_radius_all(56)
	plate.add_theme_stylebox_override("panel", psb)
	plate.position = Vector2((vp.x - total) / 2.0 - gap, sy - gap * 0.6)
	plate.size = Vector2(total + gap * 2.0, _slot + gap * 1.2)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(plate)
	for i in 3:
		var a: String = order[i]
		var sh := TextureRect.new()
		sh.texture = load("res://assets/art/%s.png" % a)
		sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sh.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sh.size = Vector2(_slot, _slot)
		sh.pivot_offset = sh.size / 2.0
		sh.position = Vector2((vp.x - total) / 2.0 + i * (_slot + gap), sy)
		sh.modulate = Color(0.05, 0.08, 0.2, 0.85)
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(sh)
		_shadows[a] = sh
	var item := TextureRect.new()
	item.texture = load("res://assets/art/%s.png" % _target)
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	item.size = Vector2(_slot * 1.1, _slot * 1.1)
	item.pivot_offset = item.size / 2.0
	_home_pos = Vector2((vp.x - item.size.x) / 2.0, vp.y * 0.1)
	item.position = _home_pos
	item.mouse_filter = Control.MOUSE_FILTER_STOP
	item.gui_input.connect(_on_item_input.bind(item))
	_layer.add_child(item)
	item.scale = Vector2.ZERO
	var tw := create_tween()
	tw.tween_property(item, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var g := _gen
	_vo.say("gm_shadow", "")
	get_tree().create_timer(1.3).timeout.connect(func():
		if is_inside_tree() and g == _gen:
			_vo.say(_target, ""))

func _on_item_input(ev: InputEvent, item: TextureRect) -> void:
	if _locked:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_drag = true
			_off = item.global_position - get_global_mouse_position()
			item.z_index = 20
		elif _drag:
			_drag = false
			_drop(item)
	elif ev is InputEventMouseMotion and _drag:
		item.global_position = get_global_mouse_position() + _off

func _right(n: Control) -> void:
	if OS.has_feature("android"):
		Input.vibrate_handheld(60)
	n.pivot_offset = n.size / 2.0
	var tw := create_tween()
	tw.tween_property(n, "rotation", 0.2, 0.1)
	tw.tween_property(n, "rotation", -0.2, 0.1)
	tw.tween_property(n, "rotation", 0.0, 0.1)
	for ci in ["#FF6B9D", "#FFD21F", "#4FC3F7", "#7CE08A"]:
		FX.burst(self, n.global_position + n.size / 2.0 + Vector2(randf_range(-40, 40), randf_range(-40, 40)), Color(ci), 10)

func _drop(item: TextureRect) -> void:
	var c := item.global_position + item.size / 2.0
	var hit := ""
	for k in _shadows.keys():
		var sh: TextureRect = _shadows[k]
		if c.distance_to(sh.global_position + sh.size / 2.0) < _slot * 0.6:
			hit = k
	if hit == _target:
		_locked = true
		SETTINGS.bump("correct")
		var sh: TextureRect = _shadows[_target]
		var tw := create_tween()
		tw.tween_property(item, "position", sh.position + (sh.size - item.size) / 2.0, 0.2)
		tw.parallel().tween_property(item, "size", sh.size, 0.2)
		sh.modulate = Color(1, 1, 1, 0)
		FX.burst(self, sh.global_position + sh.size / 2.0, Color("#FFD21F"), 18)
		_right(item)
		_vo.say("gm_good", "")
		var g := _gen
		await get_tree().create_timer(2.0).timeout
		if is_inside_tree() and g == _gen and _state == "shadow":
			_next_shadow()
	else:
		item.z_index = 0
		if hit != "":
			_vo.say("gm_try", "")
		var tw2 := create_tween()
		tw2.tween_property(item, "position", _home_pos, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _start_number() -> void:
	_state = "number"
	_next_number()

func _next_number() -> void:
	_clear()
	_gen += 1
	var g := _gen
	var vp := get_viewport_rect().size
	var nums: Array = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	nums.shuffle()
	var three: Array = nums.slice(0, 3)
	_tnum = three[randi() % 3]
	var s := clampf(minf(vp.x / 3.6, vp.y * 0.38), 120.0, 340.0)
	var gap := s * 0.25
	var total := 3.0 * s + 2.0 * gap
	var sy := vp.y - s - vp.y * 0.12
	for i in 3:
		var n: int = three[i]
		var sp := TextureRect.new()
		sp.texture = load("res://assets/numbers/%d.png" % n)
		sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sp.size = Vector2(s, s)
		sp.pivot_offset = sp.size / 2.0
		sp.position = Vector2((vp.x - total) / 2.0 + i * (s + gap), sy)
		sp.mouse_filter = Control.MOUSE_FILTER_STOP
		sp.gui_input.connect(_on_num_input.bind(sp, n))
		_layer.add_child(sp)
		sp.scale = Vector2.ZERO
		var tw := create_tween()
		tw.tween_interval(0.1 * i)
		tw.tween_property(sp, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var ss := clampf(vp.x / (_tnum + 2.0), 40.0, 96.0)
	var rw := _tnum * ss + (_tnum - 1) * 8.0
	for k in _tnum:
		var st := TextureRect.new()
		st.texture = load("res://assets/shapes/star.png")
		st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.size = Vector2(ss, ss)
		st.position = Vector2((vp.x - rw) / 2.0 + k * (ss + 8.0), vp.y * 0.16)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(st)
	_vo.say("gm_where", "")
	get_tree().create_timer(1.1).timeout.connect(func():
		if is_inside_tree() and g == _gen:
			_vo.say("num_%d" % _tnum, ""))

func _on_num_input(ev: InputEvent, sp: TextureRect, n: int) -> void:
	if _locked or not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	if n == _tnum:
		_locked = true
		SETTINGS.bump("correct")
		FX.burst(self, sp.global_position + sp.size / 2.0, Color("#FFD21F"), 18)
		var tw := create_tween()
		tw.tween_property(sp, "scale", Vector2(1.3, 1.3), 0.15)
		tw.tween_property(sp, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		if OS.has_feature("android"):
			Input.vibrate_handheld(60)
		_vo.say("gm_good", "")
		var g := _gen
		await get_tree().create_timer(2.0).timeout
		if is_inside_tree() and g == _gen and _state == "number":
			_next_number()
	else:
		var tw2 := create_tween()
		tw2.tween_property(sp, "rotation", 0.1, 0.06)
		tw2.tween_property(sp, "rotation", -0.1, 0.06)
		tw2.tween_property(sp, "rotation", 0.0, 0.06)
		if OS.has_feature("android"):
			Input.vibrate_handheld(220)
		_vo.say("gm_try", "")

func _start_balloons() -> void:
	_state = "balloons"
	_clear()
	var b := Control.new()
	b.set_script(BALLOONS)
	b.back_pressed.connect(_show_hub)
	_layer.add_child(b)

var _mem_pairs := 3
var _mem_open: Array = []
var _mem_left := 0

func _start_memory() -> void:
	_state = "memory"
	_mem_pairs = 3
	_next_memory()

func _next_memory() -> void:
	_clear()
	_gen += 1
	var vp := get_viewport_rect().size
	var pool: Array = ANIMALS.duplicate()
	pool.shuffle()
	var picks: Array = pool.slice(0, _mem_pairs)
	var cards: Array = picks + picks
	cards.shuffle()
	var n := cards.size()
	var cols := 3 if n <= 6 else 4
	var rows := int(ceil(float(n) / cols))
	var gap := 24.0
	var top := UI.TOP + 10.0
	var s := clampf(minf((vp.x - 60.0) / cols - gap, (vp.y - top - 40.0) / rows - gap), 90.0, 300.0)
	var w := cols * s + (cols - 1) * gap
	var h := rows * s + (rows - 1) * gap
	var x0 := (vp.x - w) / 2.0
	var y0 := top + (vp.y - top - h) / 2.0
	_mem_open.clear()
	_mem_left = n
	for i in n:
		var c := Control.new()
		c.size = Vector2(s, s)
		c.pivot_offset = Vector2(s, s) / 2.0
		c.position = Vector2(x0 + (i % cols) * (s + gap), y0 + (i / cols) * (s + gap))
		var back := TextureRect.new()
		back.texture = load("res://assets/ui/card_back.png")
		var face_bg := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.95)
		sb.set_corner_radius_all(40)
		sb.border_color = Color("#FFC31F")
		sb.set_border_width_all(8)
		face_bg.add_theme_stylebox_override("panel", sb)
		var face := TextureRect.new()
		face.texture = load("res://assets/art/%s.png" % cards[i])
		for t in [back, face]:
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.offset_left = 12
		face.offset_top = 12
		face.offset_right = -12
		face.offset_bottom = -12
		face_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		face_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face_bg.visible = false
		face.visible = false
		c.add_child(back)
		c.add_child(face_bg)
		c.add_child(face)
		LIFE.glint(back, 0.45, 0.0)
		c.set_meta("a", cards[i])
		c.set_meta("up", false)
		c.set_meta("done", false)
		c.set_meta("back", back)
		c.set_meta("face", [face_bg, face])
		c.gui_input.connect(_on_card.bind(c))
		_layer.add_child(c)
		c.scale = Vector2.ZERO
		var tw := create_tween()
		tw.tween_interval(0.07 * i)
		tw.tween_property(c, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _flip(c: Control, up: bool) -> void:
	c.set_meta("up", up)
	var tw := create_tween()
	tw.tween_property(c, "scale:x", 0.0, 0.12)
	tw.tween_callback(func():
		if not is_instance_valid(c):
			return
		c.get_meta("back").visible = not up
		for f in c.get_meta("face"):
			f.visible = up)
	tw.tween_property(c, "scale:x", 1.0, 0.12)

func _on_card(ev: InputEvent, c: Control) -> void:
	if _locked or not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	if c.get_meta("up") or c.get_meta("done"):
		return
	_flip(c, true)
	_mem_open.append(c)
	if _mem_open.size() < 2:
		return
	_locked = true
	var g := _gen
	var a: Control = _mem_open[0]
	var b: Control = _mem_open[1]
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree() or g != _gen:
		return
	if a.get_meta("a") == b.get_meta("a"):
		a.set_meta("done", true)
		b.set_meta("done", true)
		SETTINGS.bump("correct")
		FX.burst(self, a.global_position + a.size / 2.0, Color("#FFD21F"), 12)
		FX.burst(self, b.global_position + b.size / 2.0, Color("#FFD21F"), 12)
		_vo.say(str(a.get_meta("a")), "")
		_mem_left -= 2
		_mem_open.clear()
		if _mem_left <= 0:
			await get_tree().create_timer(1.4).timeout
			if is_inside_tree() and g == _gen:
				_vo.say("gm_good", "")
				await get_tree().create_timer(1.6).timeout
				if is_inside_tree() and g == _gen:
					_mem_pairs = mini(6, _mem_pairs + 1)
					_next_memory()
					return
		_locked = false
	else:
		await get_tree().create_timer(0.5).timeout
		if not is_inside_tree() or g != _gen:
			return
		_flip(a, false)
		_flip(b, false)
		_mem_open.clear()
		_locked = false

func _start_odd() -> void:
	_state = "odd"
	_next_odd()

func _odd_pools() -> Array:
	var fruit := ["apple", "banana", "orange", "strawberry", "grapes", "watermelon", "pear", "pineapple", "lemon"]
	var veh := ["car", "bicycle", "motorcycle", "ship", "train", "airplane", "helicopter", "bus", "tractor"]
	var out: Array = []
	var an: Array = []
	for k in ANIMALS:
		an.append("res://assets/art/%s.png" % k)
	out.append(an)
	var fr: Array = []
	for k in fruit:
		fr.append("res://assets/food/fruit/%s.png" % k)
	out.append(fr)
	var vh: Array = []
	for k in veh:
		vh.append("res://assets/objects/%s.png" % k)
	out.append(vh)
	return out

func _next_odd() -> void:
	_clear()
	_gen += 1
	var vp := get_viewport_rect().size
	var pools := _odd_pools()
	var pl: Array = pools[randi() % pools.size()].duplicate()
	pl.shuffle()
	var same: String = pl[0]
	var odd: String = pl[1]
	var items: Array = [same, same, same, odd]
	items.shuffle()
	var cols := 4 if vp.x > vp.y * 1.3 else 2
	var rows := int(ceil(4.0 / cols))
	var gap := 30.0
	var top := UI.TOP + 10.0
	var s := clampf(minf((vp.x - 60.0) / cols - gap, (vp.y - top - 40.0) / rows - gap), 120.0, 340.0)
	var w := cols * s + (cols - 1) * gap
	var h := rows * s + (rows - 1) * gap
	var x0 := (vp.x - w) / 2.0
	var y0 := top + (vp.y - top - h) / 2.0
	for i in 4:
		var p := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.78)
		sb.set_corner_radius_all(44)
		sb.border_color = Color("#FFFFFF")
		sb.set_border_width_all(6)
		sb.shadow_color = Color(0, 0, 0, 0.18)
		sb.shadow_size = 10
		p.add_theme_stylebox_override("panel", sb)
		p.size = Vector2(s, s)
		p.pivot_offset = Vector2(s, s) / 2.0
		p.position = Vector2(x0 + (i % cols) * (s + gap), y0 + (i / cols) * (s + gap))
		var tr := TextureRect.new()
		tr.texture = load(items[i])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 14
		tr.offset_top = 14
		tr.offset_right = -14
		tr.offset_bottom = -14
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(tr)
		LIFE.alive(tr, 0.35, 0.04, 2.5)
		p.gui_input.connect(_on_odd.bind(p, items[i] == odd))
		_layer.add_child(p)
		p.scale = Vector2.ZERO
		var tw := create_tween()
		tw.tween_interval(0.1 * i)
		tw.tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_odd(ev: InputEvent, p: Panel, is_odd: bool) -> void:
	if _locked or not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	if is_odd:
		_locked = true
		SETTINGS.bump("correct")
		FX.burst(self, p.global_position + p.size / 2.0, Color("#FFD21F"), 18)
		var tw := create_tween()
		tw.tween_property(p, "scale", Vector2(1.25, 1.25), 0.15)
		tw.tween_property(p, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		if OS.has_feature("android"):
			Input.vibrate_handheld(60)
		_vo.say("gm_good", "")
		var g := _gen
		await get_tree().create_timer(2.0).timeout
		if is_inside_tree() and g == _gen and _state == "odd":
			_next_odd()
	else:
		var tw2 := create_tween()
		tw2.tween_property(p, "rotation", 0.08, 0.06)
		tw2.tween_property(p, "rotation", -0.08, 0.06)
		tw2.tween_property(p, "rotation", 0.0, 0.06)
		if OS.has_feature("android"):
			Input.vibrate_handheld(220)
		_vo.say("gm_try", "")

const SORT_COL := {"red": "#E53935", "blue": "#1E88E5", "yellow": "#FDD835", "green": "#43A047", "orange": "#FB8C00", "pink": "#EC407A", "purple": "#8E24AA"}

func _start_sort() -> void:
	_state = "sort"
	_next_sort()

func _next_sort() -> void:
	_clear()
	_gen += 1
	var vp := get_viewport_rect().size
	var cols_all: Array = SORT_COL.keys()
	cols_all.shuffle()
	var three: Array = cols_all.slice(0, 3)
	_target = three[randi() % 3]
	_slot = clampf(minf(vp.x / 3.8, vp.y * 0.28), 110.0, 300.0)
	var gap := _slot * 0.22
	var total := 3.0 * _slot + 2.0 * gap
	var sy := vp.y - _slot - vp.y * 0.07
	_shadows.clear()
	for i in 3:
		var c: String = three[i]
		var p := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(SORT_COL[c])
		sb.set_corner_radius_all(int(_slot * 0.3))
		sb.border_color = Color("#FFFFFF")
		sb.set_border_width_all(10)
		sb.shadow_color = Color(0, 0, 0, 0.25)
		sb.shadow_size = 12
		p.add_theme_stylebox_override("panel", sb)
		p.size = Vector2(_slot, _slot)
		p.position = Vector2((vp.x - total) / 2.0 + i * (_slot + gap), sy)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_layer.add_child(p)
		_shadows[c] = p
	var item := TextureRect.new()
	item.texture = load("res://assets/balls/%s.png" % _target)
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	item.size = Vector2(_slot * 1.1, _slot * 1.1)
	item.pivot_offset = item.size / 2.0
	_home_pos = Vector2((vp.x - item.size.x) / 2.0, UI.TOP + vp.y * 0.08)
	item.position = _home_pos
	item.mouse_filter = Control.MOUSE_FILTER_STOP
	item.gui_input.connect(_on_sort_input.bind(item))
	_layer.add_child(item)
	LIFE.glint(item, 0.5, 0.0)
	item.scale = Vector2.ZERO
	var tw := create_tween()
	tw.tween_property(item, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_sort_input(ev: InputEvent, item: TextureRect) -> void:
	if _locked:
		return
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_drag = true
			_off = item.global_position - get_global_mouse_position()
			item.z_index = 20
		elif _drag:
			_drag = false
			_sort_drop(item)
	elif ev is InputEventMouseMotion and _drag:
		item.global_position = get_global_mouse_position() + _off

func _sort_drop(item: TextureRect) -> void:
	var c := item.global_position + item.size / 2.0
	var hit := ""
	for k in _shadows.keys():
		var b: Control = _shadows[k]
		if c.distance_to(b.global_position + b.size / 2.0) < _slot * 0.65:
			hit = k
	if hit == _target:
		_locked = true
		SETTINGS.bump("correct")
		var b: Control = _shadows[_target]
		var tw := create_tween()
		tw.tween_property(item, "position", b.position + (b.size - item.size) / 2.0, 0.2)
		tw.parallel().tween_property(item, "scale", Vector2(0.7, 0.7), 0.2)
		var bc := b.global_position + b.size / 2.0
		for ci in ["#FFD21F", "#FF6FA5", "#5AD1FF", "#8DE06A"]:
			FX.burst(self, bc, Color(ci), 14)
		b.pivot_offset = b.size / 2.0
		var bt := create_tween()
		bt.tween_property(b, "scale", Vector2(1.25, 0.8), 0.12)
		bt.tween_property(b, "scale", Vector2(0.9, 1.2), 0.12)
		bt.tween_property(b, "scale", Vector2(1.1, 1.1), 0.12)
		bt.tween_property(b, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		var jt := create_tween()
		jt.tween_interval(0.2)
		var by := b.position.y + (b.size.y - item.size.y) / 2.0
		jt.tween_property(item, "position:y", by - _slot * 0.5, 0.18).set_ease(Tween.EASE_OUT)
		jt.tween_property(item, "position:y", by, 0.18).set_ease(Tween.EASE_IN)
		jt.parallel().tween_property(item, "rotation", TAU, 0.36)
		_vo.sfx("laugh%d" % (randi() % 5))
		var g := _gen
		await get_tree().create_timer(0.35).timeout
		if is_inside_tree() and g == _gen:
			for ci in ["#FFB3D9", "#FFE066", "#9AE6FF"]:
				FX.burst(self, bc + Vector2(randf_range(-80, 80), randf_range(-60, 60)), Color(ci), 10)
			var l: float = _vo.say(_target, "")
			await get_tree().create_timer(maxf(l, 0.8) + 0.15).timeout
		if is_inside_tree() and g == _gen:
			var l2: float = _vo.say("gm_good", "")
			await get_tree().create_timer(maxf(l2, 0.8) + 0.5).timeout
			if is_inside_tree() and g == _gen and _state == "sort":
				_next_sort()
				_vo.say("gm_t_sort", "")
	else:
		item.z_index = 0
		if hit != "":
			_vo.say("gm_try", "")
		var tw2 := create_tween()
		tw2.tween_property(item, "position", _home_pos, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
# signed: Claude Sonnet 5.5 30/11/2026
