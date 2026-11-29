# TipTop - Fx.gd - signed: Claude Sonnet 5.5 2026-11-28
extends RefCounted

static func burst(parent: Control, c: Vector2, col: Color, count: int = 14) -> void:
	for i in count:
		var d := Panel.new()
		var sb := StyleBoxFlat.new()
		var cc: Color = col
		if i % 3 == 1:
			cc = col.lightened(0.45)
		elif i % 3 == 2:
			cc = Color("#FFF3B0")
		sb.bg_color = cc
		sb.set_corner_radius_all(100)
		d.add_theme_stylebox_override("panel", sb)
		var s := randf_range(16.0, 32.0)
		d.size = Vector2(s, s)
		d.pivot_offset = d.size / 2.0
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		d.position = c - parent.global_position - d.size / 2.0
		d.z_index = 50
		parent.add_child(d)
		var a := TAU * i / count + randf() * 0.4
		var target: Vector2 = d.position + Vector2.from_angle(a) * randf_range(110.0, 240.0)
		var tw := parent.create_tween()
		tw.set_parallel(true)
		tw.tween_property(d, "position", target, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(d, "modulate:a", 0.0, 0.7)
		tw.tween_property(d, "scale", Vector2(0.2, 0.2), 0.7)
		tw.chain().tween_callback(d.queue_free)
