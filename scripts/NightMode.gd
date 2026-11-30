# TipTop - NightMode.gd - signed: Claude Sonnet 5.5 2026-11-30
extends Control

const SETTINGS := preload("res://scripts/Settings.gd")
const SPEAK := preload("res://scripts/Speak.gd")
const SECS := 180.0

signal closed

var _t := 0.0
var _stars: Array = []
var _flies: Array = []
var _p: AudioStreamPlayer
var _moon: TextureRect

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 400
	var bg := ColorRect.new()
	bg.color = Color("#0B1030")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var vp := get_viewport_rect().size
	for i in 40:
		_stars.append([Vector2(randf() * vp.x, randf() * vp.y * 0.8), randf() * TAU, randf_range(2.0, 5.0)])
	for i in 14:
		_flies.append([Vector2(randf() * vp.x, vp.y * randf_range(0.4, 0.95)), randf() * TAU, randf_range(0.5, 1.2)])
	_moon = TextureRect.new()
	_moon.texture = load("res://assets/ui/moon.png")
	_moon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_moon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var d := minf(vp.x, vp.y) * 0.42
	_moon.size = Vector2(d, d)
	_moon.position = Vector2(vp.x / 2.0 - d / 2.0, vp.y * 0.2)
	_moon.pivot_offset = Vector2(d, d) / 2.0
	_moon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_moon)
	var tw := create_tween().set_loops()
	tw.tween_property(_moon, "scale", Vector2(1.05, 1.05), 3.0).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_moon, "scale", Vector2.ONE, 3.0).set_trans(Tween.TRANS_SINE)
	var xb := Button.new()
	xb.text = "X"
	xb.flat = true
	xb.add_theme_font_size_override("font_size", 44)
	xb.add_theme_color_override("font_color", Color(1, 1, 1, 0.5))
	xb.position = Vector2(vp.x - 100.0, 14.0)
	xb.size = Vector2(84, 84)
	xb.pressed.connect(_close)
	add_child(xb)
	MusicBus.stop()
	_p = AudioStreamPlayer.new()
	var tr := ["t03", "t11", "t24", "t23"]
	_p.stream = load("res://assets/music/%s.mp3" % tr[randi() % tr.size()])
	_p.volume_db = -40.0
	add_child(_p)
	_p.play()
	var nm := SETTINGS.child_name()
	get_tree().create_timer(0.8).timeout.connect(func():
		if is_inside_tree():
			SPEAK.say("לילה טוב" + ((" " + nm) if nm != "" else ""), 40, 1.1, 0.7))

func _process(d: float) -> void:
	_t += d
	var k := clampf(_t / 20.0, 0.0, 1.0)
	var out := clampf((SECS - _t) / 25.0, 0.0, 1.0)
	_p.volume_db = lerpf(-40.0, -16.0, k) + linear_to_db(maxf(out, 0.0001)) * 0.6
	if _t >= SECS:
		_close()
		return
	queue_redraw()

func _draw() -> void:
	for s in _stars:
		var a := 0.35 + 0.65 * (0.5 + 0.5 * sin(_t * 1.3 + float(s[1])))
		draw_circle(s[0], float(s[2]), Color(1, 1, 0.85, a))
	for f in _flies:
		var p: Vector2 = f[0] + Vector2(sin(_t * 0.4 * float(f[2]) + float(f[1])) * 90.0, cos(_t * 0.3 * float(f[2]) + float(f[1])) * 50.0)
		var a := 0.4 + 0.6 * (0.5 + 0.5 * sin(_t * 2.0 + float(f[1])))
		draw_circle(p, 12.0, Color(1, 0.95, 0.4, a * 0.2))
		draw_circle(p, 4.0, Color(1, 0.95, 0.5, a))

func _close() -> void:
	DisplayServer.tts_stop()
	closed.emit()
	MusicBus.start()
	queue_free()
