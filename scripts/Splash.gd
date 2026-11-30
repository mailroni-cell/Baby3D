# TipTop - Splash.gd - signed: Claude Sonnet 5.5 30/11/2026
extends Control

const I18N := preload("res://scripts/I18N.gd")
const ART := preload("res://scripts/SplashArt.gd")

signal done

const EN := ["T", "i", "p", "T", "o", "p"]
const HE := ["ט", "י", "פ", "ט", "ו", "פ"]
const COLS := ["#FF6B6B", "#4FA3FF", "#34C759", "#FF9F43", "#B07CFF", "#FF6EA8"]
const SEMI := [0, 4, 7, 4, 9, 7, 12, 9, 7, 16, 12, 19]
const IMPACTS := [0.3636, 0.7273, 0.9091]
const L1 := "נוצר באהבה על ידי"
const L2 := "רוני ואורלי שניידר"
const END_AT := 7.0

var _blocks: Array = []
var _rest: Array = []
var _delay: Array = []
var _t := 0.0
var _cam: Camera3D
var _ending := false
var _events: Array = []
var _players: Array = []
var _pi := 0
var _cache := {}
var _beads: Array = []
var _credit := false
var _hop: Array = []
var _font: Font

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 200
	mouse_filter = Control.MOUSE_FILTER_STOP
	_font = load("res://assets/fonts/SecularOne-Regular.ttf")
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_scene()
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(svc)
	var sv := SubViewport.new()
	sv.transparent_bg = true
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_4X
	svc.add_child(sv)
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	sv.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 30, 0)
	sun.light_energy = 1.1
	sv.add_child(sun)
	_cam = Camera3D.new()
	_cam.position = Vector3(0, 0.2, 14.0)
	_cam.fov = 40.0
	sv.add_child(_cam)
	for n in 12:
		var he := n >= 6
		var i := n % 6
		var root := Node3D.new()
		var x := (i - 2.5) * 1.95
		if he:
			x = -x
		root.position = Vector3(x, 9.0, 0)
		sv.add_child(root)
		var m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.55, 1.55, 1.55)
		m.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(COLS[i])
		mat.roughness = 0.3
		mat.clearcoat_enabled = true
		mat.clearcoat = 0.8
		m.material_override = mat
		root.add_child(m)
		var lb := Label3D.new()
		lb.text = HE[i] if he else EN[i]
		lb.font = _font
		lb.font_size = 180
		lb.pixel_size = 0.0075
		lb.outline_size = 16
		lb.outline_modulate = Color(COLS[i]).darkened(0.4)
		lb.position = Vector3(0, 0, 0.78)
		lb.double_sided = false
		root.add_child(lb)
		_blocks.append(root)
		var rest := 1.2 if he else -1.05
		var dl := (2.0 if he else 0.4) + i * 0.22
		_rest.append(rest)
		_delay.append(dl)
		_hop.append(-1)
		var tw := root.create_tween()
		tw.tween_interval(dl)
		tw.tween_property(root, "position:y", rest, 1.0).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		for k in 3:
			_events.append([dl + IMPACTS[k], "land", n, k])
	_events.append([3.6, "credit", 0, 0])
	_events.sort_custom(func(a, b): return a[0] < b[0])
	gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and _t > 0.6:
			_finish())

