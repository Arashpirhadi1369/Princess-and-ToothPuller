extends Node2D
## Decorative coin and crown collectibles.
var kind: String = "coin"
var collected: bool = false
var activated: bool = true
var age: float = 0.0

func _process(delta: float) -> void:
	if collected:
		return
	age += delta
	queue_redraw()

func pickup() -> void:
	collected = true
	visible = false

func _draw() -> void:
	if collected:
		return
	var bob := sin(age * 3.0) * 3.0
	var at := Vector2(0, bob)
	if kind == "crown":
		draw_circle(at, 36, Color(1.0,0.82,0.32,0.16) if activated else Color(0.4,0.4,0.5,0.1))
		var pts := PackedVector2Array([at + Vector2(-24,17),at + Vector2(-29,-14),at + Vector2(-12,-3),at + Vector2(0,-25),at + Vector2(12,-3),at + Vector2(29,-14),at + Vector2(24,17)])
		draw_colored_polygon(pts, Color("#ffd558") if activated else Color("#9aa4b3"))
		var outline: PackedVector2Array = pts.duplicate()
		outline.append(pts[0])
		draw_polyline(outline, Color("#cf9b1e") if activated else Color("#6b7a88"), 3.0)
		var jewel_offsets: Array[Vector2] = [Vector2(-11,-2), Vector2(0,-12), Vector2(11,-2)]
		for off in jewel_offsets:
			draw_circle(at + off, 4, Color("#f47caf") if activated else Color("#6b7a88"))
			draw_circle(at + off + Vector2(-1,-1), 1.6, Color("#fff0f7"))
	else:
		draw_circle(at, 18.5, Color("#cf8420", 0.16))
		draw_circle(at, 16.5, Color("#e5a933"))
		draw_circle(at, 13.0, Color("#ffdd68"))
		draw_arc(at, 10.5, 0.0, TAU, 24, Color("#fff8bd"), 2.0)
		draw_circle(at + Vector2(-3,-3), 3, Color("#fff5ac"))
		draw_circle(at, 6.5, Color("#f4c453"))
		draw_line(at + Vector2(-4,0), at + Vector2(4,0), Color("#fff2be"), 2.0)
		draw_line(at + Vector2(0,-4), at + Vector2(0,4), Color("#fff2be"), 2.0)
