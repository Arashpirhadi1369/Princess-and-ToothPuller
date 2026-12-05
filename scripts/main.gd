extends Node2D
## The complete five-chapter adventure: stages, shop, save, story, final crown and polish.

const LEVEL_DATA = preload("res://scripts/level_data.gd")
const PROFILE_SCRIPT = preload("res://scripts/profile.gd")
const ROOM_SCRIPT = preload("res://scripts/room.gd")
const STAR_SCRIPT = preload("res://scripts/star.gd")
const SHIELD_SCRIPT = preload("res://scripts/shield_pickup.gd")
const RELIC_SCRIPT = preload("res://scripts/relic.gd")
const TRAP_SCRIPT = preload("res://scripts/trap.gd")
const FX_SCRIPT = preload("res://scripts/fx.gd")
const SOUND_SCRIPT = preload("res://scripts/sound.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")
const PRINCESS_SCENE = preload("res://scenes/player.tscn")
const CHASER_SCENE = preload("res://scenes/chaser.tscn")

const NEED_STARS: int = 5
const SETTINGS = [
	{"name":"آسان", "time":115.0, "hearts":4, "enemy":0.82, "traps":4},
	{"name":"عادی", "time":95.0, "hearts":3, "enemy":1.0, "traps":3},
	{"name":"سخت", "time":83.0, "hearts":2, "enemy":1.19, "traps":2}
]

enum Mode { MENU, STORY, PLAYING, PAUSED, STAGE_CLEAR, WON, LOST, SHOP }
var game_mode: Mode = Mode.MENU
var difficulty: int = 1
var current_level: int = 0
var chosen_level: int = 0
var stars_found: int = 0
var hearts: int = 3
var max_hearts: int = 3
var time_left: float = 95.0
var total_time: float = 95.0
var traps_left: int = 3
var trap_cooldown: float = 0.0
var run_coins: int = 0
var crown_found: bool = false
var boss_escalated: bool = false
var hazard_damage_cooldown: float = 0.0
var catch_sequence_running: bool = false
var catch_epoch: int = 0
var last_android_back_ms: int = -100000
var coins_picked: int = 0
var traps_triggered: int = 0
var cloaks_used: int = 0
var lost_hits: int = 0
var boss_attack_timer: float = 7.0
var boss_warning_time: float = 0.0
var boss_target: Vector2 = Vector2.ZERO
var last_footstep_noise: float = 0.0
var last_chase_mode: String = "patrol"
var mission_sound_played: bool = false
var stage_data: Dictionary = {}
var room
var princess
var chaser
var ui
var fx
var sounds
var profile
var shield_pickup
var crown
var pickups: Array = []
var coin_pickups: Array = []
var traps: Array = []


