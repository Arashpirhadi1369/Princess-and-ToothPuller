extends Node2D
## Lightweight radial progress arcs next to the four touch action buttons.
var meters: Array[float] = [1.0, 1.0, 1.0, 1.0]
var remaining_traps: int = 3
var positions: Array[Vector2] = []

func set_values(dash_ready: float, hide_ready: float, cloak_ready: float, traps: int) -> void:
	meters = [1.0 if traps > 0 else 0.0, cloak_ready, hide_ready, dash_ready]
	remaining_traps = traps
	queue_redraw()

func set_positions(points: Array[Vector2]) -> void:
	positions = points.duplicate()
	queue_redraw()

func _draw() -> void:
	if not OS.has_feature("mobile"):
		return
	for i in range(mini(positions.size(), meters.size())):
		var at: Vector2 = positions[i]
		draw_arc(at, 43.0, 0.0, TAU, 40, Color(0.15, 0.07, 0.23, 0.65), 5.0)
		if meters[i] > 0.0:
			draw_arc(at, 43.0, -PI/2.0, -PI/2.0 + TAU * clampf(meters[i], 0.0, 1.0), 40, Color(0.95, 0.91, 0.47, 0.94), 5.0)
		if i == 0:
			draw_string(ThemeDB.fallback_font, at + Vector2(28, -20), str(remaining_traps), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.98, 0.8))
