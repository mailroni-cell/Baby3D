# TipTop - Menu.gd - signed: Claude Sonnet 5.5 2026-11-29 v6
extends Control

const SHOWCASE := preload("res://scripts/ArtShowcase.gd")
const AUDIO := preload("res://scripts/AudioManager.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const GATE := preload("res://scripts/ParentGate.gd")
const UI := preload("res://scripts/UiButtons.gd")
const BALLOONS := preload("res://scripts/Balloons.gd")
const MUSICLIST := preload("res://scripts/MusicList.gd")
const INSTRUMENTS := preload("res://scripts/Instruments.gd")
const OBJECTS := preload("res://scripts/Objects.gd")
const FLOATERS := preload("res://scripts/Floaters.gd")
const GAMES := preload("res://scripts/Games.gd")
const BG := preload("res://scripts/Bg.gd")
const REST := preload("res://scripts/Rest.gd")
const FANCY := preload("res://scripts/Fancy.gd")
const LIFE := preload("res://scripts/Life.gd")
const I18N := preload("res://scripts/I18N.gd")
const SONGS := preload("res://scripts/Songs.gd")
const LEARN := preload("res://scripts/Learn.gd")
const CLOCK := preload("res://scripts/Clock.gd")
const CHALLENGE := preload("res://scripts/Challenge.gd")
const SPLASH := preload("res://scripts/Splash.gd")
const NAMEP := preload("res://scripts/NamePrompt.gd")
const VOICE := preload("res://scripts/Voice.gd")
const NIGHT := preload("res://scripts/NightMode.gd")
const SPEAK := preload("res://scripts/Speak.gd")
const ITEMS := [
	{"key": "animals", "mode": "animals", "icon": "res://assets/art/lion.png", "col": "#FFD9B0"},
	{"key": "numbers", "mode": "numbers", "icon": "res://assets/ui/blocks.png", "col": "#FFE9A8"},
	{"key": "shapes", "mode": "shapes", "icon": "res://assets/shapes/star.png", "col": "#CDEBFF"},
	{"key": "materials", "mode": "mat", "icon": "res://assets/mat/water.png", "col": "#D8EEFF"},
	{"key": "instruments", "mode": "instruments", "icon": "res://assets/instruments/xylophone.png", "col": "#FFF0B8"},
	{"key": "objects", "mode": "objects", "icon": "res://assets/objects/car.png", "col": "#D6F5C2"},
	{"key": "food", "mode": "food", "icon": "res://assets/ui/basket.png", "col": "#FFD6E0"},
	{"key": "family", "mode": "fam", "icon": "res://assets/ui/family.png", "col": "#FFE0EC"},
	{"key": "songs", "mode": "songs", "icon": "res://assets/songs/ic_2.png", "col": "#D9E8FF"},
	{"key": "games", "mode": "games", "icon": "res://assets/ui/puzzle.png", "col": "#E4D7FF"},
	{"key": "letters", "mode": "letters", "icon": "res://assets/ui/ic_letters.png", "col": "#FFD6E0", "min": 36},
	{"key": "think", "mode": "think", "icon": "res://assets/ui/ic_think.png", "col": "#D6F5C2", "min": 48},
	{"key": "clock", "mode": "clock", "icon": "res://assets/ui/ic_clock.png", "col": "#FFF0B8", "min": 60},
	{"key": "english", "mode": "english", "icon": "res://assets/ui/ic_english.png", "col": "#D9E8FF", "min": 60},
]

const SHAPES := ["circle", "square", "triangle", "star", "heart", "oval", "rectangle", "diamond", "crescent", "hexagon"]
var _row: Control
var _menu_root: Control
var _tiles: Array = []
var _used := 0.0
var _flush := 0.0
var _resting := false
var _idle := 0.0
var _vo: Node
var _lang := ""

func _ready() -> void:
	var th := Theme.new()
	th.default_font = load("res://assets/fonts/SecularOne-Regular.ttf")
	get_window().theme = th
	SETTINGS.apply_audio()
	get_tree().set_quit_on_go_back(false)
	get_tree().set_auto_accept_quit(false)
	_lang = I18N.lang()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_root = Control.new()
	_menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_menu_root)
	BG.build(_menu_root, true, 3, 10, false)
	_build_header(_menu_root)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 170.0
	center.offset_bottom = -90.0
	_menu_root.add_child(center)
	_row = Control.new()
	center.add_child(_row)
	for it in ITEMS:
		if SETTINGS.age_months() >= int(it.get("min", 0)):
			_tiles.append(_make_tile(it))
	_add_gear()
	_add_moon()
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_layout()
	_layout.call_deferred()
	_play_music("menu")
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	_add_polish()
	_add_hello()
	var spl := Control.new()
	spl.set_script(SPLASH)
	spl.done.connect(_after_splash)
	add_child(spl)