func _ready() -> void:
	if OS.has_feature("mobile"):
		Engine.max_fps = 60
	randomize()
	_setup_keyboard()
	profile = PROFILE_SCRIPT.new()
	profile.load_data()
	difficulty = profile.difficulty
	chosen_level = profile.unlocked_level
	stage_data = LEVEL_DATA.get_stage(0)
	room = ROOM_SCRIPT.new()
	room.name = "MagicCastleRoom"
	add_child(room)
	room.configure_level(stage_data)
	shield_pickup = SHIELD_SCRIPT.new()
	shield_pickup.name = "Shield"
	add_child(shield_pickup)
	shield_pickup.visible = false
	princess = PRINCESS_SCENE.instantiate()
	princess.name = "Princess"
	add_child(princess)
	princess.reset_at(Vector2(135,575))
	princess.set_costume(profile.selected_costume)
	princess.dash_started.connect(_on_dash)
	princess.cloak_started.connect(_on_cloak)
	princess.hide_changed.connect(_on_hide_changed)
	chaser = CHASER_SCENE.instantiate()
	chaser.name = "ToothPuller"
	add_child(chaser)
	chaser.reset_at(Vector2(1170,612))
	chaser.setup(princess, room)
	fx = FX_SCRIPT.new()
	fx.name = "SparkleFX"
	fx.low_fx = profile.low_fx
	room.reduced_visual_fx = profile.low_fx
	add_child(fx)
	princess.set_reduced_character_fx(profile.low_fx)
	chaser.set_reduced_character_fx(profile.low_fx)
	sounds = SOUND_SCRIPT.new()
	add_child(sounds)
	sounds.effects_enabled = profile.effects_enabled
	if not profile.music_enabled:
		sounds.toggle_music()
	ui = HUD_SCRIPT.new()
	add_child(ui)
	ui.play_requested.connect(start_game)
	ui.resume_requested.connect(resume_game)
	ui.restart_requested.connect(restart_game)
	ui.pause_requested.connect(toggle_pause)
	ui.difficulty_requested.connect(_on_difficulty)
	ui.music_toggled.connect(_on_music_toggle)
	ui.effects_toggled.connect(_on_effects_toggle)
	ui.level_chosen.connect(_on_level_chosen)
	ui.shop_requested.connect(_open_shop)
	ui.costume_requested.connect(_on_costume)
	ui.menu_requested.connect(_show_main_menu)
	ui.quit_requested.connect(_quit_game)
	ui.low_fx_toggled.connect(_on_low_fx_toggle)
	ui.handedness_toggled.connect(_on_handedness_toggle)
	ui.trail_requested.connect(_on_trail_purchase)
	ui.chosen_level = chosen_level
	ui.set_profile(profile)
	ui.update_audio_buttons(sounds.music_enabled, sounds.effects_enabled)
	ui.show_start()
	_update_hud()


func _setup_keyboard() -> void:
	_bind_keys("move_left", [KEY_A,KEY_LEFT])
	_bind_keys("move_right", [KEY_D,KEY_RIGHT])
	_bind_keys("move_up", [KEY_W,KEY_UP])
	_bind_keys("move_down", [KEY_S,KEY_DOWN])
	_bind_keys("dash", [KEY_SPACE,KEY_SHIFT])
	_bind_keys("cloak", [KEY_Q])
	_bind_keys("hide", [KEY_E])
	_bind_keys("place_trap", [KEY_F])
	_bind_keys("game_pause", [KEY_ESCAPE,KEY_P])
	_bind_keys("game_restart", [KEY_R])
	_bind_keys("game_fullscreen", [KEY_F11])


func _bind_keys(action_name: String, codes: Array[int]) -> void:
	if InputMap.has_action(action_name):
		InputMap.erase_action(action_name)
	InputMap.add_action(action_name)
	for code in codes:
		var ev := InputEventKey.new()
		ev.physical_keycode = code
		InputMap.action_add_event(action_name, ev)


func _clear_collectibles() -> void:
	for item in pickups + coin_pickups:
		if is_instance_valid(item):
			remove_child(item)
			item.queue_free()
	pickups.clear()
	coin_pickups.clear()
	if is_instance_valid(crown):
		remove_child(crown)
		crown.queue_free()
	crown = null
	for trap in traps:
		if is_instance_valid(trap):
			remove_child(trap)
			trap.queue_free()
	traps.clear()


