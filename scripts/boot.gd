extends Control
## Startup splash runs as the actual main scene. The game is not loaded until input.
## This avoids main.gd calling show_start() over the intro during initialization.

const GAME_SCENE_PATH: String = "res://scenes/main.tscn"
const POSTER: Texture2D = preload("res://art/ui_v273/intro_clean.jpg")
const INTRO_MINIMUM_MS: int = 1400

var earliest_exit_ms: int = 0
var is_transitioning: bool = false


func _ready() -> void:
	name = "PrincessToothPullerIntro"
	print("[Princess & ToothPuller v2.9.0 FINAL] Standalone intro active")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var poster := TextureRect.new()
	poster.name = "FullScreenIntroPoster"
	poster.texture = POSTER
	add_child(poster)
	poster.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	poster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	poster.stretch_mode = TextureRect.STRETCH_SCALE
	poster.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var shade := ColorRect.new()
	shade.name = "BottomTitleShade"
	shade.color = Color(0.13, 0.07, 0.23, 0.65)
	add_child(shade)
	shade.anchor_left = 0.0
	shade.anchor_right = 1.0
	shade.anchor_top = 0.79
	shade.anchor_bottom = 1.0
	shade.offset_left = 0.0
	shade.offset_right = 0.0
	shade.offset_top = 0.0
	shade.offset_bottom = 0.0
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var title := Label.new()
	title.name = "IntroTitle"
	title.text = "Princess & ToothPuller"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 49)
	title.add_theme_color_override("font_color", Color("#fff5de"))
	title.add_theme_color_override("font_shadow_color", Color("#3a1b5e"))
	title.add_theme_constant_override("shadow_offset_y", 3)
	add_child(title)
	title.anchor_left = 0.06
	title.anchor_right = 0.94
	title.anchor_top = 0.79
	title.anchor_bottom = 0.91
	title.offset_left = 0.0
	title.offset_right = 0.0
	title.offset_top = 0.0
	title.offset_bottom = 0.0
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var prompt := Label.new()
	prompt.name = "IntroPressAnyKey"
	prompt.text = "برای ورود، کلیک کنید یا یک کلید بزنید"
	prompt.text_direction = Control.TEXT_DIRECTION_RTL
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 23)
	prompt.add_theme_color_override("font_color", Color("#fff7f2"))
	add_child(prompt)
	prompt.anchor_left = 0.10
	prompt.anchor_right = 0.90
	prompt.anchor_top = 0.89
	prompt.anchor_bottom = 0.99
	prompt.offset_left = 0.0
	prompt.offset_right = 0.0
	prompt.offset_top = 0.0
	prompt.offset_bottom = 0.0
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE

	earliest_exit_ms = Time.get_ticks_msec() + INTRO_MINIMUM_MS


func _input(event: InputEvent) -> void:
	if is_transitioning or Time.get_ticks_msec() < earliest_exit_ms:
		return
	var accepted: bool = false
	if event is InputEventKey:
		accepted = event.pressed and not event.echo
	elif event is InputEventMouseButton:
		accepted = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		accepted = event.pressed
	elif event is InputEventJoypadButton:
		accepted = event.pressed
	if not accepted:
		return
	is_transitioning = true
	get_viewport().set_input_as_handled()
	get_tree().change_scene_to_file(GAME_SCENE_PATH)
