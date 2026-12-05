extends Node2D
## v2.3: lightweight character-only effects drawn around, never over, the original faces.
## Two instances per character render the background dust and foreground reactions.

@export var front_layer: bool = false
@export var enemy: bool = false

var state: String = "idle"
var facing: Vector2 = Vector2.DOWN
var speed: float = 0.0
var elapsed: float = 0.0
var state_elapsed: float = 0.0
var step_timer: float = 0.0
var dust: Array[Dictionary] = []
var reduced_effects: bool = false


func set_visual_state(next_state: String, direction: Vector2, current_speed: float) -> void:
	if state != next_state:
		state = next_state
		state_elapsed = 0.0
	if direction.length_squared() > 0.01:
		facing = direction.normalized()
	speed = maxf(0.0, current_speed)


func reset_effects() -> void:
	state = "idle"
	speed = 0.0
	step_timer = 0.0
	state_elapsed = 0.0
	dust.clear()
	queue_redraw()


func _process(delta: float) -> void:
	elapsed += delta
	state_elapsed += delta
	if not front_layer:
		for i in range(dust.size() - 1, -1, -1):
			var p: Dictionary = dust[i]
			p["remaining"] = float(p["remaining"]) - delta
			if float(p["remaining"]) <= 0.0:
				dust.remove_at(i)
				continue
			p["at"] = (p["at"] as Vector2) + (p["velocity"] as Vector2) * delta
			dust[i] = p
		if state in ["run", "dash", "chase", "walk"] and speed > 18.0:
			step_timer -= delta
			if step_timer <= 0.0:
				step_timer = 0.055 if state == "dash" else 0.11
				if dust.size() < (7 if reduced_effects else 15):
					var offset: Vector2 = Vector2(randf_range(-9.0, 9.0), randf_range(2.0, 13.0))
					var drift: Vector2 = -facing * randf_range(14.0, 40.0)
					var lifetime: float = randf_range(0.25, 0.48)
					dust.append({"at": offset, "velocity": drift, "remaining": lifetime, "total": lifetime, "radius": randf_range(3.0, 6.4)})
		else:
			step_timer = 0.0
	queue_redraw()


func _draw() -> void:
	if front_layer:
		_draw_front()
	else:
		_draw_back()


func _draw_back() -> void:
	for p in dust:
		var ratio: float = clampf(float(p["remaining"]) / float(p["total"]), 0.0, 1.0)
		var shade: Color = Color("#ffe8d9") if not enemy else Color("#e6d5e9")
		shade.a = ratio * 0.54
		var at: Vector2 = p["at"]
		draw_circle(at, float(p["radius"]) * (1.3 - ratio * 0.35), shade)
	if state == "dash":
		var origin: Vector2 = -facing * 23.0 + Vector2(0.0, -24.0)
		for i in range(3):
			var wave: float = sin(elapsed * 18.0 + float(i) * 2.1) * 5.0
			var offset: Vector2 = Vector2.from_angle(float(i) * TAU / 3.0) * 16.0
			draw_line(origin + offset, origin + offset - facing * (25.0 + wave), Color(1.0, 0.91, 0.62, 0.56), 4.0)
	if state == "chase":
		var pulse: float = 1.0 + 0.08 * sin(elapsed * 10.0)
		draw_arc(Vector2(0, -35), 45.0 * pulse, 0.15, PI - 0.15, 22, Color(1.0, 0.47, 0.48, 0.24), 4.0)
	if state in ["cloak", "hide"]:
		var tint: Color = Color(0.39, 0.92, 1.0, 0.22) if state == "cloak" else Color(0.58, 0.97, 0.75, 0.22)
		draw_arc(Vector2(0, -34), 43.0 + sin(elapsed * 5.0) * 2.0, 0, TAU, 40, tint, 6.0)