func _prepare_stage(level_index: int) -> void:
	_cancel_catch_sequence()
	current_level = clampi(level_index, 0, LEVEL_DATA.total_stages() - 1)
	stage_data = LEVEL_DATA.get_stage(current_level)
	_clear_collectibles()
	room.configure_level(stage_data)
	for p in stage_data["stars"]:
		var star = STAR_SCRIPT.new()
		star.position = p
		star.name = "Star"
		add_child(star)
		pickups.append(star)
	for p in stage_data["coins"]:
		var coin = RELIC_SCRIPT.new()
		coin.kind = "coin"
		coin.position = p
		coin.name = "Coin"
		add_child(coin)
		coin_pickups.append(coin)
	if stage_data.has("crown"):
		crown = RELIC_SCRIPT.new()
		crown.kind = "crown"
		crown.activated = false
		crown.position = stage_data["crown"]
		crown.name = "RoyalCrown"
		add_child(crown)
	shield_pickup.position = stage_data["shield"]
	shield_pickup.collected = false
	shield_pickup.visible = true
	stars_found = 0
	run_coins = 0
	coins_picked = 0
	traps_triggered = 0
	cloaks_used = 0
	lost_hits = 0
	boss_attack_timer = 7.0
	boss_warning_time = 0.0
	last_footstep_noise = 0.0
	last_chase_mode = "patrol"
	mission_sound_played = false
	room.set_boss_warning(Vector2.ZERO, 0.0, false)
	crown_found = false
	boss_escalated = false
	total_time = float(SETTINGS[difficulty]["time"]) + (3.0 if current_level == 0 else 0.0)
	time_left = total_time
	max_hearts = int(SETTINGS[difficulty]["hearts"])
	hearts = max_hearts
	traps_left = int(SETTINGS[difficulty]["traps"])
	trap_cooldown = 0.0
	hazard_damage_cooldown = 0.0
	catch_sequence_running = false
	fx.clear_fx()
	fx.running = false
	princess.reset_at(stage_data["player"])
	princess.set_costume(profile.selected_costume)
	chaser.reset_at(stage_data["enemy"])
	chaser.setup(princess, room)
	chaser.speed_multiplier = float(SETTINGS[difficulty]["enemy"])
	game_mode = Mode.STORY
	ui.show_story(current_level, str(stage_data["subtitle"]), str(stage_data["story"]))
	_update_hud()


func start_game() -> void:
	match game_mode:
		Mode.MENU:
			_prepare_stage(chosen_level)
		Mode.STORY:
			game_mode = Mode.PLAYING
			_set_world_running(true)
			ui.hide_overlay()
			ui.set_tip("۵ ستاره و سکه‌ها را جمع کن! E مخفی، F تله، Q جادو")
		Mode.STAGE_CLEAR:
			_prepare_stage(current_level + 1)
		Mode.WON:
			_show_main_menu()
		Mode.LOST:
			_prepare_stage(current_level)


func _set_world_running(enabled: bool) -> void:
	princess.active = enabled
	chaser.active = enabled
	fx.running = enabled
	room.set_process(enabled)
	for trap in traps:
		if is_instance_valid(trap):
			trap.set_process(enabled)
	for item in pickups + coin_pickups:
		if is_instance_valid(item):
			item.set_process(enabled)
	if is_instance_valid(crown):
		crown.set_process(enabled)
	shield_pickup.set_process(enabled)


