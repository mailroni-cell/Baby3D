# TipTop - Balloons.gd - signed: Claude Sonnet 5.5 2026-11-28 v2
extends Control

const SETTINGS := preload("res://scripts/Settings.gd")
const UI := preload("res://scripts/UiButtons.gd")

signal back_pressed

const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const COLORS := {
	"red": "#F0383C", "blue": "#2F7DE1", "yellow": "#FFD21F", "green": "#3DBE4F",
	"orange": "#FF8A1F", "purple": "#9B5DE5", "pink": "#FF6FB5", "brown": "#8B4A1E",
	"black": "#2A2A30", "white": "#F4F4F8", "turquoise": "#00C9B8", "gray": "#8E94A0",
	"lightblue": "#5CC8FF", "lime": "#A6E022", "maroon": "#6B0F2A",
}
const HEB := {
	"red": "אדום", "blue": "כחול", "yellow": "צהוב", "green": "ירוק",
	"orange": "כתום", "purple": "סגול", "pink": "ורוד", "brown": "חום",
	"black": "שחור", "white": "לבן", "turquoise": "טורקיז", "gray": "אפור",
	"lightblue": "תכלת", "lime": "ליים", "maroon": "בורדו",
}
class Balloon extends Control:
	var tex: Texture2D
	var key := ""
	var speed := 50.0
	var phase := 0.0
	var base_x := 0.0
	var popped := false

	func _draw() -> void:
		if tex:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)

var _balloons: Array = []
var _vo: Node
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color("#5FC4FF"), Color("#BFE9FF"), Color("#F2FBFF")])
	gr.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	gt.gradient = gr
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	var bg := TextureRect.new()
	bg.texture = gt
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_add_clouds()
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	var vp := get_viewport_rect().size
	var w := _bw(vp)
	var n: int = clampi(int(vp.x / (w * 0.8)), 4, 8)
	for i in n:
		_new_balloon(i, n, randf_range(vp.y * 0.0, vp.y * 0.9))
	_add_back_button()

func _bw(vp: Vector2) -> float:
	return clampf(minf(vp.x, vp.y) * 0.34, 160.0, 340.0)

func _new_balloon(slot: int, n: int, y: float) -> void:
	var vp := get_viewport_rect().size
	var w := _bw(vp)
	var b := Balloon.new()
	_recolor(b)
	b.size = Vector2(w, w * float(b.tex.get_height()) / float(b.tex.get_width()))
	b.custom_minimum_size = b.size
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.pivot_offset = Vector2(w * 0.5, b.size.y * 0.36)
	b.speed = randf_range(22.0, 34.0)
	b.phase = randf() * TAU
	var cell := vp.x / n
	b.base_x = clampf(cell * slot + (cell - w) / 2.0 + randf_range(-cell * 0.25, cell * 0.25), 8.0, vp.x - w - 8.0)
	b.position = Vector2(b.base_x, y)
	b.gui_input.connect(_on_balloon_input.bind(b))
	add_child(b)
	_balloons.append(b)

func _recolor(b: Balloon) -> void:
	var keys: Array = COLORS.keys()
	b.key = keys[randi() % keys.size()]
	b.tex = load("res://assets/balloons/balloon_%s.png" % b.key)
	b.queue_redraw()

