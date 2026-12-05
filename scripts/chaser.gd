extends CharacterBody2D
## v2.0: eight-frame walk and sight/hearing-based A* predator behaviour.

const CELL: float = 30.0
const GRID_START: Vector2 = Vector2(68.0, 126.0)
const GRID_WIDTH: int = 38
const GRID_HEIGHT: int = 18
const PATROL_POINTS: Array[Vector2] = [
	Vector2(1157, 592), Vector2(840, 539), Vector2(755, 350),
	Vector2(490, 351), Vector2(185, 318), Vector2(170, 598)
]
const WALK_FRAME_SIZE: Vector2 = Vector2(236.0, 285.0)
const WALK_TEXTURE: Texture2D = preload("res://art/tooth_puller_walk.png")
const BASE_OFFSET: Vector2 = Vector2(0.0, -37.0)
const BASE_SCALE: Vector2 = Vector2(0.32, 0.32)

@export var basic_speed: float = 151.0
var active: bool = false
var target
var world
var grid: AStarGrid2D
var follow_path: Array[Vector2i] = []
var repath_timer: float = 0.0
var speed_multiplier: float = 1.0
var visual_time: float = 0.0
var idle_clock: float = 0.0
var facing: Vector2 = Vector2.DOWN
var stun_remaining: float = 0.0
var search_remaining: float = 0.0
var last_known: Vector2 = Vector2.ZERO
var patrol_index: int = 0
var lure_position: Vector2 = Vector2.ZERO
var lure_remaining: float = 0.0
var mode: String = "patrol"
var noise_position: Vector2 = Vector2.ZERO
var noise_remaining: float = 0.0
var sight_range: float = 305.0
var slow_remaining: float = 0.0
var tease_showcase_remaining: float = 0.0
var tease_phase: float = 0.0
@onready var sprite: Sprite2D = $Sprite2D
@onready var shadow: Sprite2D = $Shadow
@onready var glow: Sprite2D = $GlowSprite
@onready var character_fx_back = $CharacterFXBack
@onready var character_fx_front = $CharacterFXFront


func setup(follow_target: Node2D, level: Node2D) -> void:
	target = follow_target
	world = level
	_build_navigation()


func _build_navigation() -> void:
	grid = AStarGrid2D.new()
	grid.region = Rect2i(0, 0, GRID_WIDTH, GRID_HEIGHT)
	grid.cell_size = Vector2(CELL, CELL)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for gx in range(GRID_WIDTH):
		for gy in range(GRID_HEIGHT):
			var center: Vector2 = _cell_to_world(Vector2i(gx, gy))
			if world.is_walk_blocked(center, 23.0):
				grid.set_point_solid(Vector2i(gx, gy), true)


