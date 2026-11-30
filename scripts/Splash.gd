# TipTop - Splash.gd - signed: Claude Sonnet 5.5 30/11/2026
extends Control

const FANCY := preload("res://scripts/Fancy.gd")
const I18N := preload("res://scripts/I18N.gd")
const FX := preload("res://scripts/Fx.gd")

signal done

const LET := ["T", "i", "p", "T", "o", "p"]
const COLS := ["#FF6B6B", "#4FA3FF", "#34C759", "#FF9F43", "#B07CFF", "#FF6EA8"]

var _balls: Array = []
var _t := 0.0
var _cam: Camera3D
var _ending := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 200
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := TextureRect.new()
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color("#78CDFF"), Color("#BEF5CD")])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill_from = Vector2(0.3, 0)
	gt.fill_to = Vector2(0.7, 1)
	bg.texture = gt
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	for i in 7:
		var c := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.8)
		sb.set_corner_radius_all(60)
		c.add_theme_stylebox_override("panel", sb)
		c.size = Vector2(160 + (i % 3) * 60, 70 + (i % 2) * 20)
		c.position = Vector2(randf() * 1400.0 - 100.0, 40.0 + randf() * 600.0)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.modulate.a = 0.0
		add_child(c)
		var tw := c.create_tween().set_loops()
		tw.tween_property(c, "position:x", c.position.x + 120.0, 6.0 + randf() * 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(c, "position:x", c.position.x, 6.0 + randf() * 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		create_tween().tween_property(c, "modulate:a", 0.85, 1.0)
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
	_cam.position = Vector3(0, 0.9, 10.0)
	_cam.rotation_degrees = Vector3(-3, 0, 0)
	_cam.fov = 40.0
	sv.add_child(_cam)
	var font: Font = load("res://assets/fonts/SecularOne-Regular.ttf")
	for i in LET.size():
		var root := Node3D.new()
		root.position = Vector3((i - 2.5) * 1.72, 7.0, 0)
		sv.add_child(root)
		var m := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.8
		sp.height = 1.6
		sp.radial_segments = 48
		sp.rings = 24
		m.mesh = sp
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(COLS[i])
		mat.roughness = 0.25
		mat.rim_enabled = true
		mat.rim = 0.5
		mat.clearcoat_enabled = true
		mat.clearcoat = 0.8
		m.material_override = mat
		root.add_child(m)
		var lb := Label3D.new()
		lb.text = LET[i]
		lb.font = font
		lb.font_size = 170
		lb.pixel_size = 0.0062
		lb.outline_size = 18
		lb.outline_modulate = Color(COLS[i]).darkened(0.35)
		lb.modulate = Color(1, 1, 1)
		lb.position = Vector3(0, 0, 0.8)
		lb.double_sided = false
		root.add_child(lb)
		_balls.append(root)
		var tw := root.create_tween()
		tw.tween_interval(0.35 + i * 0.2)
		tw.tween_property(root, "position:y", 0.0, 0.95).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		root.scale = Vector3(1, 1, 1)
	var sub := Label.new()
	sub.text = "טיפ־טופ" if not I18N.is_ru() else "Тип-Топ"
	sub.add_theme_font_size_override("font_size", 64)
	sub.add_theme_color_override("font_color", Color("#FFFFFF"))
	sub.add_theme_color_override("font_outline_color", Color("#3D7AC4"))
	sub.add_theme_constant_override("outline_size", 14)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	sub.grow_horizontal = Control.GROW_DIRECTION_BOTH
	sub.grow_vertical = Control.GROW_DIRECTION_BEGIN
	sub.offset_top = -170.0
	sub.offset_bottom = -170.0
	sub.modulate.a = 0.0
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sub)
	create_tween().tween_property(sub, "modulate:a", 1.0, 0.8).set_delay(1.8)
	var pn := PanelContainer.new()
	var sb2 := StyleBoxFlat.new()
	sb2.bg_color = Color("#FF9F43")
	sb2.set_corner_radius_all(34)
	sb2.border_width_bottom = 7
	sb2.border_color = Color("#C9741A")
	sb2.content_margin_left = 30
	sb2.content_margin_right = 30
	sb2.content_margin_top = 8
	sb2.content_margin_bottom = 12
	pn.add_theme_stylebox_override("panel", sb2)
	var l := Label.new()
	l.text = "נוצר באהבה על ידי רוני ואורלי שניידר" if not I18N.is_ru() else "Создано с любовью: Рони и Орли Шнайдер"
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color("#FFFFFF"))
	pn.add_child(l)
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pn.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	pn.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pn.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pn.offset_top = -60.0
	pn.offset_bottom = -60.0
	pn.modulate.a = 0.0
	add_child(pn)
	create_tween().tween_property(pn, "modulate:a", 1.0, 0.8).set_delay(2.2)
	get_tree().create_timer(4.6).timeout.connect(_finish)
	gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and _t > 0.6:
			_finish())

func _process(d: float) -> void:
	_t += d
	for i in _balls.size():
		var b: Node3D = _balls[i]
		var k := _t - (0.35 + i * 0.2) - 0.95
		if k > 0.0:
			b.position.y = sin(_t * 2.4 + i * 0.9) * 0.14
			b.rotation.y = sin(_t * 1.6 + i) * 0.3
			var s := 1.0 + sin(_t * 3.0 + i) * 0.03
			b.scale = Vector3(s, 2.0 - s, s)
	if _cam != null:
		_cam.position.x = sin(_t * 0.7) * 0.5

func _finish() -> void:
	if _ending:
		return
	_ending = true
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		done.emit()
		queue_free())
