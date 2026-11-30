# TipTop - TvPlayer.gd - signed: Claude Sonnet 5.5 2026-11-30
extends Control

signal closed

var yt := ""
var _screen: Panel
var _tv: Object = null
var _started := false
var _t := 0.0

func _box(col: Color, rad: int, bw: int, bcol: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(rad)
	sb.border_color = bcol
	sb.set_border_width_all(bw)
	return sb

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 300
	var vp := get_viewport_rect().size
	var dim := ColorRect.new()
	dim.color = Color("#2A1A0A")
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var m := 10.0
	var body := Panel.new()
	var bsb := _box(Color("#F4A640"), 46, 8, Color("#FFF1CC"))
	body.add_theme_stylebox_override("panel", bsb)
	body.position = Vector2(m, m)
	body.size = vp - Vector2(m, m) * 2.0
	add_child(body)
	var side := 150.0
	var pad := 30.0
	_screen = Panel.new()
	_screen.add_theme_stylebox_override("panel", _box(Color.BLACK, 26, 7, Color("#6B3F1D")))
	_screen.position = Vector2(m + pad, m + pad)
	_screen.size = Vector2(vp.x - m * 2.0 - pad * 2.0 - side, vp.y - m * 2.0 - pad * 2.0)
	add_child(_screen)
	var cx := vp.x - m - side / 2.0 - pad / 2.0 + 2.0
	var xb := Button.new()
	xb.text = "X"
	xb.add_theme_font_size_override("font_size", 56)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		xb.add_theme_color_override(c, Color.WHITE)
	var xsb := _box(Color("#E5383B"), 52, 6, Color.WHITE)
	for st in ["normal", "hover", "pressed", "focus"]:
		xb.add_theme_stylebox_override(st, xsb)
	xb.size = Vector2(104, 104)
	xb.position = Vector2(cx - 52.0, m + pad)
	xb.pressed.connect(_close)
	add_child(xb)
	var kcols := ["#FF6FA5", "#5AD1FF", "#8DE06A"]
	for k in 3:
		var kn := Panel.new()
		kn.add_theme_stylebox_override("panel", _box(Color(kcols[k]), 30, 4, Color.WHITE))
		kn.size = Vector2(60, 60)
		kn.position = Vector2(cx - 30.0, vp.y * 0.42 + k * 80.0)
		add_child(kn)
	for k in 4:
		var slot := ColorRect.new()
		slot.color = Color("#B86A1C")
		slot.size = Vector2(76, 8)
		slot.position = Vector2(cx - 38.0, vp.y - m - pad - 80.0 + k * 18.0)
		add_child(slot)
	var wait := get_tree().create_timer(0.45)
	wait.timeout.connect(_open_native)

func _open_native() -> void:
	if not is_inside_tree():
		return
	if Engine.has_singleton("TipTopTV"):
		_tv = Engine.get_singleton("TipTopTV")
		var xf := get_viewport().get_screen_transform() * _screen.get_global_transform_with_canvas()
		var p := xf.origin + xf.basis_xform(Vector2(7, 7))
		var s := xf.basis_xform(_screen.size - Vector2(14, 14))
		_tv.call("open", yt, int(p.x), int(p.y), int(s.x), int(s.y))
		_started = true
	elif OS.get_name() == "Android":
		OS.shell_open("https://www.youtube.com/watch?v=" + yt)
		_close()

func _process(d: float) -> void:
	if not _started:
		return
	_t += d
	if _t > 1.2 and _tv != null and not bool(_tv.call("isOpen")):
		_close()

func _close() -> void:
	if _tv != null:
		_tv.call("close")
		_tv = null
	_started = false
	closed.emit()
	queue_free()