func _after_splash() -> void:
	if not SETTINGS.name_asked():
		var np: Control = Control.new()
		np.set_script(NAMEP)
		np.done.connect(func():
			_add_hello()
			_say_start())
		add_child(np)
	else:
		_say_start()

func _say_start() -> void:
	if SETTINGS.explain_on():
		get_tree().create_timer(1.2).timeout.connect(func():
			if is_inside_tree() and not _resting:
				_vo.say("expl_start", ""))

func _add_polish() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 120
	var cr := ColorRect.new()
	cr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nuniform sampler2D scr : hint_screen_texture, filter_linear;\nvoid fragment() {\n\tvec3 c = texture(scr, SCREEN_UV).rgb;\n\tfloat l = dot(c, vec3(0.299, 0.587, 0.114));\n\tc = mix(vec3(l), c, 1.25);\n\tc = (c - 0.5) * 1.07 + 0.5;\n\tCOLOR = vec4(clamp(c * 1.02, 0.0, 1.0), 1.0);\n}\n"
	var mt := ShaderMaterial.new()
	mt.shader = sh
	cr.material = mt
	cl.add_child(cr)
	add_child(cl)

var _hello: Control

func _add_hello() -> void:
	if _hello != null and is_instance_valid(_hello):
		_hello.queue_free()
		_hello = null
	var nm := SETTINGS.child_name()
	if nm == "":
		return
	var pn := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FF9F43")
	sb.set_corner_radius_all(30)
	sb.border_width_bottom = 6
	sb.border_color = Color("#C9741A")
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	pn.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = I18N.t("hello") % nm
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", Color("#FFFFFF"))
	pn.add_child(l)
	pn.mouse_filter = Control.MOUSE_FILTER_STOP
	pn.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			SPEAK.say("שלום " + nm)
			var tw := create_tween()
			tw.tween_property(pn, "scale", Vector2(1.15, 1.15), 0.1)
			tw.tween_property(pn, "scale", Vector2.ONE, 0.15))
	pn.resized.connect(func(): pn.pivot_offset = pn.size / 2.0)
	if I18N.is_ru():
		pn.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		pn.offset_left = 16.0
		pn.offset_top = 16.0
		pn.grow_horizontal = Control.GROW_DIRECTION_END
	else:
		pn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		pn.offset_right = -16.0
		pn.offset_top = 16.0
		pn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_menu_root.add_child(pn)
	var gl := pn.create_tween().set_loops()
	gl.tween_property(pn, "modulate", Color(1.25, 1.2, 1.0), 0.9).set_trans(Tween.TRANS_SINE)
	gl.tween_property(pn, "modulate", Color.WHITE, 0.9).set_trans(Tween.TRANS_SINE)
	_hello = pn

func _input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton or ev is InputEventScreenTouch:
		_idle = 0.0

func _add_moon() -> void:
	var b := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#2A1F66")
	sb.set_corner_radius_all(60)
	sb.set_border_width_all(6)
	sb.border_color = Color("#FFE9A0")
	sb.shadow_color = Color(1, 0.9, 0.5, 0.7)
	sb.shadow_size = 18
	b.add_theme_stylebox_override("panel", sb)
	b.anchor_left = 0.0
	b.anchor_right = 0.0
	b.offset_left = 20.0
	b.offset_top = 20.0
	b.offset_right = 140.0
	b.offset_bottom = 140.0
	var t := TextureRect.new()
	t.texture = load("res://assets/ui/moon.png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.offset_left = 12.0
	t.offset_top = 12.0
	t.offset_right = -12.0
	t.offset_bottom = -12.0
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(t)
	b.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed:
			var n: Control = Control.new()
			n.set_script(NIGHT)
			add_child(n))
	_menu_root.add_child(b)

