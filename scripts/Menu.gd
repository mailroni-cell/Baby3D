# TipTop - Menu.gd - signed: Claude Sonnet 5.5 2026-11-28 v2
extends Control

const SHOWCASE := preload("res://scripts/ArtShowcase.gd")
const AUDIO := preload("res://scripts/AudioManager.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const GATE := preload("res://scripts/ParentGate.gd")
const UI := preload("res://scripts/UiButtons.gd")
const BALLOONS := preload("res://scripts/Balloons.gd")
const MUSICLIST := preload("res://scripts/MusicList.gd")
const INSTRUMENTS := preload("res://scripts/Instruments.gd")
const ITEMS := [
	{"key": "animals", "dir": "res://assets/art", "mode": "images", "icon": "res://assets/art/lion.png", "col": "#FFC48F"},
	{"key": "shapes", "dir": "res://assets/shapes", "mode": "images", "icon": "res://assets/shapes/star.png", "col": "#A8DBFF"},
	{"key": "balloons", "dir": "", "mode": "balloons", "icon": "res://assets/balloons/balloon_red.png", "col": "#9ADCFF"},
	{"key": "instruments", "dir": "", "mode": "instruments", "icon": "res://assets/instruments/xylophone.png", "col": "#FFE57A"},
]

var _row: Control
var _menu_root: Control
var _tiles: Array = []
var _hold: Timer
var _music: AudioStreamPlayer
var _cur_music := ""

func _ready() -> void:
	SETTINGS.apply_audio()
	_music = AudioStreamPlayer.new()
	_music.volume_db = -12.0
	add_child(_music)
	_music.finished.connect(_on_music_end)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_root = Control.new()
	_menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_menu_root)
	var bg := ColorRect.new()
	bg.color = Color("#FFF8E7")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_root.add_child(center)
	_row = Control.new()
	center.add_child(_row)
	for it in ITEMS:
		_tiles.append(_make_tile(it))
	_add_gear()
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_layout()
	_layout.call_deferred()
	_play_music("menu")

func _add_gear() -> void:
	var g := UI.make("gear", 96.0, Callable())
	g.anchor_left = 1.0
	g.anchor_right = 1.0
	g.offset_left = -112.0
	g.offset_right = -16.0
	g.offset_top = 16.0
	g.offset_bottom = 112.0
	_hold = Timer.new()
	_hold.one_shot = true
	_hold.wait_time = 1.2
	_hold.timeout.connect(_open_gate)
	add_child(_hold)
	g.button_down.connect(_hold.start)
	g.button_up.connect(_hold.stop)
	_menu_root.add_child(g)

func _play_music(key: String, force := false) -> void:
	if key == "" or not SETTINGS.music_on():
		_music.stop()
		_cur_music = ""
		return
	if _music.playing and not force:
		return
	_cur_music = key
	var tracks: Array = MUSICLIST.TRACKS
	var sel := str(SETTINGS.get_v("audio", "track", "random"))
	var id := ""
	if sel == "random":
		id = tracks[randi() % tracks.size()][0]
	else:
		id = sel
	var path := "res://assets/music/%s.mp3" % id
	if not ResourceLoader.exists(path):
		return
	var st: AudioStreamMP3 = load(path)
	st.loop = false
	_music.stream = st
	_music.play()

func _on_music_end() -> void:
	if _cur_music != "":
		_play_music(_cur_music, true)

func _open_gate() -> void:
	var gate: Control = Control.new()
	gate.set_script(GATE)
	gate.closed.connect(func():
		gate.queue_free()
		_play_music("menu", true))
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
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.offset_left = 20
		tr.offset_top = 20
		tr.offset_right = -20
		tr.offset_bottom = -20
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(tr)
	elif it["mode"] == "balloons":
		var bc := ["#F0383C", "#FFD21F", "#2F7DE1"]
		for i in range(3):
			var d := Panel.new()
			var s2 := StyleBoxFlat.new()
			s2.bg_color = Color(bc[i])
			s2.set_corner_radius_all(300)
			d.add_theme_stylebox_override("panel", s2)
			d.anchor_left = 0.08 + 0.28 * i
			d.anchor_top = 0.14 + 0.16 * (i % 2)
			d.anchor_right = d.anchor_left + 0.36
			d.anchor_bottom = d.anchor_top + 0.5
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tile.add_child(d)
	else:
		var cols := ["#FF1F3D", "#1565FF", "#FFE000", "#18D32B"]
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
	var gap := 36.0
	var n: int = _tiles.size()
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = min((vp.x - 80.0) / c - gap, (vp.y - 100.0) / r - gap)
		if cand > best_s:
			best_s = cand
			best_c = c
	var s: float = clampf(best_s, 120.0, 420.0)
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

func _open(it: Dictionary) -> void:
	_play_music(it["key"] if it["key"] != "instruments" else "")
	if it["mode"] == "instruments":
		var ins: Control = Control.new()
		ins.set_script(INSTRUMENTS)
		ins.back_pressed.connect(func():
			ins.queue_free()
			_menu_root.visible = true
			_play_music("menu"))
		_menu_root.visible = false
		add_child(ins)
		return
	if it["mode"] == "balloons":
		var bl: Control = Control.new()
		bl.set_script(BALLOONS)
		bl.back_pressed.connect(func():
			bl.queue_free()
			_menu_root.visible = true
			_play_music("menu"))
		_menu_root.visible = false
		add_child(bl)
		return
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
		_menu_root.visible = true
		_play_music("menu"))
	_menu_root.visible = false
	add_child(sc)
