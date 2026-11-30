# TipTop - Bg.gd - signed: Claude Sonnet 5.5 2026-11-29
extends RefCounted

const LIFE := preload("res://scripts/Life.gd")
const COUNT := 22
static var _last := -1

static func _tap(ev: InputEvent, n: Control, parent: Control, pitch: float) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	var a := AudioStreamPlayer.new()
	a.stream = load("res://assets/audio/pop.mp3")
	a.pitch_scale = pitch * randf_range(0.92, 1.12)
	a.volume_db = -6.0
	parent.add_child(a)
	a.finished.connect(a.queue_free)
	a.play()
	n.pivot_offset = n.size / 2.0
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(1.25, 0.8), 0.08)
	tw.tween_property(n, "scale", Vector2(0.9, 1.15), 0.08)
	tw.tween_property(n, "scale", Vector2.ONE, 0.1)

static func pick() -> int:
	var i := _last
	var guard := 0
	while i == _last and guard < 20:
		i = 1 + randi() % COUNT
		guard += 1
	_last = i
	return i

static func build(parent: Control, sun_left := false, clouds := 3, sparkles := 9, with_sun := true) -> void:
	var vp := parent.get_viewport_rect().size
	var bg := TextureRect.new()
	bg.texture = load("res://assets/bg/bg_%02d.jpg" % pick())
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
	bg.pivot_offset = vp / 2.0
	bg.resized.connect(func(): bg.pivot_offset = bg.size / 2.0)
	var kb := bg.create_tween().set_loops()
	kb.tween_property(bg, "scale", Vector2(1.07, 1.07), 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	kb.tween_property(bg, "scale", Vector2.ONE, 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if with_sun:
		var sd := clampf(minf(vp.x, vp.y) * 0.13, 70.0, 150.0)
		var sun := TextureRect.new()
		sun.texture = load("res://assets/ui/sun.png")
		sun.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sun.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sun.size = Vector2(sd, sd)
		sun.pivot_offset = Vector2(sd, sd) / 2.0
		sun.position = Vector2(10.0, 10.0)
		sun.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(sun)
		LIFE.glint(sun, 0.5, 0.0)
		var rt := sun.create_tween().set_loops()
		rt.tween_property(sun, "rotation", TAU, 50.0).from(0.0)
		var pt := sun.create_tween().set_loops()
		pt.tween_property(sun, "scale", Vector2(1.1, 1.1), 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		pt.tween_property(sun, "scale", Vector2.ONE, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in clouds:
		var c := TextureRect.new()
		c.texture = load("res://assets/bg/cloud.png")
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var cw := vp.x * (0.18 + 0.04 * (i % 2))
		c.size = Vector2(cw, cw * 0.56)
		c.modulate.a = 0.85
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.gui_input.connect(_tap.bind(c, parent, 0.8 + 0.15 * i))
		var y := vp.y * (0.08 + 0.18 * i)
		c.position = Vector2(-cw, y)
		parent.add_child(c)
		var tw := c.create_tween().set_loops()
		tw.tween_interval(i * 12.0)
		tw.tween_property(c, "position:x", vp.x + 40.0, 80.0 + i * 20.0).from(-cw)
	var pics := ["res://assets/shapes/star.png", "res://assets/shapes/heart.png"]
	for i in sparkles:
		var d := TextureRect.new()
		d.texture = load(pics[i % 2])
		d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var s := randf_range(26.0, 54.0)
		d.size = Vector2(s, s)
		d.pivot_offset = d.size / 2.0
		d.modulate.a = 0.55
		d.mouse_filter = Control.MOUSE_FILTER_STOP
		d.gui_input.connect(_tap.bind(d, parent, 1.2 + 0.12 * (i % 5)))
		d.position = Vector2(randf() * (vp.x - s), vp.y + 40.0)
		parent.add_child(d)
		LIFE.glint(d, 0.6, 0.0)
		var dur := randf_range(14.0, 24.0)
		var tw := d.create_tween().set_loops()
		tw.tween_interval(randf() * dur)
		tw.tween_property(d, "position:y", -80.0, dur).from(vp.y + 40.0)
		var sw := d.create_tween().set_loops()
		sw.tween_property(d, "rotation", 0.4, randf_range(1.5, 2.5)).set_trans(Tween.TRANS_SINE)
		sw.tween_property(d, "rotation", -0.4, randf_range(1.5, 2.5)).set_trans(Tween.TRANS_SINE)
