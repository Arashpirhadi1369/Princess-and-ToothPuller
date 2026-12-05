extends Control
## Fully interactive native Godot main menu (v2.8.2), reference-style visuals.
## Only the decorative environment and individual chapter pictures are textures.
## All buttons, labels, selection, disabled states, stars, dialogs, and settings
## are live controls. No painted button or invisible hot spot is used.

signal stage_pressed(index: int)
signal difficulty_pressed(index: int)
signal start_pressed
signal shop_pressed
signal effects_pressed
signal music_pressed
signal low_fx_pressed
signal handedness_pressed
signal quit_pressed

const STAGE_NAMES: Array[String] = ["اتاق پرنسس", "باغ آب‌نباتی", "کتابخانه اسرار", "تالار آینه", "قلعه دندون‌کش"]
const DIFFICULTY_NAMES: Array[String] = ["آسان", "عادی", "سخت"]
const STAGE_ART = [
	preload("res://art/ui_v282/chapter_full_1.png"),
	preload("res://art/ui_v282/chapter_full_2.png"),
	preload("res://art/ui_v282/chapter_full_3.png"),
	preload("res://art/ui_v282/chapter_full_4.png"),
	preload("res://art/ui_v282/chapter_full_5.png")
]
# Nine-slice illustrated skins: the imagery never contains button text.
# Native Button signals, hover, selected state and accessibility remain intact.
const BUTTON_PURPLE = [
	preload("res://art/ui_v282/btn_purple_normal.png"),
	preload("res://art/ui_v282/btn_purple_hover.png"),
	preload("res://art/ui_v282/btn_purple_pressed.png")
]
const BUTTON_GREEN = [
	preload("res://art/ui_v282/btn_green_normal.png"),
	preload("res://art/ui_v282/btn_green_hover.png"),
	preload("res://art/ui_v282/btn_green_pressed.png")
]
const BUTTON_GOLD = [
	preload("res://art/ui_v282/btn_gold_normal.png"),
	preload("res://art/ui_v282/btn_gold_hover.png"),
	preload("res://art/ui_v282/btn_gold_pressed.png")
]
const BUTTON_GRAY = [
	preload("res://art/ui_v282/btn_gray_normal.png"),
	preload("res://art/ui_v282/btn_gray_hover.png"),
	preload("res://art/ui_v282/btn_gray_pressed.png")
]
const CARD_NORMAL = preload("res://art/ui_v282/card_normal.png")
const CARD_SELECTED = preload("res://art/ui_v282/card_selected.png")
const CARD_LOCKED = preload("res://art/ui_v282/card_locked.png")
const CARD_HOVER = preload("res://art/ui_v282/card_hover.png")
const BANNER_TEXTURE = preload("res://art/ui_v282/banner_royal.png")

var unlocked_level: int = 0
var selected_level: int = 0
var selected_difficulty: int = 1
var coins: int = 0
var ratings: Array[int] = [0, 0, 0, 0, 0]
var owned_costumes: Array[bool] = [true, false, false, false]
var owned_trails: Array[bool] = [true, false, false, false]
var music_on: bool = true
var effects_on: bool = true
var low_fx: bool = false
var left_handed: bool = false

var stage_buttons: Array[Button] = []
var stage_images: Array[TextureRect] = []
var stage_badges: Array[Label] = []
var stage_stars: Array[Label] = []
var stage_titles: Array[Label] = []
var difficulty_buttons: Array[Button] = []
var bottom_buttons: Array[Button] = []
var start_button: Button
var selected_stage_label: Label
var balance_label: Label
var difficulty_value_label: Label
var modal_layer: Control
var modal_title: Label
var modal_description: Label
var settings_controls: Array[Button] = []


