extends CanvasLayer
## Persian HUD, story panels, stage selector, results and persistent cosmetic shop.

signal play_requested
signal resume_requested
signal restart_requested
signal pause_requested
signal difficulty_requested(level: int)
signal level_chosen(level: int)
signal music_toggled
signal effects_toggled
signal low_fx_toggled
signal shop_requested
signal costume_requested(costume_id: int)
signal handedness_toggled
signal trail_requested(trail_id: int)
signal shop_tab_requested(tab: int)
signal menu_requested
signal quit_requested

var hud_root: Control
var overlay: Control
var card: Panel
var princess_image: TextureRect
var chaser_image: TextureRect
var title_label: Label
var chapter_label: Label
var description_label: Label
var hint_label: Label
var primary_button: Button
var secondary_button: Button
var shop_button: Button
var stars_label: Label
var hearts_label: Label
var clock_label: Label
var dash_label: Label
var stage_label: Label
var money_label: Label
var status_label: Label
var action_label: Label
var abilities_label: Label
var difficulty_label: Label
var stage_picker_label: Label
var diff_buttons: Array[Button] = []
var stage_buttons: Array[Button] = []
var costume_buttons: Array[Button] = []
var music_button: Button
var effects_button: Button
var fx_button: Button
var overlay_mode: String = "start"
var quit_return_mode: String = "start"
var chosen_difficulty: int = 1
var chosen_level: int = 0
var unlocked_level: int = 0
var best_rating: Array[int] = [0,0,0,0,0]
var bank_coins: int = 0
var selected_costume: int = 0
var owned_costumes: Array[bool] = [true,false,false,false]
var low_fx: bool = false
var shop_message: String = ""
var touch_left_handed: bool = false
var touch_controls: Control
var joystick
var touch_buttons: Array[TouchScreenButton] = []
var touch_meter
var mission_label: Label
var handed_button: Button
var quit_button: Button
var shop_tab: int = 0
var stage_thumbnails: Array[TextureRect] = []
var stage_captions: Array[Label] = []
var shop_previews: Array[TextureRect] = []
var shop_names: Array[Label] = []
var menu_background: TextureRect
var menu_soft_veil: ColorRect
var main_menu_skin
var main_menu_layer: CanvasLayer
var main_music_on: bool = true
var main_effects_on: bool = true
var trail_tab_buttons: Array[Button] = []
var selected_trail: int = 0
var owned_trails: Array[bool] = [true,false,false,false]
const TRAIL_NAMES = ["معمولی", "رنگین‌کمان", "ستاره‌ای", "یخی"]
const TRAIL_COSTS = [0,55,90,130]
const COSTUME_TEXTURES = [
	preload("res://art/princess.png"),
	preload("res://art/princess_costume_1.png"),
	preload("res://art/princess_costume_2.png"),
	preload("res://art/princess_costume_3.png")
]
const COSTS = [0,35,75,120]
const COSTUME_NAMES = ["کلاسیک", "بهاری", "طلایی", "ستاره‌ای"]
const MENU_SKIN_SCRIPT = preload("res://scripts/menu_skin.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
const TOUCH_METER_SCRIPT = preload("res://scripts/touch_meter.gd")
const STAGE_NAMES = ["اتاق پرنسس", "باغ آب‌نباتی", "کتابخانه اسرار", "تالار آینه", "قلعه دندون‌کش"]
const STAGE_TEXTURES = [
	preload("res://art/ui_v25/stage_1.png"),
	preload("res://art/ui_v25/stage_2.png"),
	preload("res://art/ui_v25/stage_3.png"),
	preload("res://art/ui_v25/stage_4.png"),
	preload("res://art/ui_v25/stage_5.png")
]
const COSTUME_PREVIEWS = [
	preload("res://art/ui_v25/costume_0.png"),
	preload("res://art/ui_v25/costume_1.png"),
	preload("res://art/ui_v25/costume_2.png"),
	preload("res://art/ui_v25/costume_3.png")
]
const TRAIL_PREVIEWS = [
	preload("res://art/ui_v25/trail_0.png"),
	preload("res://art/ui_v25/trail_1.png"),
	preload("res://art/ui_v25/trail_2.png"),
	preload("res://art/ui_v25/trail_3.png")
]


func _ready() -> void:
	_build_hud()
	_build_touch_controls()
	_build_overlay()
	show_start()


func _make_style(bg: Color, border: Color, corner: int = 15) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(corner)
	return style


func _make_label(parent: Node, value: String, bounds: Rect2, font_size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = value
	label.position = bounds.position
	label.size = bounds.size
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_direction = Control.TEXT_DIRECTION_RTL
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label


func _make_button(parent: Node, value: String, bounds: Rect2, accent: bool = true, font_size: int = 19) -> Button:
	var button := Button.new()
	button.text = value
	button.position = bounds.position
	button.size = bounds.size
	button.text_direction = Control.TEXT_DIRECTION_RTL
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#3b2752") if accent else Color("#fff8ff"))
	button.add_theme_color_override("font_hover_color", Color("#2b1849"))
	button.add_theme_stylebox_override("normal", _make_style(Color("#ffe6a1") if accent else Color("#956eb6"), Color("#b977b5")))
	button.add_theme_stylebox_override("hover", _make_style(Color("#ffefc3") if accent else Color("#c39dd9"), Color("#d7a8ce")))
	button.add_theme_stylebox_override("pressed", _make_style(Color("#ecc475") if accent else Color("#775593"), Color("#a56f9f")))
	parent.add_child(button)
	return button


func _build_hud() -> void:
	hud_root = Control.new()
	hud_root.name = "HUD"
	hud_root.size = Vector2(1280,720)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans Arabic", "Noto Naskh Arabic", "Tahoma", "Segoe UI", "Arial"])
	theme.default_font = font
	theme.default_font_size = 18
	hud_root.theme = theme
	add_child(hud_root)

	var header := Panel.new()
	header.position = Vector2(17,8)
	header.size = Vector2(1246,67)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_stylebox_override("panel", _make_style(Color("#6a4596"), Color("#ffd7ee"), 22))
	hud_root.add_child(header)
	stars_label = _make_label(header,"⭐ ۰/۵",Rect2(12,9,143,46),21,Color("#ffe79b"))
	hearts_label = _make_label(header,"♥ ♥ ♥",Rect2(153,9,170,46),21,Color("#ffd6ef"))
	clock_label = _make_label(header,"زمان: ۹۵",Rect2(325,9,146,46),22,Color.WHITE)
	dash_label = _make_label(header,"دَش: آماده",Rect2(475,9,153,46),18,Color("#baf9e3"))
	money_label = _make_label(header,"سکه: ۰",Rect2(642,9,183,46),18,Color("#ffe59b"))
	stage_label = _make_label(header,"مرحله ۱ از ۵",Rect2(819,9,312,46),23,Color("#fff0ba"))
	var pause_button: Button = _make_button(header,"Ⅱ",Rect2(1146,10,76,47),false,25)
	pause_button.pressed.connect(_on_pause_button)

	var details := Panel.new()
	details.position = Vector2(22,82)
	details.size = Vector2(1236,34)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_theme_stylebox_override("panel", _make_style(Color(0.42,0.23,0.58,0.96), Color("#e4bee9"), 10))
	hud_root.add_child(details)
	action_label = _make_label(details,"E پنهان   •   F تله   •   Q جادو",Rect2(16,3,570,26),15,Color("#d3ffc6"))
	abilities_label = _make_label(details,"تله: ۳   •   پناه: آماده   •   جادو: آماده",Rect2(596,3,613,26),15,Color("#fff5dc"))

	var footer := Panel.new()
	footer.position = Vector2(139,684)
	footer.size = Vector2(1002,31)
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_theme_stylebox_override("panel", _make_style(Color(0.44,0.20,0.57,0.93),Color("#e0b6e0"),12))
	hud_root.add_child(footer)
	status_label = _make_label(footer,"ستاره‌ها را پیدا کن!",Rect2(9,1,982,28),18,Color("#fff7eb"))
	mission_label = _make_label(hud_root,"",Rect2(336,646,630,28),16,Color("#7c3e7f"))
	mission_label.add_theme_color_override("font_shadow_color", Color("#fff9ee"))
	mission_label.add_theme_constant_override("shadow_offset_y", 1)


func _build_touch_controls() -> void:
	touch_controls = Control.new()
	touch_controls.name = "MobileTouchControls"
	touch_controls.size = Vector2(1280.0,720.0)
	touch_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(touch_controls)
	joystick = JOYSTICK_SCRIPT.new()
	joystick.name = "AnalogJoystick"
	touch_controls.add_child(joystick)
	var actions: Array = [
		["trap", "place_trap"], ["cloak", "cloak"],
		["hide", "hide"], ["dash", "dash"]
	]
	for pair in actions:
		var b := TouchScreenButton.new()
		b.name = "Touch_" + str(pair[0])
		b.action = str(pair[1])
		b.scale = Vector2(0.86,0.86)
		b.texture_normal = load("res://art/touch/%s.png" % str(pair[0]))
		b.texture_pressed = load("res://art/touch/%s_pressed.png" % str(pair[0]))
		b.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
		touch_controls.add_child(b)
		touch_buttons.append(b)
	touch_meter = TOUCH_METER_SCRIPT.new()
	touch_controls.add_child(touch_meter)
	apply_touch_layout(false)

func apply_touch_layout(swap_hands: bool) -> void:
	touch_left_handed = swap_hands
	if joystick == null:
		return
	joystick.position = Vector2(1028, 470) if swap_hands else Vector2(26, 470)
	var points: Array[Vector2] = []
	for i in range(touch_buttons.size()):
		var b: TouchScreenButton = touch_buttons[i]
		b.position = Vector2(45 if swap_hands else 1148, 377 + 84*i)
		points.append(b.position + Vector2(41,41))
	touch_meter.set_positions(points)
	if handed_button != null:
		handed_button.text = "جوی‌استیک: راست" if swap_hands else "جوی‌استیک: چپ"
	_sync_reference_menu()

func set_touch_enabled(value: bool) -> void:
	if touch_controls != null:
		touch_controls.visible = value
	if joystick != null:
		joystick.set_enabled(value)

func update_touch_cooldowns(dash_ready: float, hide_ready: float, cloak_ready: float, traps: int) -> void:
	if touch_meter != null:
		touch_meter.set_values(dash_ready, hide_ready, cloak_ready, traps)

func set_mission(value: String) -> void:
	if mission_label != null:
		mission_label.text = value


func _build_overlay() -> void:
	overlay = Control.new()
	overlay.name = "MenuAndShop"
	overlay.size = Vector2(1280, 720)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	hud_root.add_child(overlay)

	menu_background = TextureRect.new()
	menu_background.name = "FairytaleGardenBackdrop"
	menu_background.texture = preload("res://art/ui_v25/menu_backdrop.jpg")
	menu_background.position = Vector2.ZERO
	menu_background.size = Vector2(1280, 720)
	menu_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_background.stretch_mode = TextureRect.STRETCH_SCALE
	menu_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(menu_background)

	menu_soft_veil = ColorRect.new()
	menu_soft_veil.name = "BackdropSoftVeil"
	menu_soft_veil.color = Color(0.37, 0.17, 0.47, 0.17)
	menu_soft_veil.size = Vector2(1280, 720)
	menu_soft_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(menu_soft_veil)

	card = Panel.new()
	card.position = Vector2(130, 36)
	card.size = Vector2(1020, 645)
	card.add_theme_stylebox_override("panel", _make_style(Color("#fff5fa"), Color("#e7b1e2"), 30))
	overlay.add_child(card)

	var art_frame: TextureRect = TextureRect.new()
	art_frame.name = "FairytaleMenuFrame"
	art_frame.texture = preload("res://art/ui_v25/menu_frame.png")
	art_frame.size = Vector2(1020, 640)
	art_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_frame.stretch_mode = TextureRect.STRETCH_SCALE
	art_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(art_frame)

	princess_image = TextureRect.new()
	princess_image.name = "PrincessPortrait"
	princess_image.texture = preload("res://art/princess.png")
	princess_image.position = Vector2(27, 127)
	princess_image.size = Vector2(181, 168)
	princess_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	princess_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(princess_image)
	chaser_image = TextureRect.new()
	chaser_image.name = "ToothPullerPortrait"
	chaser_image.texture = preload("res://art/tooth_puller.png")
	chaser_image.position = Vector2(813, 129)
	chaser_image.size = Vector2(180, 165)
	chaser_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	chaser_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(chaser_image)
	title_label = _make_label(card, "Princess & ToothPuller", Rect2(175, 19, 670, 60), 33, Color("#fff1fe"))
	title_label.add_theme_color_override("font_shadow_color", Color("#582d7e"))
	title_label.add_theme_constant_override("shadow_offset_y", 3)
	chapter_label = _make_label(card, "A five-stage fairytale chase", Rect2(178, 86, 670, 34), 20, Color("#904c9f"))
	description_label = _make_label(card, "", Rect2(185, 132, 651, 118), 18, Color("#6c467d"))
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label = _make_label(card, "", Rect2(170, 258, 680, 28), 14, Color("#99689f"))
	stage_picker_label = _make_label(card, "انتخاب مرحله", Rect2(105, 286, 812, 29), 18, Color("#884b94"))

	for i in range(5):
		var xx: float = 111.0 + 163.0 * float(i)
		var thumb: TextureRect = TextureRect.new()
		thumb.name = "StageThumbnail_%d" % (i + 1)
		thumb.texture = STAGE_TEXTURES[i]
		thumb.position = Vector2(xx + 4, 321)
		thumb.size = Vector2(145, 92)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_SCALE
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(thumb)
		stage_thumbnails.append(thumb)
		var stage_button: Button = _make_button(card, "", Rect2(xx, 317, 153, 100), false, 15)
		stage_button.name = "Stage_%d" % (i + 1)
		stage_button.pressed.connect(_on_stage_button.bind(i))
		stage_buttons.append(stage_button)
		var caption: Label = _make_label(stage_button, "", Rect2(6, 70, 141, 24), 13, Color.WHITE)
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.add_theme_color_override("font_shadow_color", Color(0.18, 0.08, 0.26, 0.94))
		caption.add_theme_constant_override("shadow_offset_y", 2)
		stage_captions.append(caption)

	difficulty_label = _make_label(card, "درجه سختی", Rect2(147, 444, 150, 37), 17, Color("#814c91"))
	for i in range(3):
		var difficulty_button: Button = _make_button(card, ["آسان", "عادی", "سخت"][i], Rect2(304.0 + 132.0 * i, 443, 121, 36), false, 17)
		difficulty_button.pressed.connect(_on_difficulty.bind(i))
		diff_buttons.append(difficulty_button)
	primary_button = _make_button(card, "شروع بازی", Rect2(395, 487, 230, 56), true, 23)
	primary_button.pressed.connect(_on_primary)
	secondary_button = _make_button(card, "بازگشت", Rect2(400, 549, 220, 44), false, 17)
	secondary_button.pressed.connect(_on_secondary)
	shop_button = _make_button(card, "فروشگاه", Rect2(178, 557, 152, 41), false, 16)
	shop_button.pressed.connect(_on_shop_button)
	music_button = _make_button(card, "موسیقی: روشن", Rect2(339, 557, 125, 41), false, 13)
	music_button.pressed.connect(func(): music_toggled.emit())
	effects_button = _make_button(card, "صدا: روشن", Rect2(471, 557, 122, 41), false, 13)
	effects_button.pressed.connect(func(): effects_toggled.emit())
	fx_button = _make_button(card, "افکت: کامل", Rect2(600, 557, 118, 41), false, 13)
	fx_button.pressed.connect(func(): low_fx_toggled.emit())
	handed_button = _make_button(card, "جوی‌استیک: چپ", Rect2(725, 557, 152, 41), false, 13)
	handed_button.pressed.connect(func(): handedness_toggled.emit())
	quit_button = _make_button(card, "خروج", Rect2(885, 557, 105, 41), false, 16)
	quit_button.pressed.connect(_on_quit_button)

	for i in range(2):
		var tab_button: Button = _make_button(card, "لباس‌های پرنسس" if i == 0 else "ردپاهای جادویی", Rect2(312 + 204 * i, 284, 192, 40), false, 16)
		tab_button.pressed.connect(_on_shop_tab.bind(i))
		trail_tab_buttons.append(tab_button)

	for i in range(4):
		var xx: float = 37 + 242 * i
		var preview: TextureRect = TextureRect.new()
		preview.name = "ShopPreview_%d" % i
		preview.texture = COSTUME_PREVIEWS[i]
		preview.position = Vector2(xx, 334)
		preview.size = Vector2(220, 128)
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_SCALE
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(preview)
		shop_previews.append(preview)
		var name_label: Label = _make_label(card, "", Rect2(xx, 449, 220, 29), 16, Color("#6c4685"))
		shop_names.append(name_label)
		var buy_button: Button = _make_button(card, "", Rect2(xx, 480, 220, 51), false, 15)
		buy_button.pressed.connect(_on_costume_button.bind(i))
		costume_buttons.append(buy_button)

	_refresh_difficulty_buttons()
	_refresh_stage_buttons()
	_refresh_costumes()

	# v2.8: all main-menu widgets are true Godot controls.
	# The old panel is retained only for shop/pause/story/results.
	main_menu_layer = CanvasLayer.new()
	main_menu_layer.name = "InteractiveMainMenuCanvas"
	main_menu_layer.layer = 20
	add_child(main_menu_layer)
	main_menu_skin = MENU_SKIN_SCRIPT.new()
	main_menu_skin.name = "NativeInteractiveMainMenu"
	main_menu_layer.add_child(main_menu_skin)
	main_menu_skin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_menu_skin.stage_pressed.connect(_on_stage_button)
	main_menu_skin.difficulty_pressed.connect(_on_difficulty)
	main_menu_skin.start_pressed.connect(_on_primary)
	main_menu_skin.shop_pressed.connect(_on_shop_button)
	main_menu_skin.effects_pressed.connect(func() -> void: effects_toggled.emit())
	main_menu_skin.music_pressed.connect(func() -> void: music_toggled.emit())
	main_menu_skin.low_fx_pressed.connect(func() -> void: low_fx_toggled.emit())
	main_menu_skin.handedness_pressed.connect(func() -> void: handedness_toggled.emit())
	main_menu_skin.quit_pressed.connect(_on_quit_button)


func _set_reference_menu(show_reference: bool) -> void:
	# Independent canvas: the original shop/pause/story panel is hidden on Start.
	# Visible buttons and pictures are controlled by menu_skin.gd.
	if card != null:
		card.visible = not show_reference
	if menu_background != null:
		menu_background.visible = not show_reference
	if menu_soft_veil != null:
		menu_soft_veil.visible = not show_reference
	if main_menu_layer != null:
		main_menu_layer.visible = show_reference
	if main_menu_skin != null:
		main_menu_skin.visible = show_reference
		if show_reference:
			main_menu_skin.close_dialog()
			_sync_reference_menu()


func _sync_reference_menu() -> void:
	if main_menu_skin == null:
		return
	main_menu_skin.set_game_state(unlocked_level, chosen_level, chosen_difficulty, bank_coins, best_rating, owned_costumes, owned_trails)
	main_menu_skin.set_sound_state(main_music_on, main_effects_on, low_fx, touch_left_handed)


func set_profile(data) -> void:
	bank_coins = data.coins
	unlocked_level = data.unlocked_level
	selected_costume = data.selected_costume
	chosen_difficulty = data.difficulty
	owned_costumes = data.owned_costumes.duplicate()
	best_rating = data.best_rating.duplicate()
	selected_trail = data.selected_trail
	owned_trails = data.owned_trails.duplicate()
	apply_touch_layout(data.touch_left_handed)
	princess_image.texture = COSTUME_TEXTURES[selected_costume]
	low_fx = data.low_fx
	fx_button.text = "افکت: سبک" if low_fx else "افکت: کامل"
	_refresh_difficulty_buttons()
	_refresh_stage_buttons()
	_refresh_costumes()
	_sync_reference_menu()


func update_values(stars: int, needed: int, hearts: int, max_hearts: int, time_remaining: float, dash_ready: float, level_index: int, saved_coins: int, stage_coins: int, crown_found: bool) -> void:
	stars_label.text = "ستاره: %d/%d" % [stars,needed]
	var heart_text := ""
	for i in range(max_hearts):
		heart_text += "♥ " if i < hearts else "♡ "
	hearts_label.text = "جون: " + heart_text
	clock_label.text = "زمان: %d" % int(ceilf(time_remaining))
	dash_label.text = "دَش: آماده" if dash_ready >= 0.99 else "دَش: %d%%" % int(dash_ready * 100.0)
	money_label.text = "سکه: %d (+%d)" % [saved_coins,stage_coins]
	stage_label.text = "مرحله %d/۵%s" % [level_index + 1, " • تاج ✓" if crown_found else ""]
	clock_label.add_theme_color_override("font_color",Color("#ff9bb4") if time_remaining < 16.0 else Color.WHITE)


func update_abilities(traps_left: int, hide_ratio: float, cloak_ratio: float, is_hiding: bool, hide_time: float, is_cloaked: bool, cloak_time: float, shield_hits: int) -> void:
	var h: String = "%.0f ثانیه" % hide_time if is_hiding else ("آماده" if hide_ratio >= 0.99 else "%d%%" % int(hide_ratio * 100.0))
	var c: String = "%.0f ثانیه" % cloak_time if is_cloaked else ("آماده" if cloak_ratio >= 0.99 else "%d%%" % int(cloak_ratio * 100.0))
	abilities_label.text = "تله: %d   •   پناه: %s   •   جادو: %s%s" % [traps_left,h,c,"   •   سپر ✓" if shield_hits > 0 else ""]


func set_tip(message: String) -> void:
	status_label.text = message


func set_action_hint(message: String) -> void:
	action_label.text = message


func update_audio_buttons(music_on: bool, effects_on: bool) -> void:
	music_button.text = "موسیقی: روشن" if music_on else "موسیقی: خاموش"
	effects_button.text = "صدا: روشن" if effects_on else "صدا: خاموش"
	main_music_on = music_on
	main_effects_on = effects_on
	_sync_reference_menu()


func _set_common_controls(show_choices: bool, show_audio: bool) -> void:
	for button in stage_buttons:
		button.visible = show_choices
	for thumb in stage_thumbnails:
		thumb.visible = show_choices
	for b in diff_buttons:
		b.visible = show_choices
	stage_picker_label.visible = show_choices
	difficulty_label.visible = show_choices
	music_button.visible = show_audio
	effects_button.visible = show_audio
	fx_button.visible = show_audio
	for b in costume_buttons:
		b.visible = false
	for icon in shop_previews:
		icon.visible = false
	for name_label in shop_names:
		name_label.visible = false
	for b in trail_tab_buttons:
		b.visible = false
	handed_button.visible = false
	quit_button.visible = false
	princess_image.visible = true
	princess_image.position = Vector2(27, 127)
	princess_image.size = Vector2(181, 168)
	chaser_image.visible = true
	secondary_button.visible = true
	secondary_button.position = Vector2(400, 549)
	secondary_button.size = Vector2(220, 44)
	shop_button.visible = false
	primary_button.visible = true
	primary_button.position = Vector2(395, 487)
	primary_button.size = Vector2(230, 56)


func show_start() -> void:
	overlay_mode = "start"
	overlay.visible = true
	_set_reference_menu(true)
	set_touch_enabled(false)
	_set_common_controls(true,true)
	title_label.text = "Princess & ToothPuller"
	chapter_label.text = "A five-stage fairytale chase"
	description_label.text = "در قصر جادویی پنج ستاره پیدا کن و از دندون‌کش فرار کن!\nسکه جمع کن، لباس تازه بخر و تاج پرنسس را پس بگیر."
	hint_label.text = "حرکت: WASD  •  دَش: Space  •  پناه: E  •  تله: F  •  جادو: Q"
	primary_button.text = "شروع ماجراجویی"
	shop_button.visible = true
	shop_button.text = "فروشگاه"
	shop_button.position = Vector2(178, 557)
	shop_button.size = Vector2(152, 41)
	music_button.position = Vector2(339, 557)
	music_button.size = Vector2(125, 41)
	effects_button.position = Vector2(471, 557)
	effects_button.size = Vector2(122, 41)
	fx_button.position = Vector2(600, 557)
	fx_button.size = Vector2(118, 41)
	handed_button.position = Vector2(725, 557)
	handed_button.size = Vector2(152, 41)
	quit_button.position = Vector2(885, 557)
	quit_button.size = Vector2(105, 41)
	secondary_button.visible = false
	_refresh_stage_buttons()
	handed_button.visible = true
	quit_button.visible = true


func show_story(level: int, subtitle: String, story: String) -> void:
	overlay_mode = "story"
	overlay.visible = true
	_set_reference_menu(false)
	set_touch_enabled(false)
	_set_common_controls(false,false)
	title_label.text = "Princess & ToothPuller"
	chapter_label.text = subtitle
	description_label.text = story
	hint_label.text = "مرحله %d از ۵  •  پنج ستاره برای بازشدن در" % (level + 1)
	primary_button.text = "بزن بریم!"
	secondary_button.text = "بازگشت به منو"
	shop_button.visible = false
	if quit_button != null:
		quit_button.visible = false


func show_paused() -> void:
	overlay_mode = "pause"
	overlay.visible = true
	_set_reference_menu(false)
	set_touch_enabled(false)
	_set_common_controls(false,true)
	title_label.text = "یه استراحت کوچولو!"
	chapter_label.text = "بازی متوقف شد"
	description_label.text = "پشت حلقه‌های سبز با E مخفی شو.\nبا F دندون‌کش را در تله بنداز.\nبا Q برای چند ثانیه نامرئی شو.\n\nبعد از جمع‌آوری ستاره‌ها به در برس!"
	hint_label.text = "F11: تمام‌صفحه  •  R: شروع دوباره"
	primary_button.text = "ادامه بازی"
	secondary_button.text = "شروع دوباره"
	shop_button.visible = true
	shop_button.text = "منوی اصلی"
	secondary_button.position = Vector2(37, 555)
	secondary_button.size = Vector2(141, 43)
	shop_button.position = Vector2(189, 555)
	shop_button.size = Vector2(147, 43)
	music_button.position = Vector2(347, 555)
	music_button.size = Vector2(117, 43)
	effects_button.position = Vector2(475, 555)
	effects_button.size = Vector2(112, 43)
	fx_button.position = Vector2(598, 555)
	fx_button.size = Vector2(111, 43)
	handed_button.position = Vector2(720, 555)
	handed_button.size = Vector2(150, 43)
	quit_button.position = Vector2(880, 555)
	quit_button.size = Vector2(102, 43)
	handed_button.visible = true
	quit_button.visible = true


func show_result(won: bool, level: int, reward: int, message: String, finished_game: bool, rating: int = 0, mission_met: bool = false) -> void:
	overlay_mode = "win" if finished_game else ("clear" if won else "lose")
	overlay.visible = true
	_set_reference_menu(false)
	set_touch_enabled(false)
	_set_common_controls(false,false)
	title_label.text = "پایان خوش! 👑" if finished_game else ("مرحله تمام شد!" if won else "دندون‌کش رسید!")
	chapter_label.text = "پایان داستان" if finished_game else "مرحله %d از ۵" % (level + 1)
	if won:
		description_label.text = "%s\n\nجایزه: %d سکه به کیف پول اضافه شد!" % [message,reward]
		hint_label.text = "امتیاز: %s   •   مأموریت: %s" % ["★".repeat(rating),"✓ تکمیل شد" if mission_met else "تکمیل نشد"]
	else:
		description_label.text = "%s\n\nاین بار سکه‌های مرحله ثبت نشدند.\nدوباره تلاش کن!" % message
		hint_label.text = "سکه‌های ذخیره‌شده: %d" % bank_coins
	primary_button.text = "برگشت به منو" if finished_game else ("مرحله بعد" if won else "تلاش دوباره")
	secondary_button.text = "منوی اصلی"
	if quit_button != null:
		quit_button.visible = false


func show_shop() -> void:
	overlay_mode = "shop"
	overlay.visible = true
	_set_reference_menu(false)
	set_touch_enabled(false)
	_set_common_controls(false, false)
	princess_image.visible = true
	princess_image.position = Vector2(824, 122)
	princess_image.size = Vector2(167, 152)
	chaser_image.visible = false
	for b in costume_buttons:
		b.visible = true
	for icon in shop_previews:
		icon.visible = true
	for name_label in shop_names:
		name_label.visible = true
	for b in trail_tab_buttons:
		b.visible = true
	title_label.text = "فروشگاه جادویی"
	chapter_label.text = "کیف سکه: %d  |  لباس: %s  |  ردپا: %s" % [bank_coins, COSTUME_NAMES[selected_costume], TRAIL_NAMES[selected_trail]]
	description_label.text = "لباس و ردپای دلخواهت را انتخاب کن.\nچهره پرنسس همیشه همان چهره اصلی می‌ماند."
	hint_label.text = shop_message if shop_message != "" else "موارد قفل را با سکه باز کن؛ خریدها برای همیشه ذخیره می‌شوند."
	primary_button.visible = false
	secondary_button.text = "بازگشت به منو"
	secondary_button.position = Vector2(402, 555)
	secondary_button.size = Vector2(215, 46)
	_refresh_costumes()


func set_shop_message(value: String) -> void:
	shop_message = value
	if overlay_mode == "shop":
		show_shop()


func hide_overlay() -> void:
	overlay.visible = false
	set_touch_enabled(true)


func _refresh_difficulty_buttons() -> void:
	for i in range(diff_buttons.size()):
		var b: Button = diff_buttons[i]
		var selected: bool = i == chosen_difficulty
		b.add_theme_stylebox_override("normal", _make_style(Color("#6bbf9f") if selected else Color("#946cbd"), Color("#ffeeaa") if selected else Color("#d6b2e8"), 12))
		b.add_theme_color_override("font_color", Color.WHITE)
		b.text = ["آسان", "عادی", "سخت"][i]


func _refresh_stage_buttons() -> void:
	for i in range(stage_buttons.size()):
		var b: Button = stage_buttons[i]
		var thumb: TextureRect = stage_thumbnails[i]
		var caption: Label = stage_captions[i]
		var locked: bool = i > unlocked_level
		var selected: bool = i == chosen_level and not locked
		b.disabled = locked
		b.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN if locked else Control.CURSOR_POINTING_HAND
		thumb.modulate = Color(0.53, 0.52, 0.63, 0.89) if locked else Color.WHITE
		var border: Color = Color("#ffde84") if selected else (Color("#b7a1bf") if locked else Color("#edd2f6"))
		var fill: Color = Color(1.0, 1.0, 1.0, 0.02) if not locked else Color(0.18, 0.13, 0.27, 0.30)
		b.add_theme_stylebox_override("normal", _make_style(fill, border, 18))
		b.add_theme_stylebox_override("disabled", _make_style(Color(0.12, 0.10, 0.18, 0.18), border, 18))
		b.add_theme_stylebox_override("hover", _make_style(Color(1.0, 1.0, 1.0, 0.08), Color("#fff0b7"), 18))
		b.add_theme_stylebox_override("pressed", _make_style(Color(1.0, 1.0, 1.0, 0.14), Color("#ffe284"), 18))
		var stars: String = "★".repeat(best_rating[i]) + "☆".repeat(3 - best_rating[i])
		caption.text = "🔒 %s" % STAGE_NAMES[i] if locked else ("%d) %s • %s" % [i + 1, STAGE_NAMES[i], stars])
		caption.add_theme_color_override("font_color", Color("#ffe697") if selected else Color.WHITE)
	stage_picker_label.text = "مرحله انتخاب‌شده: %s" % STAGE_NAMES[clampi(chosen_level, 0, 4)]


func _refresh_costumes() -> void:
	for i in range(costume_buttons.size()):
		var b: Button = costume_buttons[i]
		var preview: TextureRect = shop_previews[i]
		var label: Label = shop_names[i]
		var is_costume: bool = shop_tab == 0
		var selected: bool = (selected_costume == i) if is_costume else (selected_trail == i)
		var owned: bool = owned_costumes[i] if is_costume else owned_trails[i]
		var price: int = COSTS[i] if is_costume else TRAIL_COSTS[i]
		label.text = COSTUME_NAMES[i] if is_costume else TRAIL_NAMES[i]
		preview.texture = COSTUME_PREVIEWS[i] if is_costume else TRAIL_PREVIEWS[i]
		b.text = "در حال استفاده" if selected else ("انتخاب رایگان" if owned else "خرید • %d سکه" % price)
		b.add_theme_stylebox_override("normal", _make_style(Color("#66b69b") if selected else (Color("#9870bb") if owned else Color("#b66eaa")), Color("#ffe7a9") if selected else Color("#efd0ea"), 13))
		b.add_theme_color_override("font_color", Color.WHITE)
	for i in range(trail_tab_buttons.size()):
		var tab: Button = trail_tab_buttons[i]
		tab.add_theme_stylebox_override("normal", _make_style(Color("#64baa2") if i == shop_tab else Color("#9b72bc"), Color("#ffe5a5") if i == shop_tab else Color("#dcc5ec"), 12))
		tab.add_theme_color_override("font_color", Color.WHITE)


func _on_stage_button(level: int) -> void:
	if level <= unlocked_level and overlay_mode == "start":
		chosen_level = level
		_refresh_stage_buttons()
		_sync_reference_menu()
		level_chosen.emit(level)


func _on_difficulty(level: int) -> void:
	if overlay_mode != "start":
		return
	chosen_difficulty = level
	_refresh_difficulty_buttons()
	_sync_reference_menu()
	difficulty_requested.emit(level)


func _on_primary() -> void:
	match overlay_mode:
		"start", "story", "clear", "win", "lose": play_requested.emit()
		"pause": resume_requested.emit()
		"quit": quit_requested.emit()


func _on_secondary() -> void:
	match overlay_mode:
		"pause": restart_requested.emit()
		"story", "clear", "lose", "win", "shop": menu_requested.emit()
		"quit": cancel_quit_confirmation()


func _on_shop_button() -> void:
	if overlay_mode == "start":
		shop_requested.emit()
	elif overlay_mode == "pause":
		menu_requested.emit()


func _on_costume_button(index: int) -> void:
	if overlay_mode == "shop":
		if shop_tab == 0:
			costume_requested.emit(index)
		else:
			trail_requested.emit(index)

func _on_shop_tab(tab: int) -> void:
	if overlay_mode != "shop":
		return
	shop_tab = tab
	shop_message = ""
	hint_label.text = "برای خرید یا انتخاب، دکمه زیر تصویر را بزن."
	_refresh_costumes()


func show_quit_confirmation() -> void:
	# Called from the main menu, pause screen, or Android Back on the main menu.
	if overlay_mode not in ["start", "pause"]:
		return
	quit_return_mode = overlay_mode
	overlay_mode = "quit"
	overlay.visible = true
	_set_reference_menu(false)
	set_touch_enabled(false)
	_set_common_controls(false, false)
	title_label.text = "خروج از بازی؟"
	chapter_label.text = "تا ماجراجویی بعدی!"
	description_label.text = "سکه‌ها، لباس‌ها، ستاره‌ها و تنظیمات ذخیره شده‌اند.\nمی‌خواهی از بازی خارج شوی؟"
	hint_label.text = "با انتخاب انصراف به همان صفحه قبلی بازمی‌گردی."
	primary_button.text = "بله، خروج"
	primary_button.position = Vector2(390, 473)
	primary_button.size = Vector2(230, 56)
	secondary_button.text = "انصراف"
	secondary_button.visible = true
	secondary_button.position = Vector2(397, 543)
	secondary_button.size = Vector2(216, 48)


func cancel_quit_confirmation() -> void:
	if overlay_mode != "quit":
		return
	if quit_return_mode == "pause":
		show_paused()
	else:
		show_start()


func _on_quit_button() -> void:
	show_quit_confirmation()


func _on_pause_button() -> void:
	pause_requested.emit()