func _add_clouds() -> void:
	var vp := get_viewport_rect().size
	var sun := TextureRect.new()
	sun.texture = load("res://assets/bg/sun.png")
	sun.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sun.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var sd := minf(vp.x, vp.y) * 0.34
	sun.size = Vector2(sd, sd)
	sun.position = Vector2(vp.x - sd - 30.0, 30.0)
	sun.pivot_offset = Vector2(sd, sd) / 2.0
	sun.mouse_filter = Control.MOUSE_FILTER_STOP
	sun.gui_input.connect(_on_friend.bind(sun, "sun"))
	add_child(sun)
	var st := create_tween().set_loops()
	st.tween_property(sun, "scale", Vector2(1.06, 1.06), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	st.tween_property(sun, "scale", Vector2.ONE, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 8:
		var c := TextureRect.new()
		c.texture = load("res://assets/bg/cloud.png")
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var cw := vp.x * (0.15 + 0.04 * (i % 3))
		c.size = Vector2(cw, cw * 0.56)
		c.position = Vector2(vp.x * (0.02 + 0.13 * i) - 20.0, vp.y * (0.05 + 0.17 * (i % 3)) + randf_range(0, 40))
		c.pivot_offset = c.size / 2.0
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.gui_input.connect(_on_friend.bind(c, "cloud"))
		add_child(c)
		var d := 22.0 + i * 5.0
		var tw := create_tween().set_loops()
		tw.tween_property(c, "position:x", c.position.x + vp.x * 0.12, d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(c, "position:x", c.position.x, d).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_friend(ev: InputEvent, node: Control, kind: String) -> void:
	if not (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT):
		return
	SETTINGS.bump("taps")
	var lp := AudioStreamPlayer.new()
	lp.stream = load("res://assets/sfx/laugh%d.mp3" % randi_range(0, 7))
	lp.volume_db = -4.0
	lp.pitch_scale = randf_range(0.9, 1.25)
	add_child(lp)
	lp.finished.connect(lp.queue_free)
	if SETTINGS.voice_on():
		lp.play()
	var tw := create_tween()
	if kind == "sun":
		for k in 4:
			tw.tween_property(node, "scale", Vector2(0.78, 0.78), 0.1)
			tw.tween_property(node, "scale", Vector2(1.12, 1.12), 0.1)
		tw.tween_property(node, "scale", Vector2.ONE, 0.15)
	else:
		var sgn := 1.0 if randi() % 2 == 0 else -1.0
		for k in 3:
			tw.tween_property(node, "rotation", 0.1 * sgn, 0.07)
			tw.tween_property(node, "scale", Vector2(1.12, 0.88), 0.07)
			tw.tween_property(node, "rotation", -0.1 * sgn, 0.07)
			tw.tween_property(node, "scale", Vector2(0.92, 1.1), 0.07)
		tw.tween_property(node, "rotation", 0.0, 0.08)
		tw.tween_property(node, "scale", Vector2.ONE, 0.12)
	FX.burst(self, node.global_position + node.size / 2.0, Color(["#FFD21F", "#FF6FB5", "#5CC8FF", "#A6E022"].pick_random()), 10)
	var key := "%s_%d" % [kind, randi_range(0, 1)]
	if randi() % 3 == 0:
		key = "fun_%d" % randi_range(0, 1)
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree():
		_vo.say(key, "")

func _process(delta: float) -> void:
	_t += delta
	var vp := get_viewport_rect().size
	for b in _balloons:
		if b.popped:
			continue
		b.position.y -= b.speed * delta
		b.position.x = b.base_x + sin(_t * 0.45 + b.phase) * 14.0
		b.rotation = sin(_t * 0.45 + b.phase) * 0.035
		if b.position.y < -b.size.y:
			_recycle(b, vp)

func _recycle(b: Balloon, vp: Vector2) -> void:
	b.popped = false
	b.scale = Vector2.ONE
	b.modulate.a = 1.0
	b.rotation = 0.0
	b.position.y = vp.y + randf_range(30.0, 160.0)
	_recolor(b)
	var w := b.size.x
	b.size = Vector2(w, w * float(b.tex.get_height()) / float(b.tex.get_width()))
	b.pivot_offset = Vector2(w * 0.5, b.size.y * 0.36)

func _on_balloon_input(ev: InputEvent, b: Balloon) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not b.popped:
		_pop(b)

func _pop(b: Balloon) -> void:
	SETTINGS.bump("pops")
	b.popped = true
	var k: String = b.key
	var centre := b.global_position + Vector2(b.size.x * 0.5, b.size.y * 0.36)
	FX.burst(self, centre, Color(COLORS[k]), 18)
	_vo.sfx("pop")
	get_tree().create_timer(0.3).timeout.connect(func():
		if is_inside_tree():
			_vo.say(k, HEB[k]))
	var tw := create_tween()
	tw.tween_property(b, "scale", Vector2(1.35, 1.35), 0.07)
	tw.parallel().tween_property(b, "modulate:a", 0.0, 0.07)
	tw.tween_callback(func(): _recycle(b, get_viewport_rect().size))

func _add_back_button() -> void:
	UI.home(self, func(): back_pressed.emit())