func _process(delta: float) -> void:
	if game_mode != Mode.PLAYING or catch_sequence_running:
		return
	# Poll actions so virtual TouchScreenButtons and keyboard both work.
	if Input.is_action_just_pressed("hide"):
		_try_hide()
	if Input.is_action_just_pressed("place_trap"):
		_place_trap()
	time_left = maxf(0.0, time_left - delta)
	trap_cooldown = maxf(0.0, trap_cooldown - delta)
	hazard_damage_cooldown = maxf(0.0, hazard_damage_cooldown - delta)
	var stage_speed: float = 1.0 + float(current_level) * 0.065
	var boss_speed: float = 1.18 if current_level == 4 and boss_escalated else 1.0
	var low_health_help: float = 0.91 if difficulty < 2 and hearts <= 1 else 1.0
	chaser.speed_multiplier = minf(1.75, float(SETTINGS[difficulty]["enemy"]) * stage_speed * boss_speed * (1.0 + float(stars_found) * 0.032) * low_health_help)
	princess.walking_speed = 147.0 if room.slow_at(princess.global_position) else 242.0
	last_footstep_noise = maxf(0.0, last_footstep_noise - delta)
	if not princess.is_concealed() and princess.velocity.length() > 150.0 and last_footstep_noise <= 0.0:
		chaser.hear_at(princess.global_position, 108.0)
		last_footstep_noise = 0.7
	_tick_boss_attack(delta)
	if chaser.mode == "chase" and last_chase_mode != "chase":
		sounds.cue("spotted")
		fx.text_popup(chaser.global_position + Vector2(0,-58), "دیدمت!",Color("#ffe9b5"))
	last_chase_mode = chaser.mode
	if not mission_sound_played and current_level != 2 and _mission_done():
		mission_sound_played = true
		sounds.cue("mission")
		fx.text_popup(princess.global_position, "مأموریت تکمیل شد!",Color("#aaf6d1"))
	room.nearby_spot = room.find_hiding_spot(princess.global_position)
	if princess.hiding:
		ui.set_action_hint("پنهان هستی! E خروج  |  %.1f ثانیه" % princess.hide_remaining)
	elif room.nearby_spot >= 0 and princess.hide_cooldown_remaining <= 0.0:
		ui.set_action_hint("پناهگاه نزدیک: E برای مخفی‌شدن")
	else:
		ui.set_action_hint("Q جادوی استتار  •  F تله  •  E پنهان‌شدن")
	var trail_colors: Array[Color] = [Color("#ffe69b"), Color("#ff8ad3"), Color("#fce071"), Color("#82ecff")]
	if princess.dash_remaining > 0.0:
		fx.trail(princess.global_position - princess.facing * 17.0, trail_colors[profile.selected_trail])
	elif princess.cloaked and princess.velocity.length_squared() > 100.0:
		fx.trail(princess.global_position, Color("#8eeeff"))
	elif profile.selected_trail > 0 and princess.velocity.length_squared() > 11000.0:
		fx.trail(princess.global_position + Vector2(0, 10),trail_colors[profile.selected_trail])
	if room.hazard_at(princess.global_position) and hazard_damage_cooldown <= 0.0 and princess.invincible <= 0.0 and not princess.is_concealed():
		hazard_damage_cooldown = 2.5
		_on_caught(true)
	if time_left <= 0.0:
		_finish(false)
		return
	_update_hud()


func _physics_process(_delta: float) -> void:
	if game_mode != Mode.PLAYING or catch_sequence_running:
		return
	for star in pickups:
		if not star.collected and princess.global_position.distance_to(star.global_position) < 34.0:
			star.pickup()
			stars_found += 1
			fx.burst(star.global_position, Color("#ffe477"), 24)
			fx.text_popup(star.global_position, "+۱ ⭐")
			sounds.cue("pickup")
			if stars_found >= NEED_STARS:
				if is_instance_valid(crown) and not crown_found:
					crown.activated = true
					ui.set_tip("پنج ستاره! حالا تاج طلایی را در مرکز اتاق بردار!")
				else:
					room.set_exit_open(true)
					ui.set_tip("در جادویی باز شد! برو به بالا سمت راست!")
					fx.burst(room.exit_position, Color("#86ffe5"), 32, 210.0)
			else:
				ui.set_tip("ستاره پیدا شد! سکه‌ها را هم فراموش نکن!")
			if current_level == 4 and stars_found >= 3 and not boss_escalated:
				boss_escalated = true
				ui.set_tip("دندون‌کش سریع‌تر شد! از تله و استتار استفاده کن!")
				fx.burst(chaser.global_position, Color("#ff7290"), 28, 150.0)

	for coin in coin_pickups:
		if not coin.collected and princess.global_position.distance_to(coin.global_position) < 29.0:
			coin.pickup()
			coins_picked += 1
			run_coins += 3
			fx.text_popup(coin.global_position, "+۳ 🪙", Color("#fff3ae"))
			sounds.cue("pickup")

	if is_instance_valid(crown) and crown.activated and not crown.collected and princess.global_position.distance_to(crown.global_position) < 37.0:
		crown.pickup()
		crown_found = true
		room.set_exit_open(true)
		fx.burst(crown.global_position, Color("#ffe478"), 40, 185.0)
		fx.text_popup(crown.global_position, "تاج پس گرفته شد!")
		sounds.cue("win")
		ui.set_tip("آفرین! تاج مال تو شد؛ از در جادویی بیرون برو!")

	if not shield_pickup.collected and princess.global_position.distance_to(shield_pickup.global_position) < 35.0:
		shield_pickup.pickup()
		princess.grant_shield()
		fx.burst(shield_pickup.global_position, Color("#8ef6ff"), 22)
		sounds.cue("shield")
		ui.set_tip("سپر جادویی داری! یک بار از ضربه محافظت می‌شوی.")

	for i in range(traps.size() - 1, -1, -1):
		var trap = traps[i]
		if not is_instance_valid(trap) or not trap.live:
			traps.remove_at(i)
			continue
		if trap.can_trigger(chaser.global_position):
			traps_triggered += 1
			match trap.kind:
				0: chaser.stun(2.7 if difficulty < 2 else 1.9)
				1:
					chaser.stun(0.55)
					chaser.slow(4.5)
				2: chaser.stun(1.9 if difficulty < 2 else 1.3)
			fx.burst(trap.global_position, Color("#ff97cf"), 30, 200.0)
			fx.text_popup(chaser.global_position, trap.get_effect_text())
			sounds.cue("stun")
			trap.consume()
			traps.remove_at(i)
			ui.set_tip("دندون‌کش در تله گیر افتاد!")

	if not princess.is_concealed() and princess.invincible <= 0.0 and chaser.stun_remaining <= 0.0 and princess.global_position.distance_to(chaser.global_position) < 39.0:
		_on_caught(false)

	if stars_found >= NEED_STARS and (not is_instance_valid(crown) or crown_found) and princess.global_position.distance_to(room.exit_position) < 45.0:
		_finish(true)