func _add_gear() -> void:
	var g := UI.make("gear", 78.0, Callable())
	g.anchor_left = 1.0
	g.anchor_right = 1.0
	g.anchor_top = 1.0
	g.anchor_bottom = 1.0
	g.offset_left = -92.0
	g.offset_right = -14.0
	g.offset_top = -92.0
	g.offset_bottom = -14.0
	g.pressed.connect(_open_gate)
	_menu_root.add_child(g)

func _play_music(key: String, force := false) -> void:
	if key == "":
		MusicBus.stop()
	elif force:
		MusicBus.restart()
	else:
		MusicBus.start()

func _open_gate() -> void:
	var gate: Control = Control.new()
	gate.set_script(GATE)
	gate.closed.connect(func():
		gate.queue_free()
		if I18N.lang() != _lang:
			get_tree().reload_current_scene()
		else:
			MusicBus.start())
	add_child(gate)

func _make_tile(it: Dictionary) -> Control:
	var tile := Panel.new()
	var sb := StyleBoxFlat.new()
	var col := Color(it["col"])
	col.a = 0.9
	sb.bg_color = col
	sb.set_corner_radius_all(56)
	sb.border_color = Color(1, 1, 1, 0.95)
	sb.set_border_width_all(8)
	sb.shadow_color = Color(0, 0, 0, 0.22)
	sb.shadow_size = 16
	sb.shadow_offset = Vector2(0, 8)
	tile.add_theme_stylebox_override("panel", sb)
	var tr := TextureRect.new()
	tr.texture = load(it["icon"])
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 22
	tr.offset_top = 16
	tr.offset_right = -22
	tr.offset_bottom = -78
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(tr)
	var nl := FANCY.make(I18N.t(it["key"]), 40 if I18N.t(it["key"]).length() < 10 else 31, tile)
	nl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	nl.offset_top = -82.0
	nl.offset_bottom = -8.0
	nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.gui_input.connect(_on_input.bind(tile, it))
	_row.add_child(tile)
	LIFE.alive(tr, 0.45, 0.0, 2.0)
	var bob := tr.create_tween().set_loops()
	var ph := 1.4 + randf() * 0.8
	tr.resized.connect(func(): tr.pivot_offset = tr.size / 2.0)
	bob.tween_property(tr, "scale", Vector2(1.05, 1.05), ph).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(tr, "scale", Vector2.ONE, ph).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tile

func _layout() -> void:
	var vp := get_viewport_rect().size
	var gap := 24.0
	var n: int = _tiles.size()
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 80.0) / c - gap, (vp.y - 250.0) / r - gap)
		if cand > best_s:
			best_s = cand
			best_c = c
	var s: float = clampf(best_s, 110.0, 600.0)
	var rows := int(ceil(float(n) / best_c))
	_row.custom_minimum_size = Vector2(best_c * s + (best_c - 1) * gap, rows * s + (rows - 1) * gap)
	var width := _row.custom_minimum_size.x
	for i in n:
		var t: Control = _tiles[i]
		var row := i / best_c
		var in_row: int = mini(best_c, n - row * best_c)
		var rw := in_row * s + (in_row - 1) * gap
		t.size = Vector2(s, s)
		t.custom_minimum_size = Vector2(s, s)
		t.position = Vector2((width - rw) / 2.0 + (i % best_c) * (s + gap), row * (s + gap))
		t.pivot_offset = Vector2(s, s) / 2.0

func _on_input(ev: InputEvent, tile: Control, it: Dictionary) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var tw := create_tween()
		tw.tween_property(tile, "scale", Vector2(1.12, 1.12), 0.1)
		tw.tween_property(tile, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): _open(it))

func _launch(node: Control, music_db := -14.0) -> void:
	_play_music("screen")
	MusicBus.set_base(music_db)
	node.back_pressed.connect(func():
		node.queue_free()
		_menu_root.visible = true
		MusicBus.set_base(-14.0)
		_play_music("menu"))
	_menu_root.visible = false
	add_child(node)

