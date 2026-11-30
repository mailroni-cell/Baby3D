# TipTop - Fancy.gd - signed: Claude Sonnet 5.5 2026-11-29
extends Control

const SH_TEXT := preload("res://assets/shaders/glint_text.gdshader")
const PAL := [Color("#EE3B3B"), Color("#F58A1F"), Color("#FFC31F"), Color("#3DB84B"), Color("#2C9BE8"), Color("#9B55E6")]

var text := "":
	set(v):
		text = v
		_measure()
		queue_redraw()
var font_size := 56
var palette: Array = PAL
var outline := 14
var bounce := true
var glow := true
var _t := 0.0
var _w := 0.0

static func make(t: String, px: int, parent: Node = null, pal: Array = []) -> Control:
	var f := Control.new()
	f.set_script(load("res://scripts/Fancy.gd"))
	f.font_size = px
	if pal.size() > 0:
		f.palette = pal
	f.text = t
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(f)
	return f

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_measure()

func _font() -> Font:
	return get_theme_default_font()

func _measure() -> void:
	var f := _font()
	if f == null:
		return
	var tl := TextLine.new()
	tl.add_string(text, f, font_size)
	_w = tl.get_size().x
	custom_minimum_size = Vector2(_w + outline * 2.0 + 8.0, font_size * 1.35 + outline)

func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	_t += d
	queue_redraw()

func _draw() -> void:
	var f := _font()
	if f == null or text == "":
		return
	var ts := TextServerManager.get_primary_interface()
	var tl := TextLine.new()
	tl.add_string(text, f, font_size)
	var w := tl.get_size().x
	var asc := f.get_ascent(font_size)
	var desc := f.get_descent(font_size)
	var x := (size.x - w) / 2.0
	var base := size.y / 2.0 + (asc - desc) / 2.0
	var ci := 0
	var ci_rid := get_canvas_item()
	for g in ts.shaped_text_get_glyphs(tl.get_rid()):
		var adv: float = g["advance"]
		var is_space: bool = (int(g["flags"]) & TextServer.GRAPHEME_IS_SPACE) != 0
		if not is_space and int(g["index"]) != 0:
			var col: Color = palette[ci % palette.size()]
			var by := base + (sin(_t * 2.6 + ci * 0.8) * 4.0 if bounce else 0.0)
			var pos := Vector2(x + g["offset"].x, by + g["offset"].y)
			var fr: RID = g["font_rid"]
			var fs: int = g["font_size"]
			var idx: int = g["index"]
			ts.font_draw_glyph_outline(fr, ci_rid, fs, outline + 4, pos + Vector2(0, 7), idx, Color(0.25, 0.15, 0.4, 0.28))
			ts.font_draw_glyph_outline(fr, ci_rid, fs, outline, pos, idx, Color("#FBF8FF"))
			ts.font_draw_glyph(fr, ci_rid, fs, pos + Vector2(0, 3.0), idx, col.darkened(0.22))
			ts.font_draw_glyph(fr, ci_rid, fs, pos, idx, col)
			ts.font_draw_glyph(fr, ci_rid, fs, pos + Vector2(-1.5, -2.5), idx, col.lightened(0.55) * Color(1, 1, 1, 0.5))
			ci += 1
		x += adv