func _ready() -> void:
	name = "InteractiveMainMenuV28"
	print("[Princess & ToothPuller v2.9.0 FINAL] Native illustrated menu active")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var ui_theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Noto Sans Arabic", "Vazirmatn", "Tahoma", "Segoe UI", "Arial"])
	ui_theme.default_font = font
	ui_theme.default_font_size = 18
	theme = ui_theme
	_build_design()
	_build_stage_cards()
	_build_difficulty()
	_build_action_buttons()
	_build_modal()
	refresh()


func _style(fill: Color, edge: Color, corner: int = 18, thickness: int = 2, shadow: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(thickness)
	s.set_corner_radius_all(corner)
	s.anti_aliasing = true
	if shadow > 0:
		s.shadow_size = shadow
		s.shadow_color = Color(0.23, 0.10, 0.35, 0.25)
		s.shadow_offset = Vector2(0, 4)
	return s


func _texture_style(texture: Texture2D, horizontal_margin: float = 25.0, vertical_margin: float = 18.0) -> StyleBoxTexture:
	# Nine-patch keeps corners, bevels and gradients proportional at every button size.
	var s := StyleBoxTexture.new()
	s.texture = texture
	s.texture_margin_left = horizontal_margin
	s.texture_margin_right = horizontal_margin
	s.texture_margin_top = vertical_margin
	s.texture_margin_bottom = vertical_margin
	s.content_margin_left = 0.0
	s.content_margin_right = 0.0
	s.content_margin_top = 0.0
	s.content_margin_bottom = 0.0
	return s


func _apply_button_skin(button: Button, textures: Array) -> void:
	# Stable runtime skin: avoids texture-style rendering artifacts on some systems.
	var use_green: bool = textures == BUTTON_GREEN
	var use_gold: bool = textures == BUTTON_GOLD
	var normal_fill: Color = Color("#8f5cc0")
	var hover_fill: Color = Color("#9e69cf")
	var pressed_fill: Color = Color("#7944ab")
	var edge: Color = Color("#ebc7ee")
	var text_color: Color = Color.WHITE
	if use_green:
		normal_fill = Color("#45cc77")
		hover_fill = Color("#5cdd8b")
		pressed_fill = Color("#31b865")
		edge = Color("#cff8db")
		text_color = Color.WHITE
	elif use_gold:
		normal_fill = Color("#ffcf5d")
		hover_fill = Color("#ffe392")
		pressed_fill = Color("#e4b33c")
		edge = Color("#fff2b9")
		text_color = Color("#4d2b61")
	button.add_theme_stylebox_override("normal", _style(normal_fill, edge, 18, 3, 7))
	button.add_theme_stylebox_override("hover", _style(hover_fill, Color("#fff6d7"), 18, 3, 9))
	button.add_theme_stylebox_override("pressed", _style(pressed_fill, edge, 18, 3, 2))
	button.add_theme_stylebox_override("disabled", _style(Color("#a79bad"), Color("#cdbfd3"), 18, 2, 0))
	button.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, Color("#ffed9b"), 19, 3))
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_disabled_color", Color("#ece5ef"))


func _panel(parent: Node, name_value: String, bounds: Rect2, fill: Color, border: Color, corner: int = 20, width_border: int = 2, shadow: int = 0) -> Panel:
	var p := Panel.new()
	p.name = name_value
	p.position = bounds.position
	p.size = bounds.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _style(fill, border, corner, width_border, shadow))
	parent.add_child(p)
	return p


func _label(parent: Node, name_value: String, value: String, bounds: Rect2, font_size: int, color: Color, align_center: bool = true) -> Label:
	var label := Label.new()
	label.name = name_value
	label.text = value
	label.position = bounds.position
	label.size = bounds.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if align_center else HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_direction = Control.TEXT_DIRECTION_RTL
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _button(parent: Node, name_value: String, value: String, bounds: Rect2, font_size: int, fill: Color, edge: Color, corner: int = 16) -> Button:
	var b := Button.new()
	b.name = name_value
	b.text = value
	b.position = bounds.position
	b.size = bounds.size
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color("#fff9ff"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("#d3baca"))
	b.add_theme_stylebox_override("normal", _style(fill, edge, corner, 2, 2))
	b.add_theme_stylebox_override("hover", _style(fill.lightened(0.15), Color("#fff1aa"), corner, 3, 4))
	b.add_theme_stylebox_override("pressed", _style(fill.darkened(0.17), Color("#fff1aa"), corner, 3))
	b.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, Color("#fff0a0"), corner, 3))
	b.add_theme_stylebox_override("disabled", _style(Color("#9e93aa"), Color("#c5b5ce"), corner, 2))
	parent.add_child(b)
	return b


