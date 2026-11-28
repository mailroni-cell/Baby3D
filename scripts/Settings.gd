# TipTop - Settings.gd - signed: Claude Sonnet 5.5 2026-11-28
extends RefCounted

const PATH := "user://settings.cfg"

static func get_level() -> int:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return 0
	return clampi(int(cf.get_value("game", "level", 0)), 0, 3)

static func set_level(v: int) -> void:
	var cf := ConfigFile.new()
	cf.load(PATH)
	cf.set_value("game", "level", clampi(v, 0, 3))
	cf.save(PATH)
