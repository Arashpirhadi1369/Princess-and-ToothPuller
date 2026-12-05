extends Node2D
## Decorative candy-like traps with stronger silhouettes.
var lifetime: float = 9.0
var arm_time: float = 0.35
var live: bool = true
var time_alive: float = 0.0
var kind: int = 0  # 0 candy stun, 1 sticky slowing, 2 flash stun


func _process(delta: float) -> void:
	if not live:
		return
	time_alive += delta
	lifetime -= delta
	arm_time = maxf(0.0, arm_time - delta)
	if lifetime <= 0.0:
		live = false
		queue_free()
	else:
		queue_redraw()


func can_trigger(enemy_pos: Vector2) -> bool:
	return live and arm_time <= 0.0 and global_position.distance_to(enemy_pos) < 34.0


func configure(trap_kind: int) -> void:
	kind = clampi(trap_kind, 0, 2)


func get_effect_text() -> String:
	return ["گیر افتاد!", "آهسته شد!", "چشمش سیاهی رفت!"][kind]


func consume() -> void:
	live = false
	queue_free()


func _draw() -> void:
	var pulse: float = sin(time_alive * 5.0) * 3.0
	var colors: Array[Color] = [Color("#e65b9d"), Color("#46bfa8"), Color("#f0b94b")]
	var accent: Color = colors[kind]
	draw_circle(Vector2.ZERO, 30 + pulse, Color(accent, 0.11))
	draw_arc(Vector2.ZERO, 27 + pulse, 0, TAU, 36, Color(accent, 0.52), 2.0)
	if kind == 0:
		var ends := PackedVector2Array([Vector2(-35, -8), Vector2(-20, -16), Vector2(-20, 16), Vector2(-35, 8)])
		draw_colored_polygon(ends, Color("#ffbfd9"))
		var ends2 := PackedVector2Array([Vector2(35, -8), Vector2(20, -16), Vector2(20, 16), Vector2(35, 8)])
		draw_colored_polygon(ends2, Color("#ffbfd9"))
		draw_circle(Vector2.ZERO, 20, accent)
		draw_circle(Vector2.ZERO, 15.5, Color("#ffdced"))
		for i in range(3):
			var off: float = float(i - 1) * 9.0
			draw_line(Vector2(off - 2, -8), Vector2(off + 3, 9), Color("#f26bab"), 3)
	elif kind == 1:
		draw_circle(Vector2.ZERO, 21, Color("#7fe0c5"))
		for i in range(6):
			var a := float(i) * TAU / 6.0 + time_alive * 0.6
			draw_circle(Vector2.from_angle(a) * 11.0, 6.4, Color("#56ba90") if i % 2 == 0 else Color("#bdf7dc"))
		draw_circle(Vector2.ZERO, 5, Color("#ecfff9"))
	else:
		for i in range(8):
			var a := float(i) * TAU / 8.0
			var p1 := Vector2.from_angle(a) * 10.0
			var p2 := Vector2.from_angle(a) * 24.0
			draw_line(p1, p2, accent, 4.0)
		draw_circle(Vector2.ZERO, 12.5, Color("#fff1c4"))
		draw_circle(Vector2.ZERO, 6.0, Color("#fffef7"))
	if arm_time > 0.0:
		draw_circle(Vector2(0, -25), 5, Color("#fff1a1"))
		draw_arc(Vector2(0,-25), 8, 0.0, TAU, 18, Color("#fff9d2"), 2.0)
