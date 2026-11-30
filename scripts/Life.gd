# TipTop - Life.gd - signed: Claude Sonnet 5.5 2026-11-29
extends RefCounted

const SH_TEX := preload("res://assets/shaders/glint_tex.gdshader")

static func glint(n: CanvasItem, strength := 0.5, wob := 0.0) -> void:
	n.material = null

static func _pivot(n: Control) -> void:
	n.pivot_offset = n.size / 2.0

static func breathe(n: Control, amp := 0.04, period := 1.8) -> void:
	_pivot(n)
	n.resized.connect(func(): _pivot(n))
	var tw := n.create_tween().set_loops()
	tw.tween_interval(randf() * period)
	tw.tween_property(n, "scale", Vector2(1.0 + amp, 1.0 - amp * 0.7), period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "scale", Vector2(1.0 - amp * 0.6, 1.0 + amp), period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

static func sway(n: Control, deg := 3.0, period := 2.6) -> void:
	_pivot(n)
	var tw := n.create_tween().set_loops()
	tw.tween_interval(randf() * period)
	tw.tween_property(n, "rotation", deg_to_rad(deg), period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "rotation", deg_to_rad(-deg), period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

static func alive(n: Control, g := 0.38, amp := 0.035, deg := 2.5) -> void:
	glint(n, g, 0.0)
	breathe(n, amp, randf_range(1.3, 2.1))
	sway(n, deg, randf_range(2.0, 3.2))

static func float_y(n: Control, px := 10.0, period := 2.2) -> void:
	var y0 := n.position.y
	var tw := n.create_tween().set_loops()
	tw.tween_interval(randf() * period)
	tw.tween_property(n, "position:y", y0 - px, period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "position:y", y0 + px, period).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
