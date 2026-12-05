extends SceneTree
## Final headless menu/intro QA for the approved v2.8.3 visuals.
## Does NOT instantiate a game scene or write to the real player save.
## Run after import: godot --headless --path . --script res://tests/release_v290_smoke_test.gd

const HUD_SCRIPT = preload("res://scripts/hud.gd")
const INTRO_SCENE: PackedScene = preload("res://scenes/intro.tscn")
var failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, msg: String) -> void:
	print(("PASS " if ok else "FAIL ") + msg)
	if not ok:
		failures += 1


func _run() -> void:
	check(INTRO_SCENE != null, "standalone startup intro loads")
	var ui = HUD_SCRIPT.new()
	root.add_child(ui)
	await process_frame
	var menu = ui.main_menu_skin
	check(menu != null and menu.visible, "interactive menu starts after intro")
	check(ui.overlay_mode == "start" and not ui.card.visible, "old menu remains hidden")
	check(menu.stage_buttons.size() == 5, "five chapter buttons")
	check(menu.difficulty_buttons.size() == 3, "three difficulty buttons")
	check(menu.bottom_buttons.size() == 6, "six bottom actions")
	check(menu.start_button is Button, "start is a native button")
	for i in range(5):
		var card: Button = menu.stage_buttons[i]
		var picture: TextureRect = menu.stage_images[i]
		check(card.clip_contents, "chapter %d clips to card" % (i + 1))
		check(picture.get_parent().clip_contents, "chapter %d picture frame clips" % (i + 1))
		check(picture.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "chapter %d uses contain fit" % (i + 1))
		check(picture.texture != null and picture.texture.get_width() == 468, "chapter %d full artwork loads" % (i + 1))
		check(card.get_theme_stylebox("normal") is StyleBoxTexture, "chapter %d retains illustrated frame" % (i + 1))
	check(menu.start_button.get_theme_stylebox("normal") is StyleBoxFlat, "stable gold start button")
	check(menu.bottom_buttons[0].get_theme_stylebox("hover") is StyleBoxFlat, "stable purple button hover")
	menu._on_difficulty(2)
	check(menu.selected_difficulty == 2 and ui.chosen_difficulty == 2, "difficulty selection propagates to HUD")
	var hard: StyleBoxFlat = menu.difficulty_buttons[2].get_theme_stylebox("normal") as StyleBoxFlat
	var ordinary: StyleBoxFlat = menu.difficulty_buttons[1].get_theme_stylebox("normal") as StyleBoxFlat
	check(hard != null and hard.bg_color.g > hard.bg_color.b, "selected hard option is green")
	check(ordinary != null and ordinary.bg_color.b > ordinary.bg_color.g, "previous normal option becomes purple")
	menu._on_difficulty(0)
	check(menu.difficulty_value_label.text.contains("آسان"), "difficulty text updates immediately")
	ui.unlocked_level = 2
	ui.best_rating = [3, 2, 0, 0, 0]
	ui.chosen_level = 0
	ui.show_start()
	check(not menu.stage_buttons[1].disabled and menu.stage_buttons[3].disabled, "saved chapter locks update")
	menu._on_stage(1)
	check(menu.selected_level == 1 and ui.chosen_level == 1, "chapter selection updates HUD")
	check(menu.stage_stars[0].text == "★★★", "saved chapter stars are live")
	menu._on_bottom(2)
	check(menu.modal_layer.visible, "achievements dialog works")
	menu.close_dialog()
	menu._on_bottom(4)
	check(menu.modal_layer.visible and menu.settings_controls[0].visible, "settings dialog works")
	menu.close_dialog()
	ui.show_shop()
	check(not menu.visible and ui.card.visible, "shop reuses previous working interface")
	ui.show_start()
	check(menu.visible and not ui.card.visible, "return restores interactive menu")
	ui.queue_free()
	print("v2.9.0 FINAL MENU/INTRO RUNTIME QA: ", failures, " failure(s)")
	quit(0 if failures == 0 else 1)
