# signed: Claude Sonnet 5.5 2026-11-29
extends Node

var _player: AudioStreamPlayer
var _timer: Timer
var _streams: Dictionary = {}
var _car_toggle: bool = false

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	add_child(_player)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = 2.5
	_timer.timeout.connect(_player.stop)
	add_child(_timer)
	var d: DirAccess = DirAccess.open("res://assets/audio")
	if d == null:
		return
	d.list_dir_begin()
	var raw: String = d.get_next()
	while raw != "":
		var fn: String = raw.trim_suffix(".import")
		if not d.current_is_dir() and fn.get_extension().to_lower() in ["mp3", "wav", "ogg"]:
			var st: AudioStream = load("res://assets/audio/" + fn) as AudioStream
			if st != null:
				if st is AudioStreamMP3:
					st.loop = false
				elif st is AudioStreamOggVorbis:
					st.loop = false
				_streams[fn.get_basename().to_lower()] = st
		raw = d.get_next()
	d.list_dir_end()

func play_sound(model_name: String) -> void:
	var k: String = model_name.to_lower()
	var chosen: AudioStream = null
	if k.contains("car"):
		_car_toggle = not _car_toggle
		if _car_toggle and _streams.has("car_horn"):
			chosen = _streams["car_horn"]
		elif _streams.has("car_start"):
			chosen = _streams["car_start"]
		elif _streams.has("car_horn"):
			chosen = _streams["car_horn"]
	else:
		for key in _streams.keys():
			if k.contains(key) or key.contains(k):
				chosen = _streams[key]
				break
	if chosen != null:
		_timer.stop()
		_player.stop()
		_player.stream = chosen
		_player.play()
		_timer.start()

func stop_sound() -> void:
	_timer.stop()
	_player.stop()
