# TipTop - Voice.gd - signed: Claude Sonnet 5.5 2026-11-28
extends Node

const SETTINGS := preload("res://scripts/Settings.gd")

var _p: AudioStreamPlayer
var _s: AudioStreamPlayer
const ALIAS := {"sheep": "sheep_k"}

var _voice := ""

func _ready() -> void:
	_p = AudioStreamPlayer.new()
	add_child(_p)
	_s = AudioStreamPlayer.new()
	_s.volume_db = -8.0
	add_child(_s)
	for lang in ["he", "iw"]:
		var vs: PackedStringArray = DisplayServer.tts_get_voices_for_language(lang)
		if vs.size() > 0:
			_voice = vs[0]
			break

func can_say(key: String) -> bool:
	key = ALIAS.get(key, key)
	return _voice != "" or ResourceLoader.exists("res://assets/voice/%s.mp3" % key)

func say(key: String, text: String) -> void:
	if not SETTINGS.voice_on():
		return
	key = ALIAS.get(key, key)
	var path := "res://assets/voice/%s.mp3" % key
	if ResourceLoader.exists(path):
		_p.stream = load(path)
		_p.play()
		return
	if _voice != "" and text != "":
		DisplayServer.tts_stop()
		DisplayServer.tts_speak(text, _voice, 100, 1.0, 0.85, 0, true)

func sfx(key: String) -> void:
	var path := "res://assets/audio/%s.mp3" % key
	if ResourceLoader.exists(path):
		_s.stream = load(path)
		_s.play()

func stop_all() -> void:
	_p.stop()
	if _voice != "":
		DisplayServer.tts_stop()
