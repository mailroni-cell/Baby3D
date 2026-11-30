# TipTop - Speak.gd - signed: Claude Sonnet 5.5 2026-11-30
extends RefCounted

static func _voice() -> String:
	var vs := DisplayServer.tts_get_voices_for_language("he")
	if vs.is_empty():
		vs = DisplayServer.tts_get_voices_for_language("iw")
	return vs[0] if not vs.is_empty() else ""

static func say(txt: String, vol := 70, pitch := 1.4, rate := 0.85) -> void:
	var v := _voice()
	if v == "":
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(txt, v, vol, pitch, rate)