func _build_design() -> void:
	var backdrop := TextureRect.new()
	backdrop.name = "DecorativePalaceBackdrop"
	backdrop.texture = preload("res://art/ui_v28/palace_background.jpg")
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var veil := ColorRect.new()
	veil.name = "SoftBackgroundVeil"
	veil.color = Color(0.29, 0.13, 0.37, 0.16)
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_panel(self, "StorybookPanel", Rect2(112, 116, 1056, 584), Color(1.0, 0.966, 0.995, 0.95), Color("#f0c4ec"), 35, 5, 14)
	var banner := _panel(self, "GoldenTitleBanner", Rect2(269, 20, 742, 92), Color("#6c3b9c"), Color("#ffda84"), 34, 5, 12)
	banner.add_theme_stylebox_override("panel", _texture_style(BANNER_TEXTURE, 40.0, 28.0))
	var title := _label(self, "LiveGameTitle", "Princess & ToothPuller", Rect2(300, 30, 680, 53), 41, Color("#ffe7a0"))
	title.text_direction = Control.TEXT_DIRECTION_LTR
	title.add_theme_color_override("font_shadow_color", Color("#32184c"))
	title.add_theme_constant_override("shadow_offset_y", 3)
	_label(self, "LiveGameSubtitle", "ماجراجویی پرنسس در پنج سرزمین جادویی", Rect2(320, 80, 640, 25), 15, Color("#fff5fc"))

	_label(self, "WelcomeHeading", "پنج ستاره را پیدا کن و از دندون‌کش فرار کن!", Rect2(282, 126, 712, 42), 22, Color("#80428e"))
	selected_stage_label = _label(self, "SelectedStageStatus", "", Rect2(302, 166, 678, 31), 17, Color("#784184"))
	balance_label = _label(self, "LiveCoinBalance", "", Rect2(969, 185, 160, 30), 17, Color("#93588e"))
	_label(self, "ChooseChapterHeading", "✦  انتخاب مرحله  ✦", Rect2(452, 194, 377, 39), 21, Color("#8a4e99"))


