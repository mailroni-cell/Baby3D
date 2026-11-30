# TipTop - ClockFace.gd - signed: Claude Sonnet 5.5 30/11/2026
extends Control

var hour := 3
var minute := 0

func _draw() -> void:
	var c := size / 2.0
	var R := minf(size.x, size.y) / 2.0 - 8.0
	draw_circle(c + Vector2(0, 8), R, Color(0, 0, 0, 0.2))
	draw_circle(c, R, Color("#E65A3C"))
	draw_circle(c, R * 0.9, Color("#FFFAF0"))
	var f := ThemeDB.fallback_font
	for k in 12:
		var a := k * PI / 6.0
		var d := Vector2(sin(a), -cos(a))
		if k % 3 == 0 or true:
			var n := 12 if k == 0 else k
			var s := int(R * 0.22)
			var txt := str(n)
			var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, s)
			draw_string(f, c + d * R * 0.72 - Vector2(w.x / 2.0, -s * 0.35), txt, HORIZONTAL_ALIGNMENT_CENTER, -1, s, Color("#3C3250"))
		draw_circle(c + d * R * 0.86, R * 0.015 + 2.0, Color("#9C90B0"))
	var ma := minute * PI / 30.0
	var ha := (hour % 12 + minute / 60.0) * PI / 6.0
	draw_line(c, c + Vector2(sin(ha), -cos(ha)) * R * 0.46, Color("#3C3250"), R * 0.09, true)
	draw_line(c, c + Vector2(sin(ma), -cos(ma)) * R * 0.7, Color("#4FA3FF"), R * 0.06, true)
	draw_circle(c, R * 0.07, Color("#FFBE3C"))