func _open(it: Dictionary) -> void:
	var m: String = it["mode"]
	if m == "instruments":
		var ins := Control.new()
		ins.set_script(INSTRUMENTS)
		_launch(ins, -22.0)
	elif m == "songs":
		var sg := Control.new()
		sg.set_script(SONGS)
		_launch(sg)
	elif m == "objects" or m == "food" or m == "mat" or m == "fam":
		var ob := Control.new()
		ob.set_script(OBJECTS)
		ob.catalog = m
		_launch(ob)
	elif m == "balloons":
		var bl := Control.new()
		bl.set_script(BALLOONS)
		_launch(bl)
	elif m == "letters":
		var lr := Control.new()
		lr.set_script(LEARN)
		_launch(lr)
	elif m == "english":
		var en := Control.new()
		en.set_script(LEARN)
		en.forced = "en"
		_launch(en)
	elif m == "clock":
		var ck := Control.new()
		ck.set_script(CLOCK)
		_launch(ck)
	elif m == "think":
		var th := Control.new()
		th.set_script(CHALLENGE)
		_launch(th)
	elif m == "games":
		var gm := Control.new()
		gm.set_script(GAMES)
		_launch(gm)
	elif m == "numbers" or m == "shapes":
		var fl := Control.new()
		fl.set_script(FLOATERS)
		var arr: Array = []
		if m == "numbers":
			for n in range(1, 11):
				arr.append({"tex": "res://assets/numbers/%d.png" % n, "voice": "num_%d" % n, "text": "", "count": n})
			fl.stars = true
			fl.stat_key = "taps"
		else:
			for k in SHAPES:
				arr.append({"tex": "res://assets/shapes/%s.png" % k, "voice": k, "text": I18N.t(k)})
		fl.items = arr
		_launch(fl)
	else:
		var sc: Control = Control.new()
		sc.set_script(SHOWCASE)
		sc.art_dir = "res://assets/art"
		sc.mode = "images"
		sc.level = SETTINGS.get_level()
		var am := Node.new()
		am.name = "AudioManager"
		am.set_script(AUDIO)
		sc.add_child(am)
		_launch(sc)

func _build_header(parent: Control) -> void:
	var t := TextureRect.new()
	t.texture = load("res://assets/ui/title.png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	t.offset_top = 8.0
	t.offset_bottom = 178.0
	t.offset_left = 150.0
	t.offset_right = -230.0
	t.resized.connect(func(): t.pivot_offset = t.size / 2.0)
	LIFE.alive(t, 0.9, 0.03, 3.0)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	cc.offset_top = -78.0
	cc.offset_bottom = -12.0
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pn := PanelContainer.new()
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color("#E0182A")
	psb.border_color = Color("#FF9AA3")
	psb.set_border_width_all(3)
	psb.shadow_color = Color(1, 0.2, 0.25, 0.6)
	psb.shadow_size = 10
	psb.set_corner_radius_all(30)
	psb.content_margin_left = 26
	psb.content_margin_right = 26
	psb.content_margin_top = 6
	psb.content_margin_bottom = 8
	pn.add_theme_stylebox_override("panel", psb)
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cl := Label.new()
	cl.text = "\u00A9  " + I18N.t("credit")
	cl.add_theme_font_size_override("font_size", 28)
	cl.add_theme_color_override("font_color", Color("#FFFFFF"))
	cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pn.add_child(cl)
	LIFE.glint(pn, 0.7, 0.0)
	cc.add_child(pn)
	parent.add_child(cc)

func _process(d: float) -> void:
	if _resting:
		return
	_used += d
	_flush += d
	_idle += d
	if _idle > 20.0:
		_idle = 0.0
		if SETTINGS.explain_on() and SETTINGS.voice_on():
			_vo.say("expl_idle", "")
	if _flush >= 20.0:
		SETTINGS.add_screen_sec(_flush)
		_flush = 0.0
	var lim := SETTINGS.limit_min()
	if lim > 0 and _used >= lim * 60.0:
		_rest()

func _rest() -> void:
	_resting = true
	MusicBus.stop()
	var r: Control = Control.new()
	r.set_script(REST)
	r.resume.connect(func():
		r.queue_free()
		_used = 0.0
		_resting = false
		MusicBus.start())
	add_child(r)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST or what == NOTIFICATION_WM_CLOSE_REQUEST:
		pass
# signed: Claude Sonnet 5.5 30/11/2026