func _draw_front() -> void:
	match state:
		"dash":
			for i in range(2):
				var y: float = -59.0 + float(i) * 32.0
				var x: float = -39.0 - float(i) * 5.0 if facing.x >= 0.0 else 36.0 + float(i) * 5.0
				draw_line(Vector2(x, y), Vector2(x - 18.0 if facing.x >= 0.0 else x + 18.0, y), Color("#fff0b0"), 3.2)
		"caught":
			var wobble: float = sin(elapsed * 16.0) * 2.0
			_draw_drop(Vector2(-38.0 + wobble, -80.0), Color("#81dbfa"))
			draw_line(Vector2(35, -78), Vector2(42, -91), Color("#ff9bab"), 3.0)
			draw_line(Vector2(41, -70), Vector2(52, -76), Color("#ff9bab"), 3.0)
		"victory":
			for i in range(4 if reduced_effects else 6):
				var a: float = elapsed * 1.7 + float(i) * TAU / (4.0 if reduced_effects else 6.0)
				var pos: Vector2 = Vector2(0, -49) + Vector2.from_angle(a) * Vector2(46, 35)
				_draw_star(pos, 5.7, Color("#ffe879"))
		"cloak":
			for i in range(3 if reduced_effects else 5):
				var a: float = elapsed * 2.4 + float(i) * TAU / (3.0 if reduced_effects else 5.0)
				var p: Vector2 = Vector2(0, -44) + Vector2.from_angle(a) * Vector2(42.0, 37.0)
				draw_circle(p, 3.0, Color(0.65, 1.0, 1.0, 0.5 + 0.35 * sin(elapsed * 3.0)))
		"hide":
			for i in range(3):
				var offset: Vector2 = Vector2(-27 + i * 25, -78 + sin(elapsed * 2.0 + float(i)) * 3.0)
				draw_circle(offset, 3.2, Color("#adf9bd"))
		"chase":
			var y: float = -92.0 + sin(elapsed * 8.0) * 3.0
			draw_line(Vector2(37, y - 13), Vector2(41, y + 1), Color("#f95f73"), 5.0)
			draw_circle(Vector2(42, y + 9), 3.0, Color("#f95f73"))
		"search", "lured":
			_draw_question(Vector2(40, -97 + sin(elapsed * 3.0) * 3.0))
		"stun":
			for i in range(3):
				var a: float = elapsed * 3.5 + float(i) * TAU / 3.0
				var at: Vector2 = Vector2(0, -84) + Vector2.from_angle(a) * Vector2(34.0, 13.0)
				_draw_star(at, 5.5, Color("#ffe277"))
		"laugh":
			for i in range(3):
				var wave: float = sin(elapsed * 13.0 + float(i)) * 5.0
				var center: Vector2 = Vector2(39 + float(i) * 5.0, -82.0 + wave)
				draw_arc(center, 9.0 + float(i) * 4.0, -PI * 0.5, PI * 0.5, 16, Color("#ffdc9a"), 2.5)
		"walk", "run":
			if speed > 130.0 and not reduced_effects:
				var glint: float = sin(elapsed * 15.0)
				if glint > 0.77:
					_draw_star(Vector2(-40, -23), 3.0, Color("#fff3c1"))


func _draw_star(at: Vector2, radius: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var angle: float = -PI * 0.5 + float(i) * TAU / 10.0
		var r: float = radius if i % 2 == 0 else radius * 0.48
		pts.append(at + Vector2.from_angle(angle) * r)
	draw_colored_polygon(pts, color)


func _draw_drop(at: Vector2, color: Color) -> void:
	var pts := PackedVector2Array([at + Vector2(0,-9), at + Vector2(-5,2), at + Vector2(-4,6), at + Vector2(3,7), at + Vector2(6,2)])
	draw_colored_polygon(pts, color)
	draw_circle(at + Vector2(0, 3), 4.7, color)


func _draw_question(at: Vector2) -> void:
	var color: Color = Color("#ffc36c")
	draw_arc(at, 7.0, -PI * 0.8, PI * 0.65, 16, color, 3.2)
	draw_line(at + Vector2(5,3), at + Vector2(0,10), color, 3.0)
	draw_circle(at + Vector2(0,16), 2.6, color)