func _on_caught(hazard: bool) -> void:
	if game_mode != Mode.PLAYING or catch_sequence_running or princess.invincible > 0.0:
		return
	if princess.absorb_hit():
		fx.burst(princess.global_position, Color("#7deafb"), 24)
		sounds.cue("shield")
		ui.set_tip("سپر جادویی نجاتت داد!")
		return
	hearts -= 1
	lost_hits += 1
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(115)
	fx.burst(princess.global_position, Color("#ff88b4"), 24)
	sounds.cue("hurt")
	if hazard:
		if hearts <= 0:
			_finish(false)
		else:
			princess.on_caught()
			ui.set_tip("مراقب باش! زمین جادویی داغ شد!")
			_update_hud()
		return

	# Every tooth-puller catch (even the final life) plays the complete user-supplied laugh.
	# Synchronize the frozen scene and character reactions with the audio duration.
	var laugh_duration: float = maxf(0.1, sounds.cue_duration("evil_laugh"))
	var catch_duration: float = 0.17 + laugh_duration + 0.22
	catch_sequence_running = true
	catch_epoch += 1
	var this_catch: int = catch_epoch
	_set_world_running(false)
	princess.start_caught_showcase(catch_duration)
	chaser.start_tease_showcase(catch_duration)
	fx.running = true
	fx.text_popup(princess.global_position, "آخ!", Color("#ffd4e4"))
	fx.text_popup(chaser.global_position + Vector2(0, -22), "گیرت آوردم!", Color("#fff0ad"))
	ui.set_tip("یوهاهاهاها! دندون‌کش پرنسس را گرفت!")
	_update_hud()
	await get_tree().create_timer(0.17).timeout
	if game_mode != Mode.PLAYING or not catch_sequence_running or this_catch != catch_epoch:
		return
	sounds.cue("evil_laugh")
	fx.text_popup(chaser.global_position + Vector2(0, -64), "یوهاهاهاها!", Color("#ffe79b"))
	var first_part: float = minf(0.9, laugh_duration * 0.38)
	await get_tree().create_timer(first_part).timeout
	if game_mode != Mode.PLAYING or not catch_sequence_running or this_catch != catch_epoch:
		return
	fx.text_popup(princess.global_position + Vector2(0, -56), "اِی وای!", Color("#fff0ff"))
	# Wait for the rest of this exact laugh, then allow a small natural pause.
	await get_tree().create_timer(maxf(0.05, laugh_duration - first_part + 0.22)).timeout
	if game_mode != Mode.PLAYING or not catch_sequence_running or this_catch != catch_epoch:
		return
	catch_sequence_running = false
	if hearts <= 0:
		_finish(false)
	else:
		chaser.reset_at(stage_data["enemy"])
		chaser.active = true
		_set_world_running(true)
		ui.set_tip("دندون‌کش دوباره دنبال توست! مراقب باش!")
		_update_hud()


