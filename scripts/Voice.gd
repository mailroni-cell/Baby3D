# TipTop - Voice.gd - signed: Claude Sonnet 5.5 2026-11-29
extends Node

const SETTINGS := preload("res://scripts/Settings.gd")
const I18N := preload("res://scripts/I18N.gd")

var _last_key := ""
var _last_ms := 0
var _p: AudioStreamPlayer
var _s: AudioStreamPlayer
const ALIAS := {"sheep": "sheep_k"}

func _ready() -> void:
	_p = AudioStreamPlayer.new()
	add_child(_p)
	_s = AudioStreamPlayer.new()
	_s.volume_db = -8.0
	add_child(_s)

func can_say(key: String) -> bool:
	key = ALIAS.get(key, key)
	return ResourceLoader.exists(I18N.voice_path(key))

func say(key: String, _text: String = "") -> float:
	if not SETTINGS.voice_on():
		return 0.0
	if not I18N.is_ru():
		key = ALIAS.get(key, key)
	var now := Time.get_ticks_msec()
	if key == _last_key and now - _last_ms < 900:
		return 0.0
	_last_key = key
	_last_ms = now
	var path := I18N.voice_path(key)
	if ResourceLoader.exists(path):
		var st: AudioStream = load(path)
		_p.stop()
		_p.stream = st
		_p.volume_db = linear_to_db(maxf(SETTINGS.voice_vol(), 0.0001))
		_p.play()
		MusicBus.duck(st.get_length())
		return st.get_length()
	return 0.0

func sfx(key: String) -> void:
	var path := "res://assets/audio/%s.mp3" % key
	if ResourceLoader.exists(path):
		var st: AudioStream = load(path)
		_s.stream = st
		_s.volume_db = -8.0 + linear_to_db(maxf(SETTINGS.voice_vol(), 0.0001))
		_s.play()
		MusicBus.duck(st.get_length())

func stop_all() -> void:
	_p.stop()
