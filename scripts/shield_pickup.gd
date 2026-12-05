extends Node2D
## Protection pickup rendered like a magical badge.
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
	var at: Vector2 = Vector2(0, bob)
	var glow := 1.0 + sin(time_alive * 4.0) * 0.05
	draw_circle(at, 30 * glow, Color(0.45, 0.90, 1.0, 0.18))
	draw_circle(at, 22, Color(0.67, 0.94, 1.0, 0.18))
	var pts: PackedVector2Array = PackedVector2Array([
		at + Vector2(0, -23), at + Vector2(22, -14),
		at + Vector2(18, 10), at + Vector2(0, 24),
		at + Vector2(-18, 10), at + Vector2(-22, -14)
	])
	draw_colored_polygon(pts, Color("#4cc3e8"))
	var outline: PackedVector2Array = pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, Color("#ecffff"), 3.0)
	draw_circle(at + Vector2(0,-2), 10, Color("#88e6ff"))
	draw_line(at + Vector2(-9, 0), at + Vector2(-2, 9), Color.WHITE, 4)
	draw_line(at + Vector2(-2, 9), at + Vector2(13, -11), Color.WHITE, 4)
	var spark_positions: Array[Vector2] = [Vector2(-20, -20), Vector2(22, -16)]
	for offset in spark_positions:
		var sp: Vector2 = at + offset
		draw_line(sp + Vector2(-3,0), sp + Vector2(3,0), Color("#eaffff"), 2.0)
		draw_line(sp + Vector2(0,-3), sp + Vector2(0,3), Color("#eaffff"), 2.0)


func pickup() -> void:
	collected = true
	visible = false
