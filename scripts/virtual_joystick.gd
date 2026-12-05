extends Control
## Multi-touch analog joystick. Uses a dedicated touch index; never steals other fingers.
@export var base_radius: float = 86.0
@export var knob_radius: float = 35.0
@export var dead_zone: float = 0.13

var touch_index: int = -1
var vector: Vector2 = Vector2.ZERO
var enabled: bool = false
var pressed_actions: Array[String] = []

func _ready() -> void:
	size = Vector2(206.0, 206.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = OS.has_feature("mobile")
	set_process_input(true)
	set_process(true)

func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled:
		_clear()

func _input(event: InputEvent) -> void:
	if not enabled or not visible:
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		var local_at: Vector2 = get_global_transform_with_canvas().affine_inverse() * touch.position
		if touch.pressed and touch_index < 0 and Rect2(Vector2.ZERO, size).has_point(local_at):
			touch_index = touch.index
			_update_vector(local_at)
		elif not touch.pressed and touch.index == touch_index:
			_clear()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if drag.index == touch_index:
			var local_at: Vector2 = get_global_transform_with_canvas().affine_inverse() * drag.position
			_update_vector(local_at)

func _update_vector(local_at: Vector2) -> void:
	var offset: Vector2 = (local_at - size * 0.5) / base_radius
	vector = offset.limit_length(1.0)
	if vector.length() < dead_zone:
		vector = Vector2.ZERO
	queue_redraw()

func _clear() -> void:
	touch_index = -1
	vector = Vector2.ZERO
	for key in pressed_actions:
		Input.action_release(key)
	pressed_actions.clear()
	queue_redraw()

func _process(_delta: float) -> void:
	if not enabled or not visible:
		return
	var wanted: Dictionary = {}
	if absf(vector.x) >= dead_zone:
		wanted["move_right" if vector.x > 0.0 else "move_left"] = absf(vector.x)
	if absf(vector.y) >= dead_zone:
		wanted["move_down" if vector.y > 0.0 else "move_up"] = absf(vector.y)
	for key in pressed_actions:
		if not wanted.has(key):
			Input.action_release(key)
	pressed_actions.clear()
	for key in wanted:
		Input.action_press(key, float(wanted[key]))
		pressed_actions.append(key)

func _draw() -> void:
	var center: Vector2 = size * 0.5
	draw_circle(center, base_radius, Color(0.22, 0.11, 0.35, 0.37))
	draw_arc(center, base_radius, 0.0, TAU, 64, Color(0.92, 0.83, 1.0, 0.85), 5.0)
	draw_arc(center, base_radius * 0.53, 0.0, TAU, 48, Color(1.0, 0.97, 1.0, 0.15), 3.0)
	var knob: Vector2 = center + vector * (base_radius - knob_radius - 9.0)
	draw_circle(knob + Vector2(0, 4), knob_radius + 2.0, Color(0.1, 0.08, 0.2, 0.28))
	draw_circle(knob, knob_radius, Color(0.45, 0.26, 0.63, 0.92))
	draw_arc(knob, knob_radius, 0.0, TAU, 48, Color(1.0, 0.95, 1.0, 0.94), 3.5)
	draw_circle(knob, 8.0, Color(1.0, 0.90, 0.56))