func _mission_done() -> bool:
	match str(stage_data.get("mission_type", "")):
		"coins": return coins_picked >= int(stage_data.get("mission_target", 6))
		"trap": return traps_triggered >= 1
		"no_hit": return lost_hits == 0
		"cloak": return cloaks_used >= 1
		"crown": return crown_found
	return false


func _calculate_rating(mission_met: bool) -> int:
	var rating: int = 1
	if hearts >= maxi(1, max_hearts - 1):
		rating += 1
	if mission_met and time_left > total_time * 0.30:
		rating += 1
	return clampi(rating, 1, 3)


func _mission_progress() -> String:
	var progress: String = ""
	match str(stage_data.get("mission_type", "")):
		"coins": progress = " (%d/۶)" % mini(coins_picked, 6)
		"trap": progress = " (%d/۱)" % mini(traps_triggered, 1)
		"no_hit": progress = " ✓" if lost_hits == 0 else " ✕"
		"cloak": progress = " ✓" if cloaks_used > 0 else ""
		"crown": progress = " ✓" if crown_found else ""
	return "مأموریت: " + str(stage_data.get("mission", "")) + progress


func _tick_boss_attack(delta: float) -> void:
	if current_level != 4 or not boss_escalated:
		return
	if boss_warning_time > 0.0:
		boss_warning_time -= delta
		room.set_boss_warning(boss_target, 1.0 - maxf(0.0,boss_warning_time)/1.2, true)
		if boss_warning_time <= 0.0:
			room.set_boss_warning(Vector2.ZERO,0.0,false)
			fx.burst(boss_target,Color("#ff6289"),30,140.0)
			sounds.cue("stun")
			if princess.global_position.distance_to(boss_target) < 108.0 and not princess.is_concealed() and princess.invincible <= 0.0:
				_on_caught(true)
			boss_attack_timer = 6.7 if difficulty < 2 else 5.8
	else:
		boss_attack_timer -= delta
		if boss_attack_timer <= 0.0:
			boss_target = princess.global_position
			boss_warning_time = 1.2
			sounds.cue("boss_charge")
			ui.set_tip("موج دندون‌کش! از حلقه قرمز دور شو!")
			room.set_boss_warning(boss_target,0.0,true)


func _on_dash() -> void:
	if game_mode == Mode.PLAYING:
		fx.burst(princess.global_position, Color("#fff6a0"), 9, 95.0)
		sounds.cue("dash")
		chaser.hear_at(princess.global_position, 540.0)


func _on_cloak() -> void:
	if game_mode == Mode.PLAYING:
		fx.burst(princess.global_position, Color("#a0fbff"), 24)
		sounds.cue("cloak")
		cloaks_used += 1
		ui.set_tip("چند ثانیه نامرئی شدی!")


func _on_hide_changed(is_hiding: bool) -> void:
	if is_hiding and game_mode == Mode.PLAYING:
		fx.burst(princess.global_position, Color("#97f8b4"), 14)
		sounds.cue("hide")
		ui.set_tip("هیس! دندون‌کش تو را نمی‌بیند!")


func _try_hide() -> void:
	if princess.hiding:
		princess.stop_hiding()
		ui.set_tip("از پناهگاه بیرون آمدی!")
		return
	if room.find_hiding_spot(princess.global_position) < 0:
		ui.set_tip("برای مخفی‌شدن نزدیک علامت سبز بایست!")
		return
	if not princess.start_hiding():
		ui.set_tip("پناه‌گرفتن هنوز شارژ نشده!")


