# TipTop - Settings.gd - signed: Claude Sonnet 5.5 30/11/2026 v2 (per-child stats)
extends RefCounted

const PATH := "user://settings.cfg"

static func _cf() -> ConfigFile:
	var cf := ConfigFile.new()
	cf.load(PATH)
	return cf

static func _s(sec: String) -> String:
	var n := str(get_v("child", "name", "")).strip_edges()
	return sec if n == "" else sec + "@" + n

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

static func music_vol() -> float:
	return clampf(float(get_v("audio", "music_vol", 0.7)), 0.0, 1.0)

static func voice_vol() -> float:
	return clampf(float(get_v("audio", "voice_vol", 1.0)), 0.0, 1.0)

static func apply_audio() -> void:
	var v := volume()
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(0, v <= 0.001)

static func age_months() -> int:
	return clampi(int(get_v("child", "months", 18)), 6, 72)

static func age_bucket() -> String:
	var m := age_months()
	if m < 12:
		return "a0"
	if m < 24:
		return "a1"
	if m < 36:
		return "a2"
	return "a3"

static func today() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d%02d%02d" % [d["year"], d["month"], d["day"]]

static func bump(key: String) -> void:
	var cf := _cf()
	cf.set_value(_s("stats"), key, int(cf.get_value(_s("stats"), key, 0)) + 1)
	var bk := "%s_%s" % [age_bucket(), key]
	cf.set_value(_s("stats"), bk, int(cf.get_value(_s("stats"), bk, 0)) + 1)
	var dk := "d%s" % today()
	cf.set_value(_s("daily"), dk, int(cf.get_value(_s("daily"), dk, 0)) + 1)
	var hk := "h%02d" % Time.get_datetime_dict_from_system()["hour"]
	cf.set_value(_s("hourly"), hk, int(cf.get_value(_s("hourly"), hk, 0)) + 1)
	cf.save(PATH)

static func week_total() -> int:
	var cf := _cf()
	var t := 0
	var now := int(Time.get_unix_time_from_system())
	for i in 7:
		var d := Time.get_date_dict_from_unix_time(now - i * 86400)
		t += int(cf.get_value(_s("daily"), "d%04d%02d%02d" % [d["year"], d["month"], d["day"]], 0))
	return t

static func today_total() -> int:
	return int(get_v(_s("daily"), "d%s" % today(), 0))

static func bucket_stat(b: String, key: String) -> int:
	return int(get_v(_s("stats"), "%s_%s" % [b, key], 0))

static func limit_min() -> int:
	return int(get_v("child", "limit", 0))

static func add_screen_sec(sec: float) -> void:
	var dk := "t%s" % today()
	set_v(_s("daily"), dk, float(get_v(_s("daily"), dk, 0.0)) + sec)

static func stat(key: String) -> int:
	return int(get_v(_s("stats"), key, 0))

static func day_count(ago: int) -> int:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - ago * 86400)
	return int(get_v(_s("daily"), "d%04d%02d%02d" % [d["year"], d["month"], d["day"]], 0))

static func day_label(ago: int) -> String:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - ago * 86400)
	return "%02d/%02d" % [d["day"], d["month"]]

static func day_minutes(ago: int) -> int:
	var d := Time.get_date_dict_from_unix_time(int(Time.get_unix_time_from_system()) - ago * 86400)
	return int(float(get_v(_s("daily"), "t%04d%02d%02d" % [d["year"], d["month"], d["day"]], 0.0)) / 60.0)

static func hour_count(h: int) -> int:
	return int(get_v(_s("hourly"), "h%02d" % h, 0))

static func reset_stats() -> void:
	var cf := _cf()
	for sec in ["stats", "daily", "hourly"]:
		if cf.has_section(_s(sec)):
			cf.erase_section(_s(sec))
	cf.save(PATH)

static func child_name() -> String:
	return str(get_v("child", "name", ""))

static func set_child_name(n: String) -> void:
	set_v("child", "name", n.strip_edges())

static func name_asked() -> bool:
	return bool(get_v("child", "asked", false))

static func set_name_asked() -> void:
	set_v("child", "asked", true)

static func explain_on() -> bool:
	return bool(get_v("audio", "explain", true))

static func export_stats() -> String:
	var L: PackedStringArray = []
	L.append("TipTop stats %s" % today())
	L.append("name: %s" % child_name())
	L.append("child: stats are kept separately per child name")
	L.append("age_months: %d" % age_months())
	for k in ["taps", "pops", "correct", "plays"]:
		L.append("%s: %d" % [k, stat(k)])
	for i in 7:
		L.append("%s: %d actions, %d min" % [day_label(i), day_count(i), day_minutes(i)])
	for i in 4:
		L.append("age a%d: taps %d, correct %d" % [i, bucket_stat("a%d" % i, "taps"), bucket_stat("a%d" % i, "correct")])
	var txt := "\n".join(L)
	DisplayServer.clipboard_set(txt)
	var path := "user://tiptop_stats.txt"
	var dl := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	var f := FileAccess.open(dl.path_join("tiptop_stats.txt") if dl != "" else path, FileAccess.WRITE)
	if f == null:
		f = FileAccess.open(path, FileAccess.WRITE)
	var ok := f != null
	if ok:
		f.store_string(txt)
		f.close()
	return "s_saved_ok" if ok else "s_saved_clip"
