extends CharacterBody2D
## v2.0: eight-frame animation preserving the original face; power-ups and cosmetics.
signal dash_started
signal cloak_started
signal hide_changed(is_hiding: bool)

@export var walking_speed: float = 242.0
@export var dash_speed: float = 525.0
@export var dash_duration: float = 0.20
@export var dash_cooldown: float = 2.6

const HIDE_DURATION: float = 5.0
const HIDE_COOLDOWN: float = 9.0
const CLOAK_DURATION: float = 3.5
const CLOAK_COOLDOWN: float = 15.0
const COSTUME_TEXTURES = [
	preload("res://art/princess_walk.png"),
	preload("res://art/princess_costume_1_walk.png"),
	preload("res://art/princess_costume_2_walk.png"),
	preload("res://art/princess_costume_3_walk.png")
]
const WALK_FRAME_SIZE: Vector2 = Vector2(208.0, 316.0)
const BASE_OFFSET: Vector2 = Vector2(0.0, -43.0)
const BASE_SCALE: Vector2 = Vector2(0.33, 0.33)

var active: bool = false
var invincible: float = 0.0
var dash_remaining: float = 0.0
var cooldown_remaining: float = 0.0
var facing: Vector2 = Vector2.DOWN
var animation_clock: float = 0.0
var idle_clock: float = 0.0
var victory_pose_remaining: float = 0.0
var hiding: bool = false
var hide_remaining: float = 0.0
var hide_cooldown_remaining: float = 0.0
var cloaked: bool = false
var cloak_remaining: float = 0.0
var cloak_cooldown_remaining: float = 0.0
var shield_remaining: float = 0.0
var shield_hits: int = 0
var costume: int = 0
var caught_showcase_remaining: float = 0.0
var caught_phase: float = 0.0
@onready var sprite: Sprite2D = $Sprite2D
@onready var shadow: Sprite2D = $Shadow
@onready var glow: Sprite2D = $GlowSprite
@onready var character_fx_back = $CharacterFXBack
@onready var character_fx_front = $CharacterFXFront


func _physics_process(delta: float) -> void:
	if caught_showcase_remaining > 0.0:
		caught_showcase_remaining = maxf(0.0, caught_showcase_remaining - delta)
		caught_phase += delta * 20.0
	if not active:
		velocity = Vector2.ZERO
		if victory_pose_remaining > 0.0:
			animation_clock += delta * 12.0
		_update_visual(delta)
		return

	invincible = maxf(0.0, invincible - delta)
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
	hide_cooldown_remaining = maxf(0.0, hide_cooldown_remaining - delta)
	cloak_cooldown_remaining = maxf(0.0, cloak_cooldown_remaining - delta)
	if shield_remaining > 0.0:
		shield_remaining = maxf(0.0, shield_remaining - delta)
		if shield_remaining <= 0.0:
			shield_hits = 0
	if cloaked:
		cloak_remaining = maxf(0.0, cloak_remaining - delta)
		if cloak_remaining <= 0.0:
			cloaked = false
	if hiding:
		hide_remaining = maxf(0.0, hide_remaining - delta)
		if hide_remaining <= 0.0:
			stop_hiding()
		velocity = Vector2.ZERO
		_update_visual(delta)
		return

	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction.length_squared() > 0.01:
		facing = direction.normalized()
	if Input.is_action_just_pressed("dash") and cooldown_remaining <= 0.0 and direction.length_squared() > 0.01:
		dash_remaining = dash_duration
		cooldown_remaining = dash_cooldown
		dash_started.emit()
	if Input.is_action_just_pressed("cloak"):
		start_cloak()
	if dash_remaining > 0.0:
		dash_remaining = maxf(0.0, dash_remaining - delta)
		velocity = facing * dash_speed
	else:
		velocity = direction * walking_speed
	move_and_slide()
	_update_visual(delta)


func set_costume(costume_id: int) -> void:
	costume = clampi(costume_id, 0, 3)
	if is_node_ready():
		sprite.texture = COSTUME_TEXTURES[costume]
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0.0, 0.0, WALK_FRAME_SIZE.x, WALK_FRAME_SIZE.y)
	queue_redraw()


