# Signed: Claude Sonnet 5.5, 28/11/2026
extends Node3D

var _models: Array[String] = []
var _idx: int = 0
var _holder: Node3D
var _drag_start: Vector2 = Vector2.ZERO

func _ready() -> void:
	_holder = Node3D.new()
	add_child(_holder)
	var d: DirAccess = DirAccess.open("res://assets/models")
	if d != null:
		d.list_dir_begin()
		var fn: String = d.get_next()
		while fn != "":
			if not d.current_is_dir() and fn.get_extension().to_lower() in ["glb", "fbx"]:
				_models.append("res://assets/models/" + fn)
			fn = d.get_next()
		d.list_dir_end()
	_models.sort()
	if _models.size() > 0:
		_show_current()

func _process(delta: float) -> void:
	if _holder != null:
		_holder.rotate_y(delta * 0.7)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_start = event.position
		else:
			if event.position.distance_to(_drag_start) > 45.0:
				_next_model()
			else:
				_trigger_sound()
	elif event is InputEventScreenTouch:
		if event.pressed:
			_drag_start = event.position
		else:
			if event.position.distance_to(_drag_start) > 45.0:
				_next_model()
			else:
				_trigger_sound()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_RIGHT, KEY_ENTER]:
			_next_model()
		elif event.keycode == KEY_LEFT:
			_prev_model()

func _next_model() -> void:
	if _models.is_empty():
		return
	_idx = (_idx + 1) % _models.size()
	_show_current()

func _prev_model() -> void:
	if _models.is_empty():
		return
	_idx = (_idx - 1 + _models.size()) % _models.size()
	_show_current()

func _show_current() -> void:
	for c in _holder.get_children():
		c.queue_free()
	var path: String = _models[_idx]
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		push_warning("ModelShowcase: failed to load " + path)
		return
	var inst: Node3D = scene.instantiate() as Node3D
	if inst == null:
		push_warning("ModelShowcase: root is not Node3D " + path)
		return
	_holder.add_child(inst)
	if path.get_extension().to_lower() == "fbx":
		_colorize(inst, path.get_file().get_basename().to_lower())
	_normalize_scale(inst)
	_trigger_sound()

const BODY := {
	"cat": "#F7A04B", "dog": "#D9954F", "cow": "#FFFFFF", "pig": "#FF9FB8", "sheep": "#FFF6E6",
	"horse": "#B5703A", "llama": "#E8C48A", "zebra": "#FFFFFF", "wolf": "#8FA3B8", "fox": "#FF7A2F",
	"whale": "#4DB6F0", "fish": "#FFA63D", "piranha": "#FF6B4A", "eagle": "#9A6A3A", "bird": "#4FB3FF",
	"chick": "#FFD84D", "pug": "#E7C08E"
}
const BY_NAME := {
	"pink": "#FF8FB1", "white": "#FFFFFF", "black": "#2E2A38", "brown": "#8B5A2B", "tan": "#F0CE98",
	"cream": "#FFF1CF", "beige": "#F0CE98", "orange": "#FF8A2B", "red": "#F0443C", "yellow": "#FFD84D",
	"green": "#5CC864", "blue": "#4DB6F0", "dark": "#3B2F4A", "light": "#FFF1CF"
}

func _colorize(root: Node3D, key: String) -> void:
	if not BODY.has(key):
		return
	var body := Color(BODY[key])
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src: Material = mi.get_active_material(i)
			var mname: String = ""
			if src != null:
				mname = src.resource_name.to_lower()
			var col: Color = body
			for k in BY_NAME.keys():
				if mname.contains(k):
					col = Color(BY_NAME[k])
					break
			var m := StandardMaterial3D.new()
			m.albedo_color = col
			m.roughness = 0.45
			m.clearcoat_enabled = true
			m.clearcoat = 0.4
			mi.set_surface_override_material(i, m)

func _normalize_scale(root: Node3D) -> void:
	root.scale = Vector3.ONE
	root.position = Vector3.ZERO
	var inv: Transform3D = root.global_transform.affine_inverse()
	var result := AABB()
	var first := true
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		var a: AABB = (inv * mi.global_transform) * mi.get_aabb()
		if first:
			result = a
			first = false
		else:
			result = result.merge(a)
	if first:
		return
	var max_dim: float = max(result.size.x, result.size.y, result.size.z)
	if max_dim > 0.0001:
		var s: float = 2.2 / max_dim
		root.scale = Vector3.ONE * s
		root.position = -result.get_center() * s

func _bounce() -> void:
	if _holder == null:
		return
	var t := create_tween()
	t.set_trans(Tween.TRANS_ELASTIC)
	t.set_ease(Tween.EASE_OUT)
	_holder.scale = Vector3.ONE * 1.3
	t.tween_property(_holder, "scale", Vector3.ONE, 0.6)

func _trigger_sound() -> void:
	if _models.is_empty():
		return
	_bounce()
	var base: String = _models[_idx].get_file().get_basename()
	var audio := get_node_or_null("../AudioManager")
	if audio:
		audio.play_sound(base)