func _tr(svg: String, sc: float, pos: Vector2, sz: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = ART.tex(svg, sc)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.position = pos
	r.size = sz
	r.pivot_offset = sz / 2.0
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r

func _cloud(x: float, y: float, w: float, h: float, dur: float) -> void:
	var c := Control.new()
	c.position = Vector2(x, y)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	var parts := [[0.0, 0.0, w, h, h / 2.0], [w * 0.14, -h * 0.7, w * 0.46, h * 1.5, w * 0.23], [w * 0.52, -h * 0.45, w * 0.34, h * 1.2, w * 0.17]]
	for q in parts:
		var pn := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.92)
		sb.set_corner_radius_all(int(q[4]))
		pn.add_theme_stylebox_override("panel", sb)
		pn.position = Vector2(q[0], q[1])
		pn.size = Vector2(q[2], q[3])
		pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(pn)
	var tw := c.create_tween().set_loops()
	tw.tween_property(c, "position:x", x + get_viewport_rect().size.x * 0.09, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(c, "position:x", x, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _scene() -> void:
	var vp := get_viewport_rect().size
	var k := vp.x / 1600.0
	_tr(ART.BG, k, Vector2.ZERO, vp)
	var rs := vp.x * 0.15
	var ry := _tr(ART.RAYS, rs / 400.0, Vector2(vp.x * 0.79, vp.y * 0.06), Vector2(rs, rs))
	var rtw := ry.create_tween().set_loops()
	rtw.tween_property(ry, "rotation", TAU, 30.0)
	_cloud(vp.x * 0.06, vp.y * 0.12, vp.x * 0.14, vp.y * 0.06, 9.0)
	_cloud(vp.x * 0.30, vp.y * 0.06, vp.x * 0.11, vp.y * 0.05, 12.0)
	_cloud(vp.x * 0.62, vp.y * 0.20, vp.x * 0.13, vp.y * 0.055, 10.0)
	var bl := [[0.015, "#ff6b9d", 26.0, 0.0], [0.925, "#4fa3ff", 32.0, 9.0], [0.06, "#ffd23c", 38.0, 20.0]]
	for b in bl:
		var sz := Vector2(60.0, 90.0) * k * 1.5
		var r := _tr(ART.BALLOON % b[1], sz.x / 120.0, Vector2(vp.x * b[0], vp.y + sz.y * 0.2), sz)
		var tw := r.create_tween().set_loops()
		tw.tween_interval(b[3] * 0.3)
		tw.tween_property(r, "position:y", -sz.y, b[2] * 0.6)
		tw.tween_callback(func(): r.position.y = vp.y + sz.y * 0.2)
	var fl := [[0.03, 0.44, "#ff7ab6"], [0.91, 0.50, "#ffb347"], [0.94, 0.66, "#8ad0ff"]]
	for i in fl.size():
		var f: Array = fl[i]
		var sz := Vector2(44.0, 34.0) * k * 1.6
		var r := _tr(ART.FLY % [f[2], f[2], f[2], f[2]], sz.x / 88.0, Vector2(vp.x * f[0], vp.y * f[1]), sz)
		var tw := r.create_tween().set_loops()
		tw.tween_property(r, "scale:x", 0.45, 0.25 + i * 0.03).set_trans(Tween.TRANS_SINE)
		tw.tween_property(r, "scale:x", 1.0, 0.25 + i * 0.03).set_trans(Tween.TRANS_SINE)
		var tb := r.create_tween().set_loops()
		tb.tween_property(r, "position:y", r.position.y - vp.y * 0.015, 1.5).set_trans(Tween.TRANS_SINE)
		tb.tween_property(r, "position:y", r.position.y, 1.5).set_trans(Tween.TRANS_SINE)
	for i in 14:
		var sz := Vector2(1, 1) * vp.x * 0.016
		var r := _tr(ART.STAR, sz.x / 40.0, Vector2(fmod(i * 7.3 + 5.0, 96.0) / 100.0 * vp.x, (fmod(i * 11.7 + 30.0, 50.0)) / 100.0 * vp.y), sz)
		r.modulate.a = 0.25
		var tw := r.create_tween().set_loops()
		tw.tween_interval(i * 0.12)
		tw.tween_property(r, "modulate:a", 1.0, 1.0)
		tw.tween_property(r, "modulate:a", 0.25, 1.0)

func _snd(path: String, semi: float, db: float) -> void:
	if _ending:
		return
	if not _cache.has(path):
		_cache[path] = load(path)
	var p: AudioStreamPlayer = _players[_pi]
	_pi = (_pi + 1) % _players.size()
	p.stream = _cache[path]
	p.pitch_scale = pow(2.0, semi / 12.0)
	p.volume_db = db
	p.play()

func _note(n: int, shift: int, db: float) -> void:
	_snd("res://assets/instruments/snd/xylophone_0.mp3", SEMI[(n + shift) % 12], db)

func _fire(e: Array) -> void:
	match e[1]:
		"land":
			var k: int = e[3]
			_note(e[2], 12 if k > 0 else 0, [0.0, -7.0, -12.0][k])
		"credit":
			_build_credit()
		"pop":
			_snd("res://assets/audio/pop.mp3", randf_range(-2.0, 6.0), -9.0)

func _build_credit() -> void:
	_credit = true
	var vp := get_viewport_rect().size
	_line(L1, vp.x * 0.025, vp.y * 0.04, 0.0, 0.0)
	_line(L2, vp.x * 0.028, vp.y * 0.11, 1.7, 1.3)
	_snd("res://assets/instruments/snd/triangle_0.mp3", 0.0, -8.0)

func _line(txt: String, bs: float, top: float, ph: float, delay: float) -> void:
	var vp := get_viewport_rect().size
	var chars := txt.split("")
	var tot := 0.0
	var ws: Array = []
	for c in chars:
		var w := bs * 0.62 if c == " " else bs
		ws.append(w)
		tot += w
	var cum := 0.0
	var count := 0
	for i in chars.size():
		var w: float = ws[i]
		var u := (cum + w / 2.0) / tot
		cum += w
		if chars[i] == " ":
			continue
		var b := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#FFD60A")
		sb.set_corner_radius_all(int(bs))
		sb.border_color = Color("#1B2F63")
		sb.set_border_width_all(3)
		sb.shadow_color = Color(0, 0, 0, 0.25)
		sb.shadow_size = 4
		b.add_theme_stylebox_override("panel", sb)
		b.size = Vector2(bs, bs)
		b.pivot_offset = Vector2(bs, bs) / 2.0
		b.scale = Vector2.ZERO
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := Label.new()
		l.text = chars[i]
		l.add_theme_font_override("font", _font)
		l.add_theme_font_size_override("font_size", int(bs * 0.72))
		l.add_theme_color_override("font_color", Color("#14213D"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
		add_child(b)
		var at := delay + count * 0.07
		count += 1
		var tw := b.create_tween()
		tw.tween_interval(at)
		tw.tween_property(b, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_events.append([_t + at, "pop", 0, 0])
		_beads.append({"b": b, "u": u, "x1": vp.x / 2.0 + tot / 2.0, "w": tot, "top": top, "ph": ph, "bs": bs})
	_events.sort_custom(func(a, b): return a[0] < b[0])

func _process(d: float) -> void:
	if _ending:
		return
	_t += d
	while not _events.is_empty() and _events[0][0] <= _t:
		var e: Array = _events.pop_front()
		_fire(e)
	for n in _blocks.size():
		var s: float = _delay[n] + 1.0
		if _t > s:
			var b: Node3D = _blocks[n]
			var p: float = (_t - s) / 0.6 - (n % 6) * 0.25 - (6 if n >= 6 else 0) * 0.0
			b.position.y = _rest[n] + absf(sin(PI * p)) * 0.14
			b.rotation.y = sin((_t - s) * 1.6 + n) * 0.26
			var fl: int = int(floor(p))
			if fl > _hop[n]:
				_hop[n] = fl
				if fl >= 0 and _t < END_AT - 0.3:
					_note(n, fl, -16.0)
	_cam.position.x = sin(_t * 0.6) * 0.5
	if _credit:
		var vp := get_viewport_rect().size
		for o in _beads:
			var u: float = o["u"]
			var y: float = o["top"] + vp.y * 0.03 * (1.0 - pow(2.0 * u - 1.0, 2.0)) + vp.y * 0.011 * sin(_t * 0.9 + u * 4.2 + o["ph"]) * (0.4 + sin(PI * u))
			var bs: float = o["bs"]
			o["b"].position = Vector2(o["x1"] - u * o["w"] - bs / 2.0, y)
	if _t >= END_AT:
		_finish()

func _finish() -> void:
	if _ending:
		return
	_ending = true
	_events.clear()
	for p in _players:
		p.stop()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func():
		done.emit()
		queue_free())