func start_hiding() -> bool:
	if not active or hiding or hide_cooldown_remaining > 0.0:
		return false
	hiding = true
	hide_remaining = HIDE_DURATION
	hide_cooldown_remaining = HIDE_COOLDOWN
	dash_remaining = 0.0
	hide_changed.emit(true)
	return true


func stop_hiding() -> void:
	if hiding:
		hiding = false
		hide_remaining = 0.0
		hide_changed.emit(false)


func start_cloak() -> bool:
	if not active or hiding or cloaked or cloak_cooldown_remaining > 0.0:
		return false
	cloaked = true
	cloak_remaining = CLOAK_DURATION
	cloak_cooldown_remaining = CLOAK_COOLDOWN
	cloak_started.emit()
	return true


func is_concealed() -> bool:
	return hiding or cloaked


func grant_shield(duration: float = 14.0) -> void:
	shield_hits = 1
	shield_remaining = duration


func absorb_hit() -> bool:
	if shield_hits <= 0 or shield_remaining <= 0.0:
		return false
	shield_hits = 0
	shield_remaining = 0.0
	invincible = 0.9
	return true


func _update_visual(delta: float) -> void:
	idle_clock += delta * 1.8
	if victory_pose_remaining > 0.0:
		victory_pose_remaining = maxf(0.0, victory_pose_remaining - delta)
	var moving: bool = velocity.length_squared() > 100.0 and not hiding
	var dashing: bool = dash_remaining > 0.0 and moving
	var speed_now: float = velocity.length()
	if moving:
		animation_clock += delta * (18.0 if dashing else 10.6) * clampf(speed_now / walking_speed, 0.55, 1.25)
	var frame_index: int = int(floorf(animation_clock)) % 8 if moving else 0
	sprite.region_rect = Rect2(float(frame_index) * WALK_FRAME_SIZE.x, 0.0, WALK_FRAME_SIZE.x, WALK_FRAME_SIZE.y)
	var step_phase: float = animation_clock * PI / 4.0
	var bob: float = -absf(sin(step_phase)) * (5.0 if dashing else 3.1) if moving else sin(idle_clock) * 0.9
	if victory_pose_remaining > 0.0:
		bob -= absf(sin(idle_clock * 4.0)) * 7.0
	var squash: float = sin(step_phase * 2.0) * (0.048 if dashing else 0.026) if moving else sin(idle_clock) * 0.009
	var side_sway: float = sin(step_phase) * 2.0 if moving else 0.0
	var shake: Vector2 = Vector2.ZERO
	if caught_showcase_remaining > 0.0:
		shake = Vector2(sin(caught_phase * 1.7) * 5.0, cos(caught_phase * 2.4) * 2.5)
		squash += 0.05 * sin(caught_phase * 1.3)
	sprite.position = BASE_OFFSET + Vector2(side_sway, bob) + shake
	sprite.scale = Vector2(BASE_SCALE.x * (1.0 + squash), BASE_SCALE.y * (1.0 - squash))
	shadow.scale = Vector2(0.78 - absf(squash) * 0.65, 0.60 - absf(squash) * 0.32)
	shadow.modulate.a = 0.22 if hiding or cloaked else clampf(0.67 + bob * 0.015, 0.44, 0.73)
	if absf(facing.x) > absf(facing.y):
		sprite.flip_h = facing.x < 0.0
	else:
		sprite.flip_h = false
	var target_rotation: float = 0.0
	if moving:
		target_rotation = clampf(facing.x * (0.11 if dashing else 0.055), -0.14, 0.14) + sin(step_phase) * 0.019
	elif hiding:
		target_rotation = sin(idle_clock * 1.3) * 0.016
	sprite.rotation = lerpf(sprite.rotation, target_rotation, minf(1.0, delta * 13.0))
	var alpha: float = 1.0
	if hiding:
		alpha = 0.28
	elif cloaked:
		alpha = 0.51
	elif invincible > 0.0 and int(Time.get_ticks_msec() / 105) % 2 == 0:
		alpha = 0.48
	var tint: Color = Color(0.68, 0.95, 1.0, alpha) if cloaked else Color(1.0, 1.0, 1.0, alpha)
	if facing.y < -0.45:
		tint = Color(tint.r * 0.96, tint.g * 0.96, tint.b * 0.96, tint.a)
	sprite.modulate = tint
	# Separate glow is a mask built from the original artwork, not a replacement face.
	glow.region_rect = sprite.region_rect
	glow.position = sprite.position
	glow.scale = sprite.scale
	glow.rotation = sprite.rotation
	glow.flip_h = sprite.flip_h
	glow.modulate = Color(0.58, 1.0, 1.0, alpha * 0.82) if cloaked else Color(1.0, 1.0, 1.0, alpha * 0.66)
	var visual_state: String = "idle"
	if caught_showcase_remaining > 0.0:
		visual_state = "caught"
	elif victory_pose_remaining > 0.0:
		visual_state = "victory"
	elif hiding:
		visual_state = "hide"
	elif cloaked:
		visual_state = "cloak"
	elif dashing:
		visual_state = "dash"
	elif moving:
		visual_state = "run"
	character_fx_back.set_visual_state(visual_state, facing, speed_now)
	character_fx_front.set_visual_state(visual_state, facing, speed_now)
	queue_redraw()