func _physics_process(delta: float) -> void:
	if tease_showcase_remaining > 0.0:
		tease_showcase_remaining = maxf(0.0, tease_showcase_remaining - delta)
		tease_phase += delta * 16.0
	if not active or target == null or grid == null:
		velocity = Vector2.ZERO
		_update_visual(delta)
		return
	if stun_remaining > 0.0:
		stun_remaining = maxf(0.0, stun_remaining - delta)
		mode = "stunned"
		velocity = Vector2.ZERO
		_update_visual(delta)
		return

	if lure_remaining > 0.0:
		lure_remaining = maxf(0.0, lure_remaining - delta)
	noise_remaining = maxf(0.0, noise_remaining - delta)
	slow_remaining = maxf(0.0, slow_remaining - delta)
	search_remaining = maxf(0.0, search_remaining - delta)
	var destination: Vector2
	if lure_remaining > 0.0:
		mode = "lured"
		destination = lure_position
	elif can_see_princess():
		mode = "chase"
		last_known = target.global_position
		search_remaining = 3.4
		destination = target.global_position
	elif noise_remaining > 0.0:
		mode = "investigate"
		destination = noise_position
		if global_position.distance_to(noise_position) < 42.0:
			noise_remaining = 0.0
	elif search_remaining > 0.0:
		mode = "search"
		destination = last_known
		if global_position.distance_to(last_known) < 45.0:
			search_remaining = minf(search_remaining, 0.5)
	else:
		mode = "patrol"
		destination = PATROL_POINTS[patrol_index]
		if global_position.distance_to(destination) < 50.0:
			patrol_index = (patrol_index + 1) % PATROL_POINTS.size()
			destination = PATROL_POINTS[patrol_index]

	repath_timer -= delta
	if repath_timer <= 0.0:
		repath_timer = 0.23
		var from_cell: Vector2i = _closest_walkable(_world_to_cell(global_position))
		var to_cell: Vector2i = _closest_walkable(_world_to_cell(destination))
		if not grid.is_point_solid(from_cell) and not grid.is_point_solid(to_cell):
			follow_path = grid.get_id_path(from_cell, to_cell)
		else:
			follow_path.clear()

	var direction: Vector2 = Vector2.ZERO
	while follow_path.size() > 1 and global_position.distance_to(_cell_to_world(follow_path[0])) < 22.0:
		follow_path.pop_front()
	if follow_path.size() > 1:
		direction = global_position.direction_to(_cell_to_world(follow_path[0]))
	elif follow_path.size() == 1:
		var waypoint: Vector2 = _cell_to_world(follow_path[0])
		if global_position.distance_to(waypoint) > 12.0:
			direction = global_position.direction_to(waypoint)
		elif global_position.distance_to(destination) > 16.0 and world.has_line_of_sight(global_position, destination):
			direction = global_position.direction_to(destination)
	var slowing: float = 0.45 if slow_remaining > 0.0 else 1.0
	velocity = direction * basic_speed * speed_multiplier * slowing
	move_and_slide()
	if get_slide_collision_count() > 0:
		repath_timer = 0.0
	if direction.length_squared() > 0.01:
		facing = direction
	_update_visual(delta)


func _update_visual(delta: float) -> void:
	idle_clock += delta * 1.9
	var speed_now: float = velocity.length()
	var moving: bool = speed_now > 12.0
	var chasing: bool = mode == "chase" and moving
	if moving:
		visual_time += delta * (14.0 if chasing else 10.2) * clampf(speed_now / basic_speed, 0.55, 1.5)
	var frame_index: int = int(floorf(visual_time)) % 8 if moving else 0
	sprite.region_rect = Rect2(float(frame_index) * WALK_FRAME_SIZE.x, 0.0, WALK_FRAME_SIZE.x, WALK_FRAME_SIZE.y)
	var phase: float = visual_time * PI / 4.0
	var bob: float = -absf(sin(phase)) * (4.0 if chasing else 2.8) if moving else sin(idle_clock) * 0.7
	var squash: float = sin(phase * 2.0) * (0.046 if chasing else 0.027) if moving else sin(idle_clock) * 0.009
	var tease_y: float = 0.0
	if tease_showcase_remaining > 0.0:
		tease_y = -absf(sin(tease_phase)) * 4.0
		squash += 0.06 * sin(tease_phase * 1.4)
	sprite.position = BASE_OFFSET + Vector2(sin(phase) * 1.8 if moving else 0.0, bob + tease_y)
	sprite.scale = Vector2(BASE_SCALE.x * (1.0 + squash), BASE_SCALE.y * (1.0 - squash))
	shadow.scale = Vector2(0.78 - absf(squash) * 0.55, 0.60 - absf(squash) * 0.28)
	shadow.modulate.a = clampf(0.67 + bob * 0.016, 0.42, 0.71)
	if absf(facing.x) > absf(facing.y):
		sprite.flip_h = facing.x < 0.0
	else:
		sprite.flip_h = false
	var target_rot: float = 0.0
	if moving:
		target_rot = facing.x * (0.105 if chasing else 0.052) + sin(phase) * 0.02
	if tease_showcase_remaining > 0.0:
		target_rot += sin(tease_phase) * 0.12
	sprite.rotation = lerpf(sprite.rotation, target_rot, minf(delta * 12.0, 1.0))
	var tint: Color = Color(0.72, 0.8, 1.0) if stun_remaining > 0.0 else Color.WHITE
	if facing.y < -0.45 and stun_remaining <= 0.0:
		tint = Color(0.96, 0.96, 0.96, 1.0)
	sprite.modulate = tint
	glow.region_rect = sprite.region_rect
	glow.position = sprite.position
	glow.scale = sprite.scale
	glow.rotation = sprite.rotation
	glow.flip_h = sprite.flip_h
	glow.modulate = Color(0.92, 0.9, 1.0, 0.68) if stun_remaining > 0.0 else Color(1.0, 0.88, 0.86, 0.70)
	var visual_state: String = "idle"
	if tease_showcase_remaining > 0.0:
		visual_state = "laugh"
	elif stun_remaining > 0.0:
		visual_state = "stun"
	elif mode == "chase":
		visual_state = "chase"
	elif mode in ["search", "investigate"]:
		visual_state = "search"
	elif mode == "lured":
		visual_state = "lured"
	elif moving:
		visual_state = "walk"
	character_fx_back.set_visual_state(visual_state, facing, speed_now)
	character_fx_front.set_visual_state(visual_state, facing, speed_now)
	queue_redraw()


