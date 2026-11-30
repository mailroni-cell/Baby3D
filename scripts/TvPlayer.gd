# TipTop - TvPlayer.gd - signed: Claude Sonnet 5.5 2026-11-30
extends Control

signal closed

var yt := ""
var _screen: Panel
var _tv: Object = null
var _started := false
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 300
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.03, 0.12, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var vp := get_viewport_rect().size
	var sw := minf(vp.x - 150.0, (vp.y - 310.0) * 16.0 / 9.0)
	sw = maxf(sw, 300.0)
	var sh := sw * 9.0 / 16.0
	var bw := sw + 110.0
	var bh := sh + 170.0
	var bx := (vp.x - bw) / 2.0
	var by := (vp.y - bh) / 2.0 + 44.0
	for ax in [-1.0, 1.0]:
		var ant := Line2D.new()
		ant.width = 10.0
		ant.default_color = Color("#B9BEC8")
		ant.add_point(Vector2(vp.x / 2.0, by + 6.0))
		ant.add_point(Vector2(vp.x / 2.0 + ax * bw * 0.16, by - 62.0))
		add_child(ant)
		var tip := Panel.new()
		var tsb := StyleBoxFlat.new()
		tsb.bg_color = Color("#FF5A5A")
		tsb.set_corner_radius_all(14)
		tip.add_theme_stylebox_override("panel", tsb)
		tip.size = Vector2(28, 28)
		tip.position = Vector2(vp.x / 2.0 + ax * bw * 0.16 - 14.0, by - 76.0)
		add_child(tip)
	for fx in [0.2, 0.8]:
		var foot := Panel.new()
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color("#7A4A2A")
		fsb.set_corner_radius_all(14)
		foot.add_theme_stylebox_override("panel", fsb)
		foot.size = Vector2(90, 40)
		foot.position = Vector2(bx + bw * fx - 45.0, by + bh - 14.0)
		add_child(foot)
	var body := Panel.new()
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color("#F4A640")
	bsb.set_corner_radius_all(54)
	bsb.border_color = Color("#FFF1CC")
	bsb.set_border_width_all(10)
	bsb.shadow_color = Color(0, 0, 0, 0.35)
	bsb.shadow_size = 24
	body.add_theme_stylebox_override("panel", bsb)
	body.size = Vector2(bw, bh)
	body.position = Vector2(bx, by)
	add_child(body)
	_screen = Panel.new()
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color("#0B0B14")
	ssb.set_corner_radius_all(22)
	ssb.border_color = Color("#6B3F1D")
	ssb.set_border_width_all(8)
	_screen.add_theme_stylebox_override("panel", ssb)
	_screen.size = Vector2(sw, sh)
	_screen.position = Vector2(bx + 55.0, by + 50.0)
	add_child(_screen)
	var yb := by + 50.0 + sh + 20.0
	for k in 3:
		var slot := ColorRect.new()
		slot.color = Color("#B86A1C")
		slot.size = Vector2(70, 8)
		slot.position = Vector2(bx + 70.0, yb + 14.0 + k * 20.0)
		add_child(slot)
	var kcols := ["#FF6FA5", "#5AD1FF", "#8DE06A"]
	for k in 3:
		var kn := Panel.new()
		var ksb := StyleBoxFlat.new()
		ksb.bg_color = Color(kcols[k])
		ksb.set_corner_radius_all(26)
		ksb.border_color = Color.WHITE
		ksb.set_border_width_all(4)
		kn.add_theme_stylebox_override("panel", ksb)
		kn.size = Vector2(52, 52)
		kn.position = Vector2(bx + bw - 70.0 - 66.0 * (2 - k) - 52.0, yb + 6.0)
		add_child(kn)
	var xb := Button.new()
	xb.text = "X"
	xb.add_theme_font_size_override("font_size", 52)
	xb.add_theme_color_override("font_color", Color.WHITE)
	xb.add_theme_color_override("font_hover_color", Color.WHITE)
	xb.add_theme_color_override("font_pressed_color", Color.WHITE)
	var xsb := StyleBoxFlat.new()
	xsb.bg_color = Color("#E5383B")
	xsb.set_corner_radius_all(48)
	xsb.border_color = Color.WHITE
	xsb.set_border_width_all(6)
	for st in ["normal", "hover", "pressed", "focus"]:
		xb.add_theme_stylebox_override(st, xsb)
	xb.size = Vector2(96, 96)
	xb.position = Vector2(minf(bx + bw - 40.0, vp.x - 106.0), maxf(by - 40.0, 6.0))
	xb.pressed.connect(_close)
	add_child(xb)
	var wait := get_tree().create_timer(0.45)
	wait.timeout.connect(_open_native)

func _open_native() -> void:
	if not is_inside_tree():
		return
	if Engine.has_singleton("TipTopTV"):
		_tv = Engine.get_singleton("TipTopTV")
		var xf := get_viewport().get_screen_transform() * _screen.get_global_transform_with_canvas()
		var p := xf.origin + Vector2(8, 8)
		var s := xf.basis_xform(_screen.size - Vector2(16, 16))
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
