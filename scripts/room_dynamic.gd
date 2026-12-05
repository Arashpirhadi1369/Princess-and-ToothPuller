extends Node2D
## Only rapidly changing effects. The expensive room backdrop and props stay cached.

var room


func _draw() -> void:
	if room == null:
		return

	# hazards
	for spec in room.hazards:
		var at: Vector2 = spec[0]
		var rr: float = float(spec[1])
		var active_now: bool = room.hazard_kind == "sticky" or room.hazard_is_active()
		var h_color: Color = Color("#f5c75e") if room.hazard_kind == "sticky" else (Color("#f4587d") if active_now else Color("#77ccbe"))
		draw_circle(at, rr + 8.0, Color(h_color, 0.14 if active_now else 0.10))
		draw_arc(at, rr, 0.0, TAU, 32, h_color, 4.0 if active_now else 2.0)
		if active_now or room.hazard_kind == "sticky":
			draw_line(at + Vector2(-8,-6), at + Vector2(4,2), Color("#ffdfed"), 3)
			draw_line(at + Vector2(4,2), at + Vector2(-2,12), Color("#ffdfed"), 3)

	if room.boss_warning_active:
		var c: Color = Color("#ff4b72").lerp(Color("#ffec9b"), clampf(room.boss_warning_progress,0.0,1.0))
		draw_circle(room.boss_warning_pos, 115.0, Color(c, 0.08 + 0.10*room.boss_warning_progress))
		draw_arc(room.boss_warning_pos, 115.0, 0.0, TAU, 60, c, 5.0 + 4.0*room.boss_warning_progress)
		draw_circle(room.boss_warning_pos, 12.0, c)

	# hiding spots
	for i in range(room.hide_spots.size()):
		var at: Vector2 = room.hide_spots[i]["at"]
		var focused: bool = i == room.nearby_spot
		var radius: float = 21.0 + sin(float(Time.get_ticks_msec()) * 0.004 + float(i)) * 2.0
		draw_circle(at, radius + 4.0, Color(0.25, 0.76, 0.53, 0.19 if focused else 0.10))
		draw_arc(at, radius, 0, TAU, 32, Color("#80f0a0") if focused else Color("#95dcb6"), 4 if focused else 2)
		draw_line(at + Vector2(-7, -2), at + Vector2(0, -9), Color("#62a97a"), 3)
		draw_line(at + Vector2(0, -9), at + Vector2(8, -2), Color("#62a97a"), 3)
		draw_line(at + Vector2(0, -9), at + Vector2(0, 10), Color("#62a97a"), 3)