func _draw() -> void:
	# Cosmetic aura, never replaces or recolors the original portrait/face.
	if costume > 0:
		var aura_color: Color = [Color.TRANSPARENT, Color("#7ff4c3"), Color("#ffd775"), Color("#b9b2ff")][clampi(costume, 0, 3)]
		var t: float = float(Time.get_ticks_msec()) * 0.002
		draw_arc(Vector2(0, -37), 46 + sin(t) * 2, 0.0, TAU, 48, Color(aura_color, 0.75), 2.5)
		for j in range(4):
			var a: float = t + float(j) * TAU / 4.0
			draw_circle(Vector2(0,-37) + Vector2.from_angle(a) * 44, 3.7, aura_color)
	if shield_hits > 0 and shield_remaining > 0.0:
		var pulse: float = 1.0 + 0.08 * sin(float(Time.get_ticks_msec()) * 0.006)
		draw_arc(Vector2(0.0, -25.0), 47.0 * pulse, 0.0, TAU, 48, Color(0.34, 0.87, 1.0, 0.9), 4.0)
	if cloaked:
		draw_arc(Vector2(0.0, -23.0), 43.0, 0.0, TAU, 32, Color(0.6, 0.96, 1.0, 0.55), 2.0)
	if hiding:
		draw_arc(Vector2.ZERO, 25.0, 0.0, TAU, 28, Color(0.55, 0.98, 0.73, 0.75), 3.0)


func reset_at(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	active = false
	invincible = 0.0
	dash_remaining = 0.0
	cooldown_remaining = 0.0
	facing = Vector2.DOWN
	animation_clock = 0.0
	idle_clock = 0.0
	hiding = false
	hide_remaining = 0.0
	hide_cooldown_remaining = 0.0
	cloaked = false
	cloak_remaining = 0.0
	cloak_cooldown_remaining = 0.0
	shield_remaining = 0.0
	shield_hits = 0
	victory_pose_remaining = 0.0
	caught_showcase_remaining = 0.0
	caught_phase = 0.0
	if is_node_ready():
		sprite.modulate = Color.WHITE
		sprite.rotation = 0.0
		sprite.flip_h = false
		character_fx_back.reset_effects()
		character_fx_front.reset_effects()
		_update_visual(0.0)


func start_caught_showcase(duration: float = 1.1) -> void:
	caught_showcase_remaining = duration
	caught_phase = 0.0


func celebrate() -> void:
	victory_pose_remaining = 2.2


func on_caught() -> void:
	invincible = 2.2
	start_caught_showcase(1.1)
	stop_hiding()


func set_reduced_character_fx(reduced: bool) -> void:
	if is_node_ready():
		character_fx_back.reduced_effects = reduced
		character_fx_front.reduced_effects = reduced


func dash_ratio() -> float:
	return 1.0 - cooldown_remaining / dash_cooldown


func cloak_ratio() -> float:
	return 1.0 - cloak_cooldown_remaining / CLOAK_COOLDOWN


func hide_ratio() -> float:
	return 1.0 - hide_cooldown_remaining / HIDE_COOLDOWN
