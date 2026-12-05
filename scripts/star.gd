extends Node2D
## Poster-inspired sparkling star collectible.
var collected: bool = false
var time_alive: float = 0.0


func _process(delta: float) -> void:
	if collected:
		return
	time_alive += delta
	queue_redraw()


func _draw() -> void:
	if collected:
		return
	var bob: float = sin(time_alive * 3.0) * 4.0
	var pulse: float = 1.0 + sin(time_alive * 4.8) * 0.06
	var star_center := Vector2(0.0, bob)
	draw_circle(star_center + Vector2(0, 5), 31 * pulse, Color(1.0, 0.85, 0.28, 0.14))
	draw_circle(star_center + Vector2(0, 2), 22 * pulse, Color(1.0, 0.92, 0.55, 0.12))
	var points := PackedVector2Array()
	for i in range(10):
		var a: float = -PI / 2.0 + float(i) * PI / 5.0
		var distance: float = 23.0 if i % 2 == 0 else 10.5
		points.append(star_center + Vector2.from_angle(a) * distance * pulse)
	draw_colored_polygon(points, Color("#ffcb3f"))
	var outline: PackedVector2Array = points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, Color("#db9d16"), 3.0)
	var inner := PackedVector2Array()
	for i in range(10):
		var a: float = -PI / 2.0 + float(i) * PI / 5.0
		var distance: float = 15.5 if i % 2 == 0 else 7.0
		inner.append(star_center + Vector2.from_angle(a) * distance * pulse)
	draw_colored_polygon(inner, Color("#ffe97d"))
	draw_circle(star_center + Vector2(-5, -5), 4.6, Color("#fff9c1"))
	draw_circle(star_center + Vector2(7, 3), 2.7, Color("#fff0a0"))
	var sparkle_angles: Array[float] = [0.1, 1.7, 3.2, 5.0]
	for angle in sparkle_angles:
		var sparkle: Vector2 = star_center + Vector2.from_angle(angle + time_alive) * 30.0
		draw_line(sparkle + Vector2(-3,0), sparkle + Vector2(3,0), Color("#fff5cf"), 2.0)
		draw_line(sparkle + Vector2(0,-3), sparkle + Vector2(0,3), Color("#fff5cf"), 2.0)


func pickup() -> void:
	collected = true
	visible = false