func _build_stage_cards() -> void:
	for i in range(5):
		var x: float = 156.0 + 197.0 * float(i)
		var b := _button(self, "Chapter_%d" % (i + 1), "", Rect2(x, 239, 182, 234), 17, Color("#fffcff"), Color("#ddb6df"), 21)
		b.tooltip_text = "%d: %s" % [i + 1, STAGE_NAMES[i]]
		b.add_theme_color_override("font_color", Color("#6d3679"))
		b.clip_contents = true
		b.pressed.connect(_on_stage.bind(i))
		stage_buttons.append(b)

		# Real frame and full artwork, not a thumbnail cropped to cover the box.
		# Source scenes are pre-composed as letterboxed/blur-filled images so their
		# complete content is visible without stretching or losing the edges.
		var picture_frame := Panel.new()
		picture_frame.name = "ChapterFrame_%d" % (i + 1)
		picture_frame.position = Vector2(10, 11)
		picture_frame.size = Vector2(162, 145)
		picture_frame.clip_contents = true
		picture_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture_frame.add_theme_stylebox_override("panel", _style(Color("#f9eff9"), Color("#edcb85"), 16, 3, 0))
		b.add_child(picture_frame)

		var picture := TextureRect.new()
		picture.name = "ChapterArt_%d" % (i + 1)
		picture.texture = STAGE_ART[i]
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		picture.offset_left = 4
		picture.offset_top = 4
		picture.offset_right = -4
		picture.offset_bottom = -4
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture_frame.add_child(picture)
		stage_images.append(picture)

		# Number and lock are real labels over the picture, never baked into PNG.
		_panel(picture_frame, "NumberMedallion_%d" % (i + 1), Rect2(8, 8, 32, 30), Color("#7547a1"), Color("#ffecad"), 14, 2)
		_label(picture_frame, "ChapterNumber_%d" % (i + 1), "%d" % (i + 1), Rect2(9, 8, 30, 28), 17, Color("#fff2b4"))
		var name_label := _label(b, "ChapterName_%d" % (i + 1), STAGE_NAMES[i], Rect2(6, 160, 170, 30), 17, Color("#713c81"))
		stage_titles.append(name_label)
		var rating := _label(b, "ChapterStars_%d" % (i + 1), "☆☆☆", Rect2(10, 196, 162, 29), 21, Color("#d8a52c"))
		stage_stars.append(rating)
		var badge := _label(b, "ChapterLock_%d" % (i + 1), "قفل", Rect2(56, 66, 70, 33), 18, Color.WHITE)
		badge.add_theme_color_override("font_shadow_color", Color("#4f245a"))
		badge.add_theme_constant_override("shadow_offset_y", 2)
		stage_badges.append(badge)


func _build_difficulty() -> void:
	_label(self, "DifficultyHeading", "درجه سختی", Rect2(246, 489, 172, 45), 22, Color("#7a458e"))
	for i in range(3):
		var b := _button(self, "Difficulty_%d" % i, DIFFICULTY_NAMES[i], Rect2(450 + 146 * i, 490, 138, 48), 19, Color("#9160b1"), Color("#eac8ec"), 16)
		b.toggle_mode = false
		_apply_button_skin(b, BUTTON_PURPLE)
		b.pressed.connect(_on_difficulty.bind(i))
		difficulty_buttons.append(b)
	difficulty_value_label = _label(self, "LiveDifficultyStatus", "", Rect2(880, 490, 184, 48), 17, Color("#784184"))


func _build_action_buttons() -> void:
	start_button = _button(self, "StartAdventure", "★  شروع ماجراجویی  ★", Rect2(476, 549, 330, 66), 25, Color("#f5c653"), Color("#fff3bc"), 24)
	_apply_button_skin(start_button, BUTTON_GOLD)
	start_button.pressed.connect(_on_start)

	var bottom_names: Array[String] = ["فروشگاه", "صدا", "دستاوردها", "امتیازات", "تنظیمات", "خروج"]
	for i in range(6):
		var name_value: String = "MenuAction_%d" % i
		var b := _button(self, name_value, bottom_names[i], Rect2(155 + i * 163, 630, 150, 48), 17, Color("#905eb0"), Color("#ebc7ee"), 17)
		_apply_button_skin(b, BUTTON_PURPLE)
		b.pressed.connect(_on_bottom.bind(i))
		bottom_buttons.append(b)


func set_game_state(unlocked: int, chosen: int, difficulty: int, current_coins: int,
		best: Array[int], costumes: Array[bool], trails: Array[bool]) -> void:
	unlocked_level = clampi(unlocked, 0, 4)
	selected_level = clampi(chosen, 0, unlocked_level)
	selected_difficulty = clampi(difficulty, 0, 2)
	coins = current_coins
	ratings = best.duplicate()
	owned_costumes = costumes.duplicate()
	owned_trails = trails.duplicate()
	refresh()


func set_sound_state(music: bool, effects: bool, fx_light: bool, swapped: bool) -> void:
	music_on = music
	effects_on = effects
	low_fx = fx_light
	left_handed = swapped
	_update_settings_buttons()
	_refresh_sound_button()


