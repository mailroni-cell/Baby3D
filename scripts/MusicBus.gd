# TipTop - MusicBus.gd (autoload) - signed: Claude Sonnet 5.5 2026-11-29
extends Node

const SETTINGS := preload("res://scripts/Settings.gd")
const LIST := preload("res://scripts/MusicList.gd")
const MAX_SEC := 120.0

var base_db := -14.0
var duck_db := -60.0
var _p: AudioStreamPlayer
var _duck_until := 0.0
var _last := ""
var _elapsed := 0.0
var _cur_db := -14.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.get_name() == "Android":
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
	_p = AudioStreamPlayer.new()
	_p.volume_db = base_db
	add_child(_p)
	_p.finished.connect(_next)

func start() -> void:
	if not SETTINGS.music_on():
		_p.stop()
		return
	if not _p.playing:
		_next()

func stop() -> void:
	_p.stop()

func set_base(db: float) -> void:
	base_db = db

func duck(sec: float) -> void:
	var until := Time.get_ticks_msec() / 1000.0 + sec + 0.45
	_duck_until = maxf(_duck_until, until)

func restart() -> void:
	_p.stop()
	start()

func _next() -> void:
	if not SETTINGS.music_on():
		return
	var tracks: Array = LIST.TRACKS
	var sel := str(SETTINGS.get_v("audio", "track", "random"))
	var id := sel
	if sel == "random":
		id = _last
		var guard := 0
		while id == _last and guard < 20:
			id = tracks[randi() % tracks.size()][0]
			guard += 1
	var path := "res://assets/music/%s.mp3" % id
	if not ResourceLoader.exists(path):
		return
	var st: AudioStreamMP3 = load(path)
	st.loop = false
	_last = id
	_elapsed = 0.0
	_p.stream = st
	_p.play()

func _process(d: float) -> void:
	if not _p.playing:
		return
	_elapsed += d
	if _elapsed > MAX_SEC and str(SETTINGS.get_v("audio", "track", "random")) == "random":
		_next()
	var now := Time.get_ticks_msec() / 1000.0
	var normal := base_db + linear_to_db(maxf(SETTINGS.music_vol(), 0.0001))
	var target := normal - 13.0 if now < _duck_until else normal
	var rate := 500.0 if target < _cur_db else 55.0
	_cur_db = move_toward(_cur_db, target, rate * d)
	_p.volume_db = _cur_db