func _place_trap() -> void:
	if traps_left <= 0:
		ui.set_tip("تله‌ها تمام شده!")
		return
	if trap_cooldown > 0.0 or princess.hiding:
		return
	var trap = TRAP_SCRIPT.new()
	trap.configure((current_level + int(SETTINGS[difficulty]["traps"]) - traps_left) % 3)
	trap.name = "CandyTrap"
	trap.position = princess.global_position
	add_child(trap)
	traps.append(trap)
	traps_left -= 1
	trap_cooldown = 0.85
	fx.burst(trap.global_position, Color("#ffb4d9"), 12)
	sounds.cue("trap")
	if trap.global_position.distance_to(chaser.global_position) < 440.0:
		chaser.lure_to(trap.global_position)
	ui.set_tip("تله %s آماده است؛ از آن فاصله بگیر!" % ["شکلاتی", "چسبناک", "فلش"][trap.kind])
	_update_hud()


func _finish(victory: bool) -> void:
	if game_mode != Mode.PLAYING:
		return
	_set_world_running(false)
	if victory:
		var mission_met: bool = _mission_done()
		var rating: int = _calculate_rating(mission_met)
		var reward: int = profile.complete_stage(current_level, stars_found, run_coins, rating, mission_met)
		princess.celebrate()
		if current_level == LEVEL_DATA.total_stages() - 1:
			game_mode = Mode.WON
		else:
			game_mode = Mode.STAGE_CLEAR
		fx.running = true
		fx.burst(room.exit_position, Color("#ffdb7b"), 36, 220.0)
		sounds.cue("win")
		ui.set_profile(profile)
		ui.show_result(true, current_level, reward, str(stage_data["clear"]), game_mode == Mode.WON, rating, mission_met)
	else:
		game_mode = Mode.LOST
		sounds.cue("lose")
		ui.show_result(false, current_level, run_coins, "دندون‌کش این بار موفق شد؛ دوباره تلاش کن!", false)
	_update_hud()


func toggle_pause() -> void:
	if game_mode == Mode.PLAYING and not catch_sequence_running:
		game_mode = Mode.PAUSED
		_set_world_running(false)
		ui.show_paused()
	elif game_mode == Mode.PAUSED:
		resume_game()


func resume_game() -> void:
	if game_mode != Mode.PAUSED:
		return
	game_mode = Mode.PLAYING
	_set_world_running(true)
	ui.hide_overlay()


func restart_game() -> void:
	_cancel_catch_sequence()
	if game_mode in [Mode.PAUSED, Mode.PLAYING, Mode.LOST, Mode.STORY]:
		_prepare_stage(current_level)


func _on_difficulty(value: int) -> void:
	if game_mode in [Mode.MENU, Mode.STAGE_CLEAR, Mode.WON, Mode.LOST, Mode.SHOP]:
		difficulty = clampi(value, 0, 2)
		profile.difficulty = difficulty
		profile.save_data()
		ui.set_profile(profile)


func _on_level_chosen(value: int) -> void:
	if game_mode == Mode.MENU and value <= profile.unlocked_level:
		chosen_level = value


func _on_music_toggle() -> void:
	sounds.toggle_music()
	profile.music_enabled = sounds.music_enabled
	profile.save_data()
	ui.update_audio_buttons(sounds.music_enabled, sounds.effects_enabled)


func _on_effects_toggle() -> void:
	sounds.toggle_effects()
	profile.effects_enabled = sounds.effects_enabled
	profile.save_data()
	ui.update_audio_buttons(sounds.music_enabled, sounds.effects_enabled)


func _on_low_fx_toggle() -> void:
	profile.low_fx = not profile.low_fx
	fx.low_fx = profile.low_fx
	room.reduced_visual_fx = profile.low_fx
	princess.set_reduced_character_fx(profile.low_fx)
	chaser.set_reduced_character_fx(profile.low_fx)
	profile.save_data()
	ui.set_profile(profile)


