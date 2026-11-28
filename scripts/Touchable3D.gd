extends Area3D

@export var sound_key: String = "pop"
@export var hover_amplitude: float = 0.12
@export var hover_speed: float = 2.0

var _base_y: float = 0.0
var _time: float = 0.0
var _tween: Tween

func _ready() -> void:
	_base_y = position.y
	input_event.connect(_on_input_event)

func _process(delta: float) -> void:
	_time += delta * hover_speed
	position.y = _base_y + sin(_time) * hover_amplitude
	rotation.y += delta * 0.4

func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	var is_tap := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		is_tap = true
	elif event is InputEventScreenTouch and event.pressed:
		is_tap = true
	if is_tap:
		_trigger_reaction()

func _trigger_reaction() -> void:
	var audio_mgr := get_node_or_null("/root/MainScene/AudioManager")
	if audio_mgr:
		audio_mgr.play_sound(sound_key)
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_ELASTIC)
	_tween.set_ease(Tween.EASE_OUT)
	scale = Vector3(1.35, 1.35, 1.35)
	_tween.tween_property(self, "scale", Vector3.ONE, 0.55)