func refresh() -> void:
	if stage_buttons.size() != 5:
		return
	for i in range(stage_buttons.size()):
		var locked: bool = i > unlocked_level
		var selected: bool = i == selected_level and not locked
		var b: Button = stage_buttons[i]
		b.disabled = locked
		b.mouse_default_cursor_shape = Control.CURSOR_ARROW if locked else Control.CURSOR_POINTING_HAND
		b.add_theme_stylebox_override("normal", _texture_style(CARD_SELECTED if selected else (CARD_LOCKED if locked else CARD_NORMAL), 32.0, 32.0))
		b.add_theme_stylebox_override("hover", _texture_style(CARD_HOVER, 32.0, 32.0))
		b.add_theme_stylebox_override("pressed", _texture_style(CARD_SELECTED, 32.0, 32.0))
		b.add_theme_stylebox_override("disabled", _texture_style(CARD_LOCKED, 32.0, 32.0))
		stage_images[i].modulate = Color(0.58, 0.55, 0.65, 0.72) if locked else Color.WHITE
		stage_badges[i].visible = locked
		stage_titles[i].add_theme_color_override("font_color", Color("#aa99a9") if locked else Color("#713c81"))
		var r: int = clampi(ratings[i], 0, 3) if i < ratings.size() else 0
		stage_stars[i].text = "🔒" if locked else ("★".repeat(r) + "☆".repeat(3 - r))
		stage_stars[i].add_theme_color_override("font_color", Color("#b49fb9") if locked else Color("#d4a333"))
	_refresh_difficulty_buttons()
	_refresh_sound_button()
	if selected_stage_label != null:
		selected_stage_label.text = "مرحله انتخاب‌شده: %s" % STAGE_NAMES[selected_level]
	if balance_label != null:
		balance_label.text = "سکه: %d" % coins


func _refresh_difficulty_buttons() -> void:
	for i in range(difficulty_buttons.size()):
		var active: bool = i == selected_difficulty
		var b: Button = difficulty_buttons[i]
		_apply_button_skin(b, BUTTON_GREEN if active else BUTTON_PURPLE)
		b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_color_override("font_hover_color", Color.WHITE)
		b.tooltip_text = "انتخاب‌شده" if active else "انتخاب درجه سختی: %s" % DIFFICULTY_NAMES[i]
	if difficulty_value_label != null:
		difficulty_value_label.text = "انتخاب: %s" % DIFFICULTY_NAMES[selected_difficulty]


func _refresh_sound_button() -> void:
	if bottom_buttons.size() > 1:
		bottom_buttons[1].text = "♪ صدا: روشن" if effects_on else "♪ صدا: خاموش"
		_apply_button_skin(bottom_buttons[1], BUTTON_GREEN if effects_on else BUTTON_PURPLE)


func _on_stage(index: int) -> void:
	if modal_layer != null and modal_layer.visible:
		return
	if index < 0 or index > unlocked_level:
		return
	selected_level = index
	refresh()
	stage_pressed.emit(index)


func _on_difficulty(index: int) -> void:
	if modal_layer != null and modal_layer.visible:
		return
	if index < 0 or index > 2:
		return
	selected_difficulty = index
	refresh()
	difficulty_pressed.emit(index)


func _on_start() -> void:
	if modal_layer != null and modal_layer.visible:
		return
	start_pressed.emit()


func _on_bottom(index: int) -> void:
	if modal_layer != null and modal_layer.visible:
		return
	match index:
		0: shop_pressed.emit()
		1: effects_pressed.emit()
		2: _show_dialog("دستاوردها", _achievement_text(), false)
		3: _show_dialog("امتیازات ذخیره‌شده", _score_text(), false)
		4: _show_dialog("تنظیمات بازی", "گزینه‌های موردنظر را انتخاب کن.", true)
		5: quit_pressed.emit()


