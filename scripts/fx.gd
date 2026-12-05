extends Node2D
## Decorative particle bursts, trail shapes and comic text.

var bits: Array[Dictionary] = []
var running: bool = false
var low_fx: bool = false
const MAX_PARTICLES: int = 180


func _process(delta: float) -> void:
	if not running or bits.is_empty():
		return
	for i in range(bits.size() - 1, -1, -1):
		var b: Dictionary = bits[i]
		b["life"] = float(b["life"]) - delta
		if float(b["life"]) <= 0.0:
			bits.remove_at(i)
			continue
		b["at"] = (b["at"] as Vector2) + (b["velocity"] as Vector2) * delta
		b["velocity"] = (b["velocity"] as Vector2) * exp(-2.9 * delta) + Vector2(0, 18.0 * delta)
		bits[i] = b
	# Even when the last particle expires, redraw once to clear the frame.
	queue_redraw()


func burst(at: Vector2, color: Color, count: int = 18, strength: float = 140.0) -> void:
	if low_fx:
		count = maxi(4, floori(float(count) / 3.0))
	count = mini(count, MAX_PARTICLES - bits.size())
	for i in range(count):
		var angle: float = TAU * float(i) / float(count) + randf_range(-0.2, 0.2)
		var speed: float = strength * randf_range(0.36, 1.0)
		var life: float = randf_range(0.36, 0.76)
		bits.append({
			"at": at,
			"velocity": Vector2.from_angle(angle) * speed,
			"life": life,
			"max_life": life,
			"size": randf_range(2.8, 6.4),
			"color": color.lerp(Color.WHITE, randf_range(0.0, 0.45)),
			"kind": randi() % 3
		})
	queue_redraw()


func trail(at: Vector2, color: Color) -> void:
	if low_fx or bits.size() >= MAX_PARTICLES:
		return
	var life: float = randf_range(0.14, 0.26)
	bits.append({
		"at": at + Vector2(randf_range(-10, 10), randf_range(-8, 8)),
		"velocity": Vector2(randf_range(-16, 16), randf_range(-28, -8)),
		"life": life,
		"max_life": life,
		"size": randf_range(3.0, 7.0),
		"color": color,
		"kind": 3
	})
	queue_redraw()


func text_popup(at: Vector2, value: String, color: Color = Color("#fff5a7")) -> void:
	var label := Label.new()
	label.text = value
	label.position = at - Vector2(45, 75)
	label.size = Vector2(90, 44)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 25)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.23, 0.12, 0.39, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)
	var tween: Tween = create_tween()
	tween.tween_property(label, "position:y", label.position.y - 46.0, 0.68)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.68)
	tween.tween_callback(label.queue_free)


func clear_fx() -> void:
	bits.clear()
	queue_redraw()
	for child in get_children():
		child.queue_free()


func _draw() -> void:
	for b in bits:
		var c: Color = b["color"]
		c.a = clampf(float(b["life"]) / float(b["max_life"]), 0.0, 1.0)
		var at: Vector2 = b["at"]
		var sz: float = float(b["size"]) * (0.6 + c.a * 0.4)
		match int(b.get("kind", 0)):
			0:
				draw_circle(at, sz, c)
			1:
				var pts := PackedVector2Array()
				for i in range(10):
					var a := -PI / 2.0 + float(i) * PI / 5.0
					var r := sz * (1.3 if i % 2 == 0 else 0.6)
					pts.append(at + Vector2.from_angle(a) * r)
				draw_colored_polygon(pts, c)
			2:
				draw_rect(Rect2(at - Vector2(sz, sz), Vector2(sz * 2.0, sz * 2.0)), c)
			_:
				draw_circle(at, sz * 0.75, c)
				draw_circle(at + Vector2(0, -sz * 0.45), sz * 0.35, c.lightened(0.18))