func _draw() -> void:
	# Legacy state icons are replaced by the new layered character VFX.
	if slow_remaining > 0.0:
		draw_arc(Vector2(0,-37), 43.0, 0.0, TAU, 36, Color("#7be5da"), 3.0)


func set_reduced_character_fx(reduced: bool) -> void:
	if is_node_ready():
		character_fx_back.reduced_effects = reduced
		character_fx_front.reduced_effects = reduced


func can_see_princess() -> bool:
	if target == null or world == null or target.is_concealed():
		return false
	var delta_to: Vector2 = target.global_position - global_position
	var dist: float = delta_to.length()
	if dist > sight_range:
		return false
	if not world.has_line_of_sight(global_position, target.global_position):
		return false
	# Close-range vision is 360 degrees, otherwise a 140-degree forward cone.
	return dist < 108.0 or facing.normalized().dot(delta_to.normalized()) >= cos(deg_to_rad(70.0))


func hear_at(at: Vector2, radius: float = 520.0) -> void:
	if not active or stun_remaining > 0.0 or global_position.distance_to(at) > radius:
		return
	noise_position = at
	noise_remaining = 2.6
	search_remaining = 4.2
	last_known = at
	repath_timer = 0.0


func slow(duration: float = 4.0) -> void:
	slow_remaining = maxf(slow_remaining, duration)
	repath_timer = 0.0


func start_tease_showcase(duration: float = 1.1) -> void:
	tease_showcase_remaining = duration
	tease_phase = 0.0


func lure_to(pos: Vector2) -> void:
	if not active or stun_remaining > 0.0:
		return
	lure_position = pos
	lure_remaining = 3.8
	repath_timer = 0.0


func stun(duration: float = 2.5) -> void:
	stun_remaining = duration
	lure_remaining = 0.0
	search_remaining = 0.0
	follow_path.clear()
	velocity = Vector2.ZERO


func _closest_walkable(cell: Vector2i) -> Vector2i:
	if not grid.is_point_solid(cell):
		return cell
	for radius in range(1, 4):
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				var c: Vector2i = Vector2i(clampi(cell.x + dx, 0, GRID_WIDTH - 1), clampi(cell.y + dy, 0, GRID_HEIGHT - 1))
				if not grid.is_point_solid(c):
					return c
	return cell


func _world_to_cell(point: Vector2) -> Vector2i:
	return Vector2i(clampi(int(floorf((point.x - GRID_START.x) / CELL)), 0, GRID_WIDTH - 1), clampi(int(floorf((point.y - GRID_START.y) / CELL)), 0, GRID_HEIGHT - 1))


func _cell_to_world(cell: Vector2i) -> Vector2:
	return GRID_START + Vector2(float(cell.x) + 0.5, float(cell.y) + 0.5) * CELL


func reset_at(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	active = false
	follow_path.clear()
	repath_timer = 0.0
	stun_remaining = 0.0
	search_remaining = 0.0
	lure_remaining = 0.0
	noise_remaining = 0.0
	slow_remaining = 0.0
	last_known = pos
	facing = Vector2.DOWN
	patrol_index = 0
	visual_time = 0.0
	idle_clock = 0.0
	tease_showcase_remaining = 0.0
	tease_phase = 0.0
	mode = "patrol"
	if is_node_ready():
		sprite.texture = WALK_TEXTURE
		sprite.region_enabled = true
		sprite.rotation = 0.0
		sprite.flip_h = false
		character_fx_back.reset_effects()
		character_fx_front.reset_effects()
		_update_visual(0.0)
