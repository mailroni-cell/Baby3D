# TipTop - Settings.gd - signed: Claude Sonnet 5.5 2026-11-28
extends RefCounted

const PATH := "user://settings.cfg"

static func _cf() -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(PATH)
	return cf

static func get_v(sec: String, key: String, def: Variant) -> Variant:
	return _cf().get_value(sec, key, def)

static func set_v(sec: String, key: String, v: Variant) -> void:
	var cf := _cf()
	cf.set_value(sec, key, v)
	cf.save(PATH)

static func get_level() -> int:
	return clampi(int(get_v("game", "level", 0)), 0, 3)

static func set_level(v: int) -> void:
	set_v("game", "level", clampi(v, 0, 3))

static func volume() -> float:
	return clampf(float(get_v("audio", "volume", 1.0)), 0.0, 1.0)

static func music_on() -> bool:
	return bool(get_v("audio", "music", true))

static func voice_on() -> bool:
	return bool(get_v("audio", "voice", true))

static func apply_audio() -> void:
	var v := volume()
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(0, v <= 0.001)

static func bump(key: String) -> void:
	set_v("stats", key, int(get_v("stats", key, 0)) + 1)

static func stat(key: String) -> int:
	return int(get_v("stats", key, 0))