func _achievement_text() -> String:
	var completed: int = 0
	for r in ratings:
		if r > 0:
			completed += 1
	var costumes_count: int = 0
	for owned in owned_costumes:
		if owned:
			costumes_count += 1
	var trails_count: int = 0
	for owned in owned_trails:
		if owned:
			trails_count += 1
	return "مراحل تمام‌شده: %d از ۵\nلباس‌های بازشده: %d از ۴\nردپاهای بازشده: %d از ۴\nسکه‌های ذخیره‌شده: %d" % [completed, costumes_count, trails_count, coins]


func _score_text() -> String:
	var total: int = 0
	var result: String = "امتیاز هر مرحله (بر پایه بهترین ستاره‌های ثبت‌شده):\n"
	for i in range(5):
		var r: int = clampi(ratings[i], 0, 3) if i < ratings.size() else 0
		total += r
		result += "\n%d. %s : %s" % [i + 1, STAGE_NAMES[i], "★".repeat(r) + "☆".repeat(3 - r)]
	return result + "\n\nمجموع ستاره‌ها: %d از ۱۵" % total


func _build_modal() -> void:
	modal_layer = Control.new()
	modal_layer.name = "MainMenuDialog"
	add_child(modal_layer)
	modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_layer.mouse_filter = Control.MOUSE_FILTER_STOP

	var shade := ColorRect.new()
	shade.name = "DialogShade"
	shade.color = Color(0.16, 0.07, 0.26, 0.70)
	modal_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP

	var panel := _panel(modal_layer, "DialogCard", Rect2(300, 151, 680, 430), Color("#fff4fd"), Color("#edbee9"), 26, 5, 12)
	modal_title = _label(panel, "DialogTitle", "", Rect2(34, 22, 612, 50), 31, Color("#7c438c"))
	modal_description = _label(panel, "DialogDescription", "", Rect2(55, 93, 570, 188), 19, Color("#613872"))
	modal_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	for i in range(4):
		var bx: float = 40.0 + float(i % 2) * 309.0
		var by: float = 213.0 + float(floori(float(i) / 2.0)) * 60.0
		var option := _button(panel, "Setting_%d" % i, "", Rect2(bx, by, 290, 48), 18, Color("#905fb0"), Color("#e9c8ec"), 15)
		_apply_button_skin(option, BUTTON_PURPLE)
		option.pressed.connect(_setting_clicked.bind(i))
		settings_controls.append(option)

	var close := _button(panel, "CloseDialog", "بازگشت به منو", Rect2(226, 360, 228, 48), 18, Color("#a35db2"), Color("#eac2ec"), 16)
	_apply_button_skin(close, BUTTON_GOLD)
	close.add_theme_color_override("font_color", Color("#4d2b61"))
	close.pressed.connect(close_dialog)
	modal_layer.visible = false


func _show_dialog(header: String, body: String, settings: bool) -> void:
	modal_title.text = header
	modal_description.text = body
	modal_description.position.y = 91.0 if not settings else 89.0
	modal_description.size.y = 191.0 if not settings else 103.0
	for btn in settings_controls:
		btn.visible = settings
	_update_settings_buttons()
	modal_layer.visible = true


func _update_settings_buttons() -> void:
	if settings_controls.size() != 4:
		return
	settings_controls[0].text = "موسیقی: روشن" if music_on else "موسیقی: خاموش"
	settings_controls[1].text = "صدا: روشن" if effects_on else "صدا: خاموش"
	settings_controls[2].text = "افکت: سبک" if low_fx else "افکت: کامل"
	settings_controls[3].text = "جوی‌استیک: راست" if left_handed else "جوی‌استیک: چپ"


func _setting_clicked(index: int) -> void:
	match index:
		0: music_pressed.emit()
		1: effects_pressed.emit()
		2: low_fx_pressed.emit()
		3: handedness_pressed.emit()


func close_dialog() -> void:
	if modal_layer != null:
		modal_layer.hide()
