# TipTop - Floaters.gd - signed: Claude Sonnet 5.5 2026-11-29
extends Control

const UI := preload("res://scripts/UiButtons.gd")
const LIFE := preload("res://scripts/Life.gd")
const FX := preload("res://scripts/Fx.gd")
const VOICE := preload("res://scripts/Voice.gd")
const SETTINGS := preload("res://scripts/Settings.gd")
const BG := preload("res://scripts/Bg.gd")

signal back_pressed

var items: Array = []
var stat_key := "taps"
var stars := false
var _sprites: Array = []
var _vo: Node
var _t := 0.0
var _field: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	BG.build(self, false, 3, 8)
	_field = Control.new()
	_field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_field)
	_vo = Node.new()
	_vo.set_script(VOICE)
	add_child(_vo)
	var i := 0
	for it in items:
		_make(it, i)
		i += 1
	UI.home(self, func(): back_pressed.emit())
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_layout()
	_layout.call_deferred()

func _make(it: Dictionary, idx: int) -> void:
	var s := TextureRect.new()
	s.texture = load(it["tex"])
	s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	s.set_meta("it", it)
	LIFE.glint(s, 0.55, 0.0)
	s.set_meta("phase", idx * 1.37 + randf() * 2.0)
	s.set_meta("busy", false)
	s.gui_input.connect(_on_input.bind(s))
	_field.add_child(s)
	_sprites.append(s)

func _layout() -> void:
	var vp := get_viewport_rect().size
	var top := 130.0
	var bottom := 30.0
	var n: int = maxi(_sprites.size(), 1)
	var aw := vp.x - 60.0
	var ah := vp.y - top - bottom
	var best_s := 0.0
	var best_c := 1
	for c in range(1, n + 1):
		var r := int(ceil(float(n) / c))
		var cand: float = minf(aw / c, ah / r)
		if cand > best_s:
			best_s = cand
			best_c = c
	var rows := int(ceil(float(n) / best_c))
	var s: float = clampf(best_s * 0.9, 100.0, 420.0)
	var cw := aw / best_c
	var ch := ah / rows
	for i in _sprites.size():
		var sp: TextureRect = _sprites[i]
		var row := i / best_c
		var in_row: int = mini(best_c, _sprites.size() - row * best_c)
		var off := (best_c - in_row) * cw / 2.0
		sp.size = Vector2(s, s)
		sp.pivot_offset = Vector2(s, s) / 2.0
		var base := Vector2(30.0 + off + (i % best_c) * cw + (cw - s) / 2.0, top + row * ch + (ch - s) / 2.0)
		sp.set_meta("base", base)
		sp.position = base

func _process(delta: float) -> void:
	_t += delta
	for sp in _sprites:
		if sp.get_meta("busy") or not sp.has_meta("base"):
			continue
		var ph: float = sp.get_meta("phase")
		var base: Vector2 = sp.get_meta("base")
		var s: float = sp.size.x
		sp.position = base + Vector2(sin(_t * 0.8 + ph) * s * 0.035, cos(_t * 1.1 + ph) * s * 0.05)
		sp.rotation = sin(_t * 0.7 + ph) * 0.06

func _on_input(ev: InputEvent, sp: TextureRect) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_tap(sp)

func _tap(sp: TextureRect) -> void:
	var it: Dictionary = sp.get_meta("it")
	SETTINGS.bump(stat_key)
	_vo.stop_all()
	_vo.say(it["voice"], it.get("text", ""))
	sp.set_meta("busy", true)
	sp.z_index = 5
	var base: Vector2 = sp.get_meta("base")
	var s: float = sp.size.x
	sp.position = base
	var tw := create_tween()
	match randi() % 3:
		0:
			tw.tween_property(sp, "position", base + Vector2(0, -s * 0.22), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(sp, "scale", Vector2(1.15, 1.15), 0.2)
			tw.tween_property(sp, "position", base, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(sp, "scale", Vector2.ONE, 0.45)
		1:
			tw.tween_property(sp, "scale", Vector2(1.2, 1.2), 0.12)
			tw.tween_property(sp, "rotation", TAU, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(sp, "scale", Vector2.ONE, 0.2)
		_:
			tw.tween_property(sp, "scale", Vector2(1.3, 0.8), 0.1)
			tw.tween_property(sp, "scale", Vector2(0.85, 1.25), 0.12)
			tw.tween_property(sp, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		if is_instance_valid(sp):
			sp.rotation = 0.0
			sp.z_index = 0
			sp.set_meta("busy", false))
	var centre := sp.global_position + sp.size / 2.0
	FX.burst(self, centre, Color(["#FF6FB5", "#FFD21F", "#3DBE4F", "#2F7DE1", "#FF8A1F"].pick_random()), 10)
	if stars:
		_star_shower(centre, int(it.get("count", 0)))

func _star_shower(centre: Vector2, n: int) -> void:
	for i in n:
		var st := TextureRect.new()
		st.texture = load("res://assets/shapes/star.png")
		st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.size = Vector2(56, 56)
		st.pivot_offset = Vector2(28, 28)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		st.z_index = 30
		st.position = centre - self.global_position - Vector2(28, 28)
		st.scale = Vector2.ZERO
		add_child(st)
		var a := -PI / 2.0 + (float(i) - (n - 1) / 2.0) * 0.32
		var target := st.position + Vector2.from_angle(a) * 190.0
		var tw := create_tween()
		tw.tween_interval(0.12 * i)
		tw.tween_property(st, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(st, "position", target, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.5)
		tw.tween_property(st, "modulate:a", 0.0, 0.4)
		tw.tween_callback(st.queue_free)