func _open_shop() -> void:
	if game_mode == Mode.MENU:
		game_mode = Mode.SHOP
		ui.show_shop()


func _on_costume(costume_id: int) -> void:
	if game_mode != Mode.SHOP:
		return
	var feedback: String = profile.buy_or_equip(costume_id)
	princess.set_costume(profile.selected_costume)
	ui.set_profile(profile)
	ui.set_shop_message(feedback)


func _on_trail_purchase(trail_id: int) -> void:
	if game_mode != Mode.SHOP:
		return
	var feedback: String = profile.buy_or_equip_trail(trail_id)
	ui.set_profile(profile)
	ui.set_shop_message(feedback)


func _on_handedness_toggle() -> void:
	if game_mode not in [Mode.MENU, Mode.PAUSED]:
		return
	profile.touch_left_handed = not profile.touch_left_handed
	profile.save_data()
	ui.apply_touch_layout(profile.touch_left_handed)


func _show_main_menu() -> void:
	_cancel_catch_sequence()
	_set_world_running(false)
	game_mode = Mode.MENU
	chosen_level = profile.unlocked_level
	ui.chosen_level = chosen_level
	ui.set_profile(profile)
	ui.show_start()


func _quit_game() -> void:
	_cancel_catch_sequence()
	if profile != null:
		profile.save_data()
	get_tree().quit()


func _update_hud() -> void:
	if ui == null:
		return
	ui.update_values(stars_found, NEED_STARS, hearts, max_hearts, time_left, princess.dash_ratio(), current_level, profile.coins, run_coins, crown_found)
	ui.update_abilities(traps_left, princess.hide_ratio(), princess.cloak_ratio(), princess.hiding, princess.hide_remaining, princess.cloaked, princess.cloak_remaining, princess.shield_hits)
	ui.update_touch_cooldowns(princess.dash_ratio(), princess.hide_ratio(), princess.cloak_ratio(), traps_left)
	ui.set_mission(_mission_progress() if game_mode in [Mode.PLAYING,Mode.PAUSED,Mode.STORY] else "")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if event.is_action_pressed("game_fullscreen"):
		var window_mode: int = DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if window_mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("game_pause"):
		if OS.has_feature("mobile"):
			_on_android_back()
		else:
			toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("game_restart") and game_mode in [Mode.PLAYING, Mode.PAUSED, Mode.LOST]:
		restart_game()
		get_viewport().set_input_as_handled()


func _cancel_catch_sequence() -> void:
	# Invalidate outstanding await continuations before switching screens/stages.
	catch_epoch += 1
	catch_sequence_running = false


func _on_android_back() -> void:
	# Android may send both a key and WM event for the same Back press.
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - last_android_back_ms < 350:
		return
	last_android_back_ms = now_ms
	if ui != null and ui.overlay_mode == "quit":
		ui.cancel_quit_confirmation()
		return
	match game_mode:
		Mode.PLAYING:
			if not catch_sequence_running:
				toggle_pause()
		Mode.PAUSED:
			resume_game()
		Mode.STORY, Mode.SHOP, Mode.STAGE_CLEAR, Mode.WON, Mode.LOST:
			_show_main_menu()
		Mode.MENU:
			ui.show_quit_confirmation()


func _pause_for_background() -> void:
	if game_mode != Mode.PLAYING or ui == null:
		return
	if catch_sequence_running:
		_cancel_catch_sequence()
		chaser.reset_at(stage_data["enemy"])
		princess.invincible = maxf(princess.invincible, 2.0)
	game_mode = Mode.PAUSED
	_set_world_running(false)
	ui.show_paused()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_android_back()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if profile != null:
			profile.save_data()
		if sounds != null:
			sounds.set_backgrounded(true)
		_pause_for_background()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if sounds != null:
			sounds.set_backgrounded(false)
